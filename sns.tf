resource "aws_cloudwatch_event_rule" "ecr_scan_rule" {
  name        = "ecr-scan-completed-rule"
  description = "Triggers when an ECR image scan finishes"
  event_pattern = jsonencode({
    source        = ["aws.ecr"]
    "detail-type" = ["ECR Image Scan"]
    detail = {
      scan-status = ["COMPLETE"]
    }
  })
}


resource "aws_sns_topic" "ecr_scan_notifications" {
  name = "ecr-scan-notifications-topic"
}

# Target linking the EventBridge rule to the SNS Topic
resource "aws_cloudwatch_event_target" "sns_target" {
  rule      = aws_cloudwatch_event_rule.ecr_scan_rule.name
  target_id = "SendToSNS"
  arn       = aws_sns_topic.ecr_scan_notifications.arn
}


resource "aws_sns_topic_policy" "default" {
  arn    = aws_sns_topic.ecr_scan_notifications.arn
  policy = data.aws_iam_policy_document.sns_topic_policy.json
}

data "aws_iam_policy_document" "sns_topic_policy" {
  statement {
    sid     = "AllowEventBridgeToPublish"
    effect  = "Allow"
    actions = ["SNS:Publish"]
    principals {
      type        = "Service"
      identifiers = ["events.amazonaws.com"]
    }
    resources = [aws_sns_topic.ecr_scan_notifications.arn]
  }
}

resource "aws_sns_topic_subscription" "email_sub" {
  topic_arn = aws_sns_topic.ecr_scan_notifications.arn
  protocol  = "email"
  endpoint  = "test@gmail.com" # Change to your email
}

resource "aws_sns_topic_subscription" "slack_sub" {
  topic_arn = aws_sns_topic.ecr_scan_notifications.arn
  protocol  = "https"
  endpoint  = "https://slack.com" # Change to your slack webhook
}
