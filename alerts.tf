locals {
  webhook_ids = { for name, w in meraki_network_webhook_http_server.this : name => w.id }
}

resource "meraki_network_alerts_settings" "this" {
  count = var.alert_settings != null ? 1 : 0

  network_id                           = meraki_network.this.id
  default_destinations_emails          = var.alert_settings.default_destinations.emails
  default_destinations_all_admins      = var.alert_settings.default_destinations.all_admins
  default_destinations_snmp            = var.alert_settings.default_destinations.snmp
  default_destinations_http_server_ids = [for n in var.alert_settings.default_destinations.webhooks : local.webhook_ids[n]]
  muting_by_port_schedules_enabled     = var.alert_settings.muting_by_port_schedules_enabled

  alerts = [
    for a in var.alert_settings.alerts : {
      type                               = a.type
      enabled                            = a.enabled
      alert_destinations_emails          = a.destinations.emails
      alert_destinations_all_admins      = a.destinations.all_admins
      alert_destinations_snmp            = a.destinations.snmp
      alert_destinations_http_server_ids = [for n in a.destinations.webhooks : local.webhook_ids[n]]
      alert_destinations_sms_numbers     = a.destinations.sms_numbers
      filters_timeout                    = a.filters.timeout
      filters_threshold                  = a.filters.threshold
      filters_period                     = a.filters.period
      filters_selector                   = a.filters.selector
      filters_min_duration               = a.filters.min_duration
      filters_lookback_window            = a.filters.lookback_window
      filters_failure_type               = a.filters.failure_type
      filters_priority                   = a.filters.priority
      filters_regex                      = a.filters.regex
      filters_name                       = a.filters.name
      filters_tag                        = a.filters.tag
      filters_ssid_num                   = a.filters.ssid_num
      filters_serials                    = a.filters.serials
    }
  ]
}
