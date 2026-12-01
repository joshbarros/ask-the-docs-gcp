variable "project_id" {
  type    = string
  default = "free-credits-461021"
}

variable "region" {
  type    = string
  default = "us-central1"
}

variable "image_web" {
  type    = string
  default = "us-central1-docker.pkg.dev/free-credits-461021/ask-the-docs/web:latest"
}

variable "image_api" {
  type    = string
  default = "us-central1-docker.pkg.dev/free-credits-461021/ask-the-docs/api:latest"
}

variable "openrouter_api_key" {
  type      = string
  sensitive = true
}

variable "openrouter_model" {
  type    = string
  default = "deepseek/deepseek-chat"
}
