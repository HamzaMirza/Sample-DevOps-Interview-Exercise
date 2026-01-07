resource "aws_ecr_repository" "ecr_repository" {
  name                 = local.ecr_repository_name
  image_tag_mutability = local.image_tag_mutability

  image_scanning_configuration {
    scan_on_push = local.image_scanning_configuration.scan_on_push
  }

  encryption_configuration {
    encryption_type = "KMS"
    kms_key         = aws_kms_key.operations.arn
  }
}

resource "aws_ecr_lifecycle_policy" "ecr_policy" {
  repository = aws_ecr_repository.ecr_repository.name
  policy     = local.lifecycle_policy
}