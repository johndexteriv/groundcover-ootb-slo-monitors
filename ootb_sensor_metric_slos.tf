# Folder: ootb sensor metric slos
# YAML sources: monitors/ootb-sensor-metric-slos/

resource "groundcover_monitor" "container_cpu_usage_high" {
  monitor_yaml = file("${path.module}/monitors/ootb-sensor-metric-slos/container-cpu-usage-high.yaml")
}

resource "groundcover_monitor" "container_memory_usage_high" {
  monitor_yaml = file("${path.module}/monitors/ootb-sensor-metric-slos/container-memory-usage-high.yaml")
}

resource "groundcover_monitor" "container_oom_kill" {
  monitor_yaml = file("${path.module}/monitors/ootb-sensor-metric-slos/container-oom-kill.yaml")
}

resource "groundcover_monitor" "container_high_restart_rate" {
  monitor_yaml = file("${path.module}/monitors/ootb-sensor-metric-slos/container-high-restart-rate.yaml")
}

resource "groundcover_monitor" "container_cpu_throttling_high" {
  monitor_yaml = file("${path.module}/monitors/ootb-sensor-metric-slos/container-cpu-throttling-high.yaml")
}

resource "groundcover_monitor" "pod_crashloop_backoff" {
  monitor_yaml = file("${path.module}/monitors/ootb-sensor-metric-slos/pod-crashloop-backoff.yaml")
}

resource "groundcover_monitor" "deployment_unavailable_replicas" {
  monitor_yaml = file("${path.module}/monitors/ootb-sensor-metric-slos/deployment-unavailable-replicas.yaml")
}

resource "groundcover_monitor" "node_not_ready" {
  monitor_yaml = file("${path.module}/monitors/ootb-sensor-metric-slos/node-not-ready.yaml")
}

resource "groundcover_monitor" "daemonset_pods_unavailable" {
  monitor_yaml = file("${path.module}/monitors/ootb-sensor-metric-slos/daemonset-pods-unavailable.yaml")
}

resource "groundcover_monitor" "container_memory_over_request" {
  monitor_yaml = file("${path.module}/monitors/ootb-sensor-metric-slos/container-memory-over-request.yaml")
}

resource "groundcover_monitor" "container_network_errors" {
  monitor_yaml = file("${path.module}/monitors/ootb-sensor-metric-slos/container-network-errors.yaml")
}

resource "groundcover_monitor" "container_io_pressure" {
  monitor_yaml = file("${path.module}/monitors/ootb-sensor-metric-slos/container-io-pressure.yaml")
}
