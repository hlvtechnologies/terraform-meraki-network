locals {
  ssids = {
    for num, v in var.ssids : num => merge(v, {
      _bridge = v.ip_assignment_mode == "Bridge mode"
      _nat    = v.ip_assignment_mode == "NAT mode"
      _splash = v.splash_page != "None"
      _secure = v.auth_mode != "open"
    })
  }
}

resource "meraki_wireless_ssid" "this" {
  for_each = local.ssids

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
  availability_tags               = each.value.availability_tags
  band_selection                  = each.value.band_selection
  min_bitrate                     = each.value.min_bitrate
  mandatory_dhcp_enabled          = each.value.mandatory_dhcp_enabled
  default_vlan_id                 = each.value.default_vlan_id
  per_client_bandwidth_limit_up   = each.value.per_client_bandwidth_limit_up
  per_client_bandwidth_limit_down = each.value.per_client_bandwidth_limit_dn
  per_ssid_bandwidth_limit_up     = each.value.per_ssid_bandwidth_limit_up
  per_ssid_bandwidth_limit_down   = each.value.per_ssid_bandwidth_limit_dn
  speed_burst_enabled             = each.value.speed_burst_enabled

  lan_isolation_enabled       = each.value._bridge ? each.value.lan_isolation_enabled : null
  use_vlan_tagging            = each.value._bridge ? each.value.use_vlan_tagging : null
  named_vlans_tagging_enabled = each.value._bridge ? false : null

  adult_content_filtering_enabled    = each.value._nat ? each.value.adult_content_filtering_enabled : null
  dns_rewrite_enabled                = each.value._nat ? each.value.dns_rewrite_enabled : null
  dns_rewrite_dns_custom_nameservers = each.value._nat ? each.value.dns_rewrite_nameservers : null

  walled_garden_enabled = each.value._splash ? each.value.walled_garden_enabled : null

  dot11r_enabled  = each.value._secure ? each.value.dot11r_enabled : null
  dot11r_adaptive = each.value._secure ? each.value.dot11r_adaptive : null
  dot11w_enabled  = each.value._secure ? each.value.dot11w_enabled : null
  dot11w_required = each.value._secure ? each.value.dot11w_required : null

  # Write-only: the key comes from the ephemeral ssid_psks input and never lands in state.
  psk_wo         = each.value.psk_version != null ? var.ssid_psks[each.key] : null
  psk_wo_version = each.value.psk_version

  lifecycle {
    precondition {
      condition     = each.value.psk_version == null || contains(keys(var.ssid_psks), each.key)
      error_message = "SSID ${each.key} sets psk_version but has no key in ssid_psks."
    }
  }
}

resource "meraki_wireless_settings" "this" {
  count = var.wireless_settings != null ? 1 : 0

  network_id                                = meraki_network.this.id
  meshing_enabled                           = var.wireless_settings.meshing_enabled
  ipv6_bridge_enabled                       = var.wireless_settings.ipv6_bridge_enabled
  location_analytics_enabled                = var.wireless_settings.location_analytics_enabled
  led_lights_on                             = var.wireless_settings.led_lights_on
  multicast_to_unicast_conversion_enabled   = var.wireless_settings.multicast_to_unicast_conversion_enabled
  upgrade_strategy                          = var.wireless_settings.upgrade_strategy
  named_vlans_pool_dhcp_monitoring_enabled  = var.wireless_settings.named_vlans_pool_dhcp_monitoring_enabled
  named_vlans_pool_dhcp_monitoring_duration = var.wireless_settings.named_vlans_pool_dhcp_monitoring_duration
}
