resource "meraki_appliance_firewalled_service" "this" {
  for_each = var.firewalled_services

  network_id  = meraki_network.this.id
  service     = each.key
  access      = each.value.access
  allowed_ips = each.value.allowed_ips
}

# The provider never reads blocked_url_categories back (the API returns category objects),
# so importing shows a one-time update that rewrites the same categories, and dashboard
# changes to categories are not detected as drift.
resource "meraki_appliance_content_filtering" "this" {
  count = var.content_filtering != null ? 1 : 0

  network_id             = meraki_network.this.id
  blocked_url_categories = var.content_filtering.blocked_url_categories
  allowed_url_patterns   = var.content_filtering.allowed_url_patterns
  blocked_url_patterns   = var.content_filtering.blocked_url_patterns
  url_category_list_size = var.content_filtering.url_category_list_size
}

resource "meraki_appliance_security_malware" "this" {
  count = var.security_malware != null ? 1 : 0

  network_id    = meraki_network.this.id
  mode          = var.security_malware.mode
  allowed_urls  = var.security_malware.allowed_urls
  allowed_files = var.security_malware.allowed_files
}

resource "meraki_appliance_network_security_intrusion" "this" {
  count = var.security_intrusion != null ? 1 : 0

  network_id                       = meraki_network.this.id
  mode                             = var.security_intrusion.mode
  ids_rulesets                     = var.security_intrusion.ids_rulesets
  protected_networks_use_default   = var.security_intrusion.protected_networks_use_default
  protected_networks_included_cidr = var.security_intrusion.protected_networks_included_cidr
  protected_networks_excluded_cidr = var.security_intrusion.protected_networks_excluded_cidr
}

resource "meraki_appliance_settings" "this" {
  count = var.appliance_settings != null ? 1 : 0

  network_id             = meraki_network.this.id
  client_tracking_method = var.appliance_settings.client_tracking_method
  deployment_mode        = var.appliance_settings.deployment_mode
  dynamic_dns_enabled    = var.appliance_settings.dynamic_dns_enabled
  dynamic_dns_prefix     = var.appliance_settings.dynamic_dns_prefix
}

resource "meraki_appliance_traffic_shaping_uplink_bandwidth" "this" {
  count = var.uplink_bandwidth != null ? 1 : 0

  network_id          = meraki_network.this.id
  wan1_limit_up       = var.uplink_bandwidth.wan1_limit_up
  wan1_limit_down     = var.uplink_bandwidth.wan1_limit_down
  wan2_limit_up       = var.uplink_bandwidth.wan2_limit_up
  wan2_limit_down     = var.uplink_bandwidth.wan2_limit_down
  cellular_limit_up   = var.uplink_bandwidth.cellular_limit_up
  cellular_limit_down = var.uplink_bandwidth.cellular_limit_down
}

resource "meraki_appliance_site_to_site_vpn" "this" {
  count = var.site_to_site_vpn != null ? 1 : 0

  network_id            = meraki_network.this.id
  mode                  = var.site_to_site_vpn.mode
  hubs                  = var.site_to_site_vpn.hubs
  subnets               = var.site_to_site_vpn.subnets
  subnet_nat_is_allowed = var.site_to_site_vpn.subnet_nat_is_allowed
  nat_traversal_mode    = var.site_to_site_vpn.nat_traversal_mode
}
