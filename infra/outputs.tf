output "artifact_bucket_name" {
  value = aws_s3_bucket.artifacts.bucket
}

output "github_actions_role_arn" {
  description = "Set as the AWS_DEPLOY_ROLE_ARN GitHub Actions repo variable"
  value       = aws_iam_role.github_actions_deploy.arn
}

output "lambda_function_name" {
  value = aws_lambda_function.deploy_trigger.function_name
}

output "codedeploy_application_name" {
  value = aws_codedeploy_app.order_service.name
}

output "codedeploy_deployment_group_name" {
  value = aws_codedeploy_deployment_group.order_service.deployment_group_name
}

output "ec2_public_ip" {
  value = aws_instance.order_service.public_ip
}

output "ec2_instance_id" {
  value = aws_instance.order_service.id
}

output "cloudwatch_dashboard_name" {
  value = aws_cloudwatch_dashboard.pipeline.dashboard_name
}
