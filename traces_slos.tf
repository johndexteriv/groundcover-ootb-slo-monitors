# Folder: Application SLOs - Traces
# YAML sources: monitors/application-slos-traces/

resource "groundcover_monitor" "service_error_rate_high" {
  monitor_yaml = file("${path.module}/monitors/application-slos-traces/service-error-rate-high.yaml")
}

resource "groundcover_monitor" "service_p99_latency_high" {
  monitor_yaml = file("${path.module}/monitors/application-slos-traces/service-p99-latency-high.yaml")
}

resource "groundcover_monitor" "service_throughput_drop" {
  monitor_yaml = file("${path.module}/monitors/application-slos-traces/service-throughput-drop.yaml")
}

resource "groundcover_monitor" "http_5xx_errors_high" {
  monitor_yaml = file("${path.module}/monitors/application-slos-traces/http-5xx-errors-high.yaml")
}

resource "groundcover_monitor" "grpc_error_rate_high" {
  monitor_yaml = file("${path.module}/monitors/application-slos-traces/grpc-error-rate-high.yaml")
}

resource "groundcover_monitor" "slow_error_latency" {
  monitor_yaml = file("${path.module}/monitors/application-slos-traces/slow-error-latency.yaml")
}

resource "groundcover_monitor" "service_traffic_spike" {
  monitor_yaml = file("${path.module}/monitors/application-slos-traces/service-traffic-spike.yaml")
}
