variable "aws_region" {
  description = "AWS bölgesi"
  default     = "eu-central-1"
}

variable "alert_email" {
  description = "Alarm gelince bildirim gidecek e-posta"
  type        = string
}

variable "instance_type" {
  description = "EC2 makine tipi"
  default     = "t2.micro"
}

variable "project_name" {
  description = "Proje adı"
  default     = "aws-monitoring"
}
