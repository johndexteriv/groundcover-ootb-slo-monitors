variable "groundcover_api_key" {
  type        = string
  description = "groundcover API key — generate at Settings > API Keys"
  sensitive   = true
}

variable "groundcover_backend_id" {
  type        = string
  description = "groundcover Backend ID — visible at Settings > General"
}

variable "google_sre_slos" {
  description = <<-EOT
    Google SRE-style service level objectives to manage as groundcover monitors.

    Each entry creates rolling-window compliance monitors and multi-window burn-rate
    monitors for availability and latency. SQL predicates are intentionally explicit
    because trace schemas differ between eBPF and manually ingested OpenTelemetry.
    Validate the predicates in Grafana Explore against ClickHouse before applying
    them broadly.
  EOT

  type = map(object({
    display_name              = optional(string)
    cluster                   = string
    env                       = optional(string, "")
    namespace                 = string
    workload                  = string
    filter_sql                = optional(string, "kind = 'server'")
    availability_failure_sql  = optional(string, "(status = 'error' OR http_status_code >= 500)")
    latency_good_sql          = optional(string)
    window_days               = optional(number, 30)
    availability_target       = optional(number, 99.9)
    latency_target            = optional(number, 99.0)
    latency_threshold_seconds = optional(number, 1)
    latency_percentile        = optional(number, 99)
    page_burn_rate            = optional(number, 14.4)
    ticket_burn_rate          = optional(number, 1)
  }))

  default = {}

  validation {
    condition = alltrue([
      for slo in values(var.google_sre_slos) :
      slo.availability_target > 0 && slo.availability_target < 100 &&
      slo.latency_target > 0 && slo.latency_target < 100 &&
      slo.window_days > 0 &&
      slo.latency_threshold_seconds > 0 &&
      slo.page_burn_rate > 0 &&
      slo.ticket_burn_rate > 0
    ])
    error_message = "SLO targets must be between 0 and 100, and windows/thresholds/burn rates must be positive."
  }
}
