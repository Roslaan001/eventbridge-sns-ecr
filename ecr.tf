

resource "aws_ecr_repository" "image_test_repo" {
  name                 = "image-test"
  image_tag_mutability = "MUTABLE"
}


resource "aws_ecr_registry_scanning_configuration" "global_scanning" {
  scan_type = "BASIC"
  rule {
    scan_frequency = "SCAN_ON_PUSH"
    repository_filter {
      filter      = "*"
      filter_type = "WILDCARD"
    }
  }
}
