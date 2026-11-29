resource "meraki_wireless_ssid" "this" {
  for_each = var.ssids

  network_id                      = meraki_network.this.id
  number                          = each.key
  name                            = each.value.name
  enabled                         = each.value.enabled
  auth_mode                       = each.value.auth_mode
  encryption_mode                 = each.value.encryption_mode
  wpa_encryption_mode             = each.value.wpa_encryption_mode
  ip_assignment_mode              = each.value.ip_assignment_mode
  splash_page                     = each.value.splash_page
  visible                         = each.value.visible
  available_on_all_aps            = each.value.available_on_all_aps
  band_selection                  = each.value.band_selection
  min_bitrate                     = each.value.min_bitrate
  lan_isolation_enabled           = each.value.lan_isolation_enabled
  mandatory_dhcp_enabled          = each.value.mandatory_dhcp_enabled
  use_vlan_tagging                = each.value.use_vlan_tagging
  default_vlan_id                 = each.value.default_vlan_id
  per_client_bandwidth_limit_up   = each.value.per_client_bandwidth_limit_up
  per_client_bandwidth_limit_down = each.value.per_client_bandwidth_limit_dn
  per_ssid_bandwidth_limit_up     = each.value.per_ssid_bandwidth_limit_up
  per_ssid_bandwidth_limit_down   = each.value.per_ssid_bandwidth_limit_dn
  dot11r_enabled                  = each.value.dot11r_enabled
  dot11w_enabled                  = each.value.dot11w_enabled
  speed_burst_enabled             = each.value.speed_burst_enabled
}

resource "meraki_wireless_settings" "this" {
  count = var.wireless_settings != null ? 1 : 0

  network_id                              = meraki_network.this.id
  meshing_enabled                         = var.wireless_settings.meshing_enabled
  ipv6_bridge_enabled                     = var.wireless_settings.ipv6_bridge_enabled
  location_analytics_enabled              = var.wireless_settings.location_analytics_enabled
  led_lights_on                           = var.wireless_settings.led_lights_on
  multicast_to_unicast_conversion_enabled = var.wireless_settings.multicast_to_unicast_conversion_enabled
  upgrade_strategy                        = var.wireless_settings.upgrade_strategy
}
