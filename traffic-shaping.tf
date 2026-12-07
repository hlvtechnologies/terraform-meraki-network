resource "meraki_appliance_traffic_shaping" "this" {
  count = var.traffic_shaping != null && !var.emm_network ? 1 : 0

  network_id                  = meraki_network.this.id
  global_bandwidth_limit_up   = var.traffic_shaping.global_bandwidth_limit_up
  global_bandwidth_limit_down = var.traffic_shaping.global_bandwidth_limit_down
}

resource "meraki_appliance_traffic_shaping_rules" "this" {
  count = var.traffic_shaping != null && !var.emm_network ? 1 : 0

  network_id            = meraki_network.this.id
  default_rules_enabled = var.traffic_shaping.default_rules_enabled
  rules                 = var.traffic_shaping.rules
}

resource "meraki_appliance_traffic_shaping_uplink_selection" "this" {
  count = var.uplink_selection != null && !var.emm_network ? 1 : 0

  network_id                              = meraki_network.this.id
  active_active_auto_vpn_enabled          = var.uplink_selection.active_active_auto_vpn_enabled
  default_uplink                          = var.uplink_selection.default_uplink
  load_balancing_enabled                  = var.uplink_selection.load_balancing_enabled
  failover_and_failback_immediate_enabled = var.uplink_selection.failover_and_failback_immediate_enabled
  wan_traffic_uplink_preferences          = var.uplink_selection.wan_traffic_uplink_preferences
  vpn_traffic_uplink_preferences          = var.uplink_selection.vpn_traffic_uplink_preferences
}
