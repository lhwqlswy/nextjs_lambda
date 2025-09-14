variable "project_name" {
  description = "プロジェクト名"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.project_name))
    error_message = "プロジェクト名は小文字、数字、ハイフンのみ使用可能です。"
  }
}

variable "environment" {
  description = "環境名（dev、staging、prod等）"
  type        = string

  validation {
    condition     = contains(["dev", "staging", "prod"], var.environment)
    error_message = "環境名はdev、staging、prodのいずれかである必要があります。"
  }
}

variable "service_name" {
  description = "サービス名"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9-]+$", var.service_name))
    error_message = "サービス名は小文字、数字、ハイフンのみ使用可能です。"
  }
}

variable "domain_name" {
  description = "AWSで登録したドメイン名"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9.-]+$", var.domain_name))
    error_message = "ドメイン名は小文字、数字、ドット、ハイフンのみ使用可能です。"
  }
}
