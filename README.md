# AWS ECR Image Scan Notifications with EventBridge and SNS

This project sets up an automated notification system for Amazon ECR (Elastic Container Registry) image scan completions using AWS EventBridge and SNS (Simple Notification Service). When an image scan in ECR finishes, EventBridge detects the event and publishes a message to an SNS topic, which then sends an email notification.

## Project Structure

*   `ecr.tf`: Defines the ECR repository and the global registry scanning configuration.
*   `sns.tf`: Configures the SNS topic, its associated policy, the EventBridge rule, and the EventBridge target, along with an email subscription.
*   `test-image/`: Contains a `Dockerfile` for a small, simple test image.
*   `vulnerable-image/`: Contains a `Dockerfile` for an intentionally vulnerable test image.

## Infrastructure Setup (Terraform)

The Terraform configuration in this project sets up the following AWS resources:

1.  **ECR Repository (`aws_ecr_repository.image_test_repo`):** An ECR repository named `image-test` where your Docker images will be stored.
2.  **ECR Registry Scanning Configuration (`aws_ecr_registry_scanning_configuration.global_scanning`):** A global setting for your ECR registry that ensures all images pushed to any repository are scanned automatically.
3.  **SNS Topic (`aws_sns_topic.ecr_scan_notifications`):** An SNS topic named `ecr-scan-notifications-topic` to which EventBridge will publish scan results.
4.  **SNS Topic Policy (`aws_sns_topic_policy.default`):** A policy that grants EventBridge (`events.amazonaws.com`) permission to publish messages to the SNS topic. This was a crucial fix to resolve `InvalidParameter: Policy Error: null` errors.
5.  **SNS Topic Subscription (`aws_sns_topic_subscription.email_sub`):** An email subscription to the SNS topic. **Remember to change the endpoint to your email and confirm your subscription via the email sent by AWS!**
6.  **EventBridge Rule (`aws_cloudwatch_event_rule.ecr_scan_rule`):** A rule that listens for ECR image scan completion events. It specifically looks for events from `aws.ecr` with `"detail-type": ["ECR Image Scan"]` and a `scan-status` of `COMPLETE`.
7.  **EventBridge Target (`aws_cloudwatch_event_target.sns_target`):** Links the EventBridge rule to the SNS topic, directing the scan completion events to the SNS topic for notification.

### Deploying the Infrastructure

1.  Navigate to the project root directory:
    ```bash
    cd eventbridge-ecr
    ```
2.  Initialize Terraform:
    ```bash
    terraform init
    ```
3.  Review the plan (optional but recommended):
    ```bash
    terraform plan
    ```
4.  Apply the changes to deploy the infrastructure:
    ```bash
    terraform apply -auto-approve
    ```

## Testing the Notification System

To test the notification system, we'll build and push Docker images.

### Prerequisites:
*   Docker installed and running on your machine.
*   AWS CLI configured with credentials that have permission to push to ECR.

### Steps:

1.  **Authenticate Docker to ECR:**
    Replace `123456789012` with your AWS Account ID and `eu-west-2` with your AWS Region.
    ```bash
    aws ecr get-login-password --region eu-west-2 | docker login --username AWS --password-stdin 123456789012.dkr.ecr.eu-west-2.amazonaws.com
    ```

2.  **Build and Push the Simple Image:**
    ```bash
    docker build -t image-test -f test-image/Dockerfile .
    docker tag image-test:latest 123456789012.dkr.ecr.eu-west-2.amazonaws.com/image-test:latest
    docker push 123456789012.dkr.ecr.eu-west-2.amazonaws.com/image-test:latest
    ```

3.  **Build and Push the Vulnerable Image:**
    ```bash
    docker build -t vulnerable-image -f vulnerable-image/Dockerfile .
    docker tag vulnerable-image:latest 123456789012.dkr.ecr.eu-west-2.amazonaws.com/image-test:vulnerable
    docker push 123456789012.dkr.ecr.eu-west-2.amazonaws.com/image-test:vulnerable
    ```

## Verification

After pushing the images:

1.  **Confirm SNS Subscription:** Ensure you have clicked the confirmation link in the email sent by AWS.
2.  **Check ECR Scans:** In the AWS ECR console, navigate to your `image-test` repository. Check the "Scans" tab for both tags.
3.  **Receive Email Notification:** You should receive emails from AWS SNS with the scan details.
