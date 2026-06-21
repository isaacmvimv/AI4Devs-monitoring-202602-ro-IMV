# --- Integración AWS ↔ Datadog via delegación de rol IAM ---

data "aws_caller_identity" "current" {}

resource "datadog_integration_aws_account" "main" {
  aws_account_id = data.aws_caller_identity.current.account_id
  aws_partition  = "aws"
  aws_regions {
    include_only = [var.aws_region]
  }
  auth_config {
    aws_auth_config_role {
      role_name = "DatadogIntegrationRole"
    }
  }
  metrics_config {
    enabled            = true
    automute_enabled   = true
    namespace_filters {
      include_only = ["AWS/EC2"]
    }
    tag_filters {
      namespace = "AWS/EC2"
      tags      = ["Datadog:true"]
    }
  }
  resources_config {
    cloud_security_posture_management_collection = false
    extended_collection                          = false
  }
  traces_config {
    xray_services {
      include_only = []
    }
  }
  logs_config {
    lambda_forwarder {}
  }
}

resource "aws_iam_role" "datadog_integration_role" {
  name = "DatadogIntegrationRole"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::464622532012:root"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "sts:ExternalId" = datadog_integration_aws_account.main.auth_config.aws_auth_config_role.external_id
          }
        }
      }
    ]
  })
}

resource "aws_iam_policy" "datadog_policy" {
  name        = "DatadogIntegrationPolicy"
  description = "Permisos para que Datadog lea métricas de AWS"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:Get*",
          "cloudwatch:List*",
          "ec2:Describe*",
          "logs:DescribeLogGroups",
          "logs:DescribeLogStreams",
          "logs:GetLogEvents",
          "logs:FilterLogEvents",
          "tag:GetResources",
          "tag:GetTagKeys",
          "tag:GetTagValues"
        ]
        Resource = "*"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "datadog_policy_attach" {
  role       = aws_iam_role.datadog_integration_role.name
  policy_arn = aws_iam_policy.datadog_policy.arn
}
