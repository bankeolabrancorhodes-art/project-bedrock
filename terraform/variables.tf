variable "student_id" {
  description = "AltSchool student ID in lowercase alphanumeric format"
  type        = string
}

variable "aws_region" {
  description = "AWS deployment region"
  type        = string
  default     = "us-east-1"
}

variable "project_tag" {
  description = "Mandatory project tag"
  type        = string
  default     = "barakat-2026-capstone"
}

variable "use_emulator" {
  description = "Use the local AWS emulator during rehearsal"
  type        = bool
  default     = false
}

variable "github_repository" {
  description = "GitHub repository in owner/repository format"
  type        = string
  default     = "bankeolabrancorhodes-art/project-bedrock"
}

variable "budget_alert_email" {
  description = "Email address for the AWS budget alert"
  type        = string
  default     = "bankeolabrancorhodes@gmail.com"
}

