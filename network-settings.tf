resource "meraki_network_traffic_analysis" "this" {
  count = var.traffic_analysis_mode != null ? 1 : 0

  network_id             = meraki_network.this.id
  mode                   = var.traffic_analysis_mode
  custom_pie_chart_items = []
}

resource "meraki_network_settings" "this" {
  count = var.network_settings != null ? 1 : 0

  network_id                 = meraki_network.this.id
  local_status_page_enabled  = var.network_settings.local_status_page_enabled
  remote_status_page_enabled = var.network_settings.remote_status_page_enabled
  secure_port_enabled        = var.network_settings.secure_port_enabled
  named_vlans_enabled        = var.network_settings.named_vlans_enabled

  local_status_page_authentication_enabled  = var.network_settings.local_status_page_authentication.enabled
  local_status_page_authentication_username = var.network_settings.local_status_page_authentication.username

  # Write-only: the password comes from the ephemeral local_status_page_password input and never
  # lands in state. Without a password_version the dashboard keeps its current password.
  local_status_page_authentication_password_wo         = local.status_page_password_managed ? var.local_status_page_password : null
  local_status_page_authentication_password_wo_version = var.network_settings.local_status_page_authentication.password_version

  lifecycle {
    precondition {
      condition     = !local.status_page_password_managed || var.local_status_page_password != null
      error_message = "network_settings sets a status page password_version but local_status_page_password is null."
    }
  }
}

locals {
  status_page_password_managed = try(var.network_settings.local_status_page_authentication.password_version != null, false)
}
