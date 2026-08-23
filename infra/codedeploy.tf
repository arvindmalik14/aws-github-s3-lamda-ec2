resource "aws_codedeploy_app" "order_service" {
  name             = "${var.project_name}-order-service"
  compute_platform = "Server"
}

resource "aws_codedeploy_deployment_group" "order_service" {
  app_name               = aws_codedeploy_app.order_service.name
  deployment_group_name  = "${var.project_name}-deployment-group"
  service_role_arn       = aws_iam_role.codedeploy_service.arn
  deployment_config_name = "CodeDeployDefault.AllAtOnce"

  ec2_tag_filter {
    key   = "Name"
    type  = "KEY_AND_VALUE"
    value = "${var.project_name}-target"
  }

  deployment_style {
    deployment_option = "WITHOUT_TRAFFIC_CONTROL"
    deployment_type   = "IN_PLACE"
  }

  auto_rollback_configuration {
    enabled     = true
    events      = ["DEPLOYMENT_FAILURE"]
  }
}
