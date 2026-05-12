# Folder: Log Health
# YAML sources: monitors/log-health/

resource "groundcover_monitor" "log_error_rate_high" {
  monitor_yaml = file("${path.module}/monitors/log-health/log-error-rate-high.yaml")
}

resource "groundcover_monitor" "log_fatal_panic_spike" {
  monitor_yaml = file("${path.module}/monitors/log-health/log-fatal-panic-spike.yaml")
}

resource "groundcover_monitor" "service_log_silence" {
  monitor_yaml = file("${path.module}/monitors/log-health/service-log-silence.yaml")
}

resource "groundcover_monitor" "log_exception_spike" {
  monitor_yaml = file("${path.module}/monitors/log-health/log-exception-spike.yaml")
}
