output "instance_ip" {
  description = "EC2 sunucunun IP adresi"
  value       = aws_instance.web.public_ip
}

output "dashboard_url" {
  description = "CloudWatch Dashboard linki"
  value       = "https://${var.aws_region}.console.aws.amazon.com/cloudwatch/home#dashboards:name=${aws_cloudwatch_dashboard.main.dashboard_name}"
}

output "sns_topic_arn" {
  description = "SNS Topic ARN"
  value       = aws_sns_topic.alerts.arn
}
