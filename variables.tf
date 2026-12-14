variable "credentails_file" { 
    type = string
}

variable "service_account_email" {
  type = string
}

variable "project_id" {
  type = string
}

variable "bucket_name" {
  type = string
}

variable "turbopuffer_service_account_email" {
  type = string
}

variable "enable_search" {
  type    = bool
  default = false
}
