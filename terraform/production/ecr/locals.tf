locals {
  ecr_repository_name = "ecr-repository"
  image_scanning_configuration = {
    scan_on_push = true
  }
  image_tag_mutability = "MUTABLE"
  lifecycle_policy     = <<EOF
  {
    "rules": [
      {
        "rulePriority": 1,
        "description": "Keep only the last 10 images",
        "selection": {
          "tagStatus": "tagged",
          "countType": "imageCountMoreThan",
          "countNumber": 10
        }
        "action": {
          "type": "expire"
        }
      }
    ]
  }
  EOF
}