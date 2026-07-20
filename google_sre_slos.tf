# Folder: Google SRE-style SLOs
# YAML sources: monitors/google-sre-slos/*.yaml.tftpl

locals {
  google_sre_slos = {
    for key, slo in var.google_sre_slos : key => {
      name                      = coalesce(slo.display_name, key)
      cluster                   = slo.cluster
      env                       = slo.env
      namespace                 = slo.namespace
      workload                  = slo.workload
      filter_sql                = slo.filter_sql
      availability_failure_sql  = slo.availability_failure_sql
      latency_good_sql          = coalesce(slo.latency_good_sql, "duration_seconds <= ${slo.latency_threshold_seconds}")
      window_days               = slo.window_days
      availability_slo          = slo.availability_target
      availability_error_budget = 1 - (slo.availability_target / 100)
      latency_slo               = slo.latency_target
      latency_error_budget      = 1 - (slo.latency_target / 100)
      latency_threshold_seconds = slo.latency_threshold_seconds
      latency_percentile        = slo.latency_percentile
      page_burn_rate            = slo.page_burn_rate
      ticket_burn_rate          = slo.ticket_burn_rate
    }
  }
}

resource "groundcover_monitor" "slo_availability_compliance" {
  for_each = local.google_sre_slos

  monitor_yaml = templatefile("${path.module}/monitors/google-sre-slos/availability-compliance.yaml.tftpl", each.value)
}

resource "groundcover_monitor" "slo_availability_page_burn" {
  for_each = local.google_sre_slos

  monitor_yaml = templatefile("${path.module}/monitors/google-sre-slos/availability-burn-rate.yaml.tftpl", merge(each.value, {
    alert_kind       = "page"
    short_window     = "5 minute"
    long_window      = "1 hour"
    burn_rate        = each.value.page_burn_rate
    severity         = "S1"
    pending_for      = "2m0s"
    alert_budget_pct = 2
  }))
}

resource "groundcover_monitor" "slo_availability_ticket_burn" {
  for_each = local.google_sre_slos

  monitor_yaml = templatefile("${path.module}/monitors/google-sre-slos/availability-burn-rate.yaml.tftpl", merge(each.value, {
    alert_kind       = "ticket"
    short_window     = "2 hour"
    long_window      = "1 day"
    burn_rate        = each.value.ticket_burn_rate
    severity         = "S2"
    pending_for      = "15m0s"
    alert_budget_pct = 10
  }))
}

resource "groundcover_monitor" "slo_latency_compliance" {
  for_each = local.google_sre_slos

  monitor_yaml = templatefile("${path.module}/monitors/google-sre-slos/latency-compliance.yaml.tftpl", each.value)
}

resource "groundcover_monitor" "slo_latency_page_burn" {
  for_each = local.google_sre_slos

  monitor_yaml = templatefile("${path.module}/monitors/google-sre-slos/latency-burn-rate.yaml.tftpl", merge(each.value, {
    alert_kind       = "page"
    short_window     = "5 minute"
    long_window      = "1 hour"
    burn_rate        = each.value.page_burn_rate
    severity         = "S1"
    pending_for      = "2m0s"
    alert_budget_pct = 2
  }))
}

resource "groundcover_monitor" "slo_latency_ticket_burn" {
  for_each = local.google_sre_slos

  monitor_yaml = templatefile("${path.module}/monitors/google-sre-slos/latency-burn-rate.yaml.tftpl", merge(each.value, {
    alert_kind       = "ticket"
    short_window     = "2 hour"
    long_window      = "1 day"
    burn_rate        = each.value.ticket_burn_rate
    severity         = "S2"
    pending_for      = "15m0s"
    alert_budget_pct = 10
  }))
}
