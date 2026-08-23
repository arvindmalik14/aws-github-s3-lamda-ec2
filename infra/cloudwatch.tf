resource "aws_cloudwatch_log_group" "order_service_app" {
  name              = "/order-service-demo/order-service"
  retention_in_days = 14
}

resource "aws_cloudwatch_metric_alarm" "lambda_errors" {
  alarm_name          = "${var.project_name}-deploy-trigger-errors"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 1
  metric_name         = "Errors"
  namespace           = "AWS/Lambda"
  period              = 300
  statistic           = "Sum"
  threshold           = 0
  alarm_description   = "Deploy-trigger Lambda raised an error invoking CodeDeploy"
  treat_missing_data  = "notBreaching"

  dimensions = {
    FunctionName = aws_lambda_function.deploy_trigger.function_name
  }
}

resource "aws_cloudwatch_dashboard" "pipeline" {
  dashboard_name = "${var.project_name}-pipeline"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title   = "Deploy-trigger Lambda invocations / errors"
          region  = var.aws_region
          metrics = [
            ["AWS/Lambda", "Invocations", "FunctionName", aws_lambda_function.deploy_trigger.function_name],
            ["AWS/Lambda", "Errors", "FunctionName", aws_lambda_function.deploy_trigger.function_name]
          ]
          period = 300
          stat   = "Sum"
        }
      },
      {
        type   = "log"
        x      = 12
        y      = 0
        width  = 12
        height = 6
        properties = {
          title  = "Recent deploy-trigger Lambda logs"
          region = var.aws_region
          query  = "SOURCE '/aws/lambda/${aws_lambda_function.deploy_trigger.function_name}' | fields @timestamp, @message | sort @timestamp desc | limit 50"
        }
      }
    ]
  })
}
