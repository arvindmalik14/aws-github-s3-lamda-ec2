resource "aws_lambda_function" "deploy_trigger" {
  function_name = "${var.project_name}-deploy-trigger"
  role          = aws_iam_role.lambda_deploy_trigger.arn

  filename         = var.lambda_jar_path
  source_code_hash = filebase64sha256(var.lambda_jar_path)

  handler = "com.example.lambdadeploytrigger.DeployTriggerHandler::handleRequest"
  runtime = "java21"
  timeout = 30
  memory_size = 512

  environment {
    variables = {
      CODEDEPLOY_APPLICATION_NAME      = aws_codedeploy_app.order_service.name
      CODEDEPLOY_DEPLOYMENT_GROUP_NAME = aws_codedeploy_deployment_group.order_service.deployment_group_name
    }
  }
}

resource "aws_lambda_permission" "allow_s3_invoke" {
  statement_id  = "AllowS3Invoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.deploy_trigger.function_name
  principal     = "s3.amazonaws.com"
  source_arn    = aws_s3_bucket.artifacts.arn
}

resource "aws_cloudwatch_log_group" "deploy_trigger" {
  name              = "/aws/lambda/${aws_lambda_function.deploy_trigger.function_name}"
  retention_in_days = 14
}
