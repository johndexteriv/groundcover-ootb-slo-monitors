# groundcover SLO Monitors

Terraform-managed groundcover monitors grouped into three folders (categories).

---

## Monitor Folders

| Folder | File | # Monitors | Data source |
|--------|------|-----------|-------------|
| **ootb sensor metric slos** | `ootb_sensor_metric_slos.tf` | 12 | `groundcover_` sensor metrics |
| **Application SLOs - Traces** | `traces_slos.tf` | 7 | Distributed traces (gcQL) |
| **Log Health** | `log_health.tf` | 4 | Structured logs (gcQL) |
| **Google SRE SLOs** | `google_sre_slos.tf` | 6 per service | Distributed traces (ClickHouse SQL) |

---

## Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/install) ≥ 1.3
- A groundcover API key — generate at **Settings → API Keys**
- Your groundcover Backend ID — visible at **Settings → General**

---

## Quick start: deploy everything

```bash
cd groundcover-slos

# Supply credentials as env vars (never commit secrets)
export TF_VAR_groundcover_api_key="gc_..."
export TF_VAR_groundcover_backend_id="your-backend-id"

terraform init
terraform plan     # review what will be created
terraform apply
```

---

## Deploy only selected monitors

Each monitor is an independent Terraform resource. Use `-target` to deploy
individual monitors or entire files.

### Deploy a single monitor

```bash
terraform apply -target=groundcover_monitor.container_cpu_usage_high
```

### Deploy only the ootb sensor metric slos folder

```bash
terraform apply \
  -target=groundcover_monitor.container_cpu_usage_high \
  -target=groundcover_monitor.container_memory_usage_high \
  -target=groundcover_monitor.container_oom_kill \
  -target=groundcover_monitor.container_high_restart_rate \
  -target=groundcover_monitor.container_cpu_throttling_high \
  -target=groundcover_monitor.pod_crashloop_backoff \
  -target=groundcover_monitor.deployment_unavailable_replicas \
  -target=groundcover_monitor.node_not_ready \
  -target=groundcover_monitor.daemonset_pods_unavailable \
  -target=groundcover_monitor.container_memory_over_request \
  -target=groundcover_monitor.container_network_errors \
  -target=groundcover_monitor.container_io_pressure
```

### Deploy only traces SLOs

```bash
terraform apply \
  -target=groundcover_monitor.service_error_rate_high \
  -target=groundcover_monitor.service_p99_latency_high \
  -target=groundcover_monitor.service_throughput_drop \
  -target=groundcover_monitor.http_5xx_errors_high \
  -target=groundcover_monitor.grpc_error_rate_high \
  -target=groundcover_monitor.slow_error_latency \
  -target=groundcover_monitor.service_traffic_spike
```

### Deploy only log health monitors

```bash
terraform apply \
  -target=groundcover_monitor.log_error_rate_high \
  -target=groundcover_monitor.log_fatal_panic_spike \
  -target=groundcover_monitor.service_log_silence \
  -target=groundcover_monitor.log_exception_spike
```

---

## Google-style SLO management

`google_sre_slos.tf` adds a higher-level SLO management layer on top of the
raw monitors. Instead of creating one-off threshold alerts, define a service
objective in `google_sre_slos` and Terraform generates:

- availability compliance over the rolling SLO window
- latency compliance over the rolling SLO window
- availability page burn alert using 5m + 1h windows
- availability ticket burn alert using 2h + 1d windows
- latency page burn alert using 5m + 1h windows
- latency ticket burn alert using 2h + 1d windows

This follows the Google SRE pattern:

```text
SLI = good events / total events
SLO = target for that SLI over a window
error budget = 1 - SLO target
burn rate = observed bad-event ratio / error budget
```

Start from the example:

```bash
cp examples/google-sre-slos.tfvars.example terraform.tfvars
terraform plan
```

Example definition:

```hcl
google_sre_slos = {
  checkout = {
    display_name              = "Checkout API"
    cluster                   = "shopiq-cluster-a"
    env                       = "prod"
    namespace                 = "shopiq"
    workload                  = "checkout-service"
    window_days               = 30
    availability_target       = 99.9
    latency_target            = 99.0
    latency_threshold_seconds = 1
    latency_good_sql          = "duration_seconds <= 1"
    filter_sql                = "kind = 'server'"
    availability_failure_sql  = "(status = 'error' OR http_status_code >= 500)"
  }
}
```

The SQL predicates are intentionally configurable because trace schemas can vary
between eBPF traces and manually ingested OpenTelemetry. Validate the generated
queries in Grafana Explore using the `ClickHouse@groundcover` datasource before
rolling them out broadly. The monitor SQL assumes the standard groundcover
ClickHouse `traces` table with `start_timestamp`, `cluster`, `env`,
`namespace`, `workload`, `kind`, `status`, `http_status_code`, and
`duration_seconds` fields.

Key knobs:

| Field | Meaning |
|-------|---------|
| `availability_target` | Percent of requests that must be successful across the SLO window |
| `availability_failure_sql` | ClickHouse predicate that marks a request as bad for availability |
| `latency_target` | Percent of requests that must satisfy the latency objective |
| `latency_good_sql` | ClickHouse predicate that marks a request as good for latency |
| `window_days` | Rolling compliance window, commonly 30 days |
| `page_burn_rate` | Fast burn threshold; default `14.4` |
| `ticket_burn_rate` | Slow burn threshold; default `1` |

Deploy only the generated Google SRE SLO monitors:

```bash
terraform apply \
  -target=groundcover_monitor.slo_availability_compliance \
  -target=groundcover_monitor.slo_availability_page_burn \
  -target=groundcover_monitor.slo_availability_ticket_burn \
  -target=groundcover_monitor.slo_latency_compliance \
  -target=groundcover_monitor.slo_latency_page_burn \
  -target=groundcover_monitor.slo_latency_ticket_burn
```

---

## Tuning thresholds

All thresholds are intentionally conservative. Edit the `values` field inside
each `monitor_yaml` block before applying, or override via a local variable:

```hcl
# Example: increase the CPU alert threshold to 90%
# Edit ootb_sensor_metric_slos.tf → container_cpu_usage_high → values: [90]
```

Key thresholds to review per environment:

| Monitor | Default threshold | Tune when |
|---------|-----------------|-----------|
| Container CPU Usage High | 85% | Low-traffic services idle near 85% |
| Container Memory Usage High | 85% | JVM/Go services with aggressive GC |
| Container High Restart Rate | 3 restarts / 15m | Scheduled jobs that restart often |
| Container CPU Throttling | 25% | Batch workloads with bursty CPU |
| High Service Error Rate | 10 errors/min | High-volume APIs |
| High P99 Latency | 1000ms | Latency-sensitive endpoints |
| High Error Log Rate | 20 lines/min | Verbose logging services |
| Exception Spike | 50 exceptions/5m | High-throughput services |

---

## Remove a monitor

```bash
terraform destroy -target=groundcover_monitor.node_not_ready
```

---

## State management (team use)

For shared use, store Terraform state remotely:

```hcl
# Add to main.tf
terraform {
  backend "s3" {
    bucket = "your-tf-state-bucket"
    key    = "groundcover/slos/terraform.tfstate"
    region = "us-east-1"
  }
}
```
