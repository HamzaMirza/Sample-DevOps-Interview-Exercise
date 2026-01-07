output "ecr" {
  value = {
    repository_name = aws_ecr_repository.ecr_repository
    repository_url  = aws_ecr_repository.ecr_repository.url
  }
}