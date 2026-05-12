variable "groundcover_api_key" {
  type        = string
  description = "groundcover API key — generate at Settings > API Keys"
  sensitive   = true
}

variable "groundcover_backend_id" {
  type        = string
  description = "groundcover Backend ID — visible at Settings > General"
}
