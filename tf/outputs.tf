output "datadog_integration_role_arn" {
  description = "ARN del rol IAM usado por Datadog"
  value       = aws_iam_role.datadog_integration_role.arn
}

output "datadog_external_id" {
  description = "External ID para la integración Datadog-AWS"
  value       = datadog_integration_aws_account.main.auth_config.aws_auth_config_role.external_id
  sensitive   = true
}
