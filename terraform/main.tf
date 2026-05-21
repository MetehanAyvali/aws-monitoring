# Provider: Terraform'a "AWS kullanacağım" diyoruz
provider "aws" {
  region = var.aws_region
}

# Security Group — HTTP ve SSH trafiğine izin ver
resource "aws_security_group" "web_sg" {
  name        = "${var.project_name}-sg"
  description = "HTTP ve SSH icin"

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# EC2 Instance
resource "aws_instance" "web" {
  ami                    = "ami-0a261c0e5f51090b1"
  instance_type          = var.instance_type
  vpc_security_group_ids = [aws_security_group.web_sg.id]

  user_data = file("${path.module}/user_data.sh")

  tags = {
    Name    = "${var.project_name}-server"
    Project = var.project_name
  }
}

# SNS Topic — bildirim merkezi
resource "aws_sns_topic" "alerts" {
  name = "${var.project_name}-alerts"
}

# SNS Subscription — e-postaya abone ol
resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.alerts.arn
  protocol  = "email"
  endpoint  = var.alert_email
}

# CloudWatch Alarm — CPU %80 geçerse tetikle
resource "aws_cloudwatch_metric_alarm" "cpu_high" {
  alarm_name          = "${var.project_name}-cpu-yuksek"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = 2
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 60
  statistic           = "Average"
  threshold           = 80

  dimensions = {
    InstanceId = aws_instance.web.id
  }

  alarm_description = "CPU kullanimi 2 dakika boyunca %80 uzerinde"
  alarm_actions     = [aws_sns_topic.alerts.arn]
  ok_actions        = [aws_sns_topic.alerts.arn]
}

# CloudWatch Dashboard
resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "${var.project_name}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6
        properties = {
          title   = "CPU Kullanimi (%)"
          metrics = [["AWS/EC2", "CPUUtilization", "InstanceId", aws_instance.web.id]]
          period  = 60
          stat    = "Average"
          view    = "timeSeries"
          region  = var.aws_region
        }
      },
      {
        type   = "alarm"
        x      = 0
        y      = 6
        width  = 12
        height = 3
        properties = {
          title  = "Aktif Alarmlar"
          alarms = [aws_cloudwatch_metric_alarm.cpu_high.arn]
        }
      }
    ]
  })
}
