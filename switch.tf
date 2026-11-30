locals {
  stacked_switch_keys = toset(flatten([for s in var.switch_stacks : s.switch_keys]))

  # Expand "1-3,5" style port specs into one item per port.
  switch_port_items = {
    for key, groups in var.switch_ports : key => flatten([
      for g in groups : [
        for port in flatten([
          for part in split(",", g.ports) : (
            length(split("-", part)) == 2
            ? [for n in range(tonumber(split("-", part)[0]), tonumber(split("-", part)[1]) + 1) : tostring(n)]
            : [trimspace(part)]
          )
          ]) : merge(
          { dai_trusted = false, profile_enabled = false, profile_id = "" },
          { for k, v in g : k => v if k != "ports" },
          { port_id = port },
        )
      ]
    ])
  }
}

resource "meraki_switch_settings" "this" {
  count = var.switch_settings != null ? 1 : 0

  network_id                        = meraki_network.this.id
  vlan                              = var.switch_settings.vlan
  use_combined_power                = var.switch_settings.use_combined_power
  power_exceptions                  = []
  uplink_client_sampling_enabled    = var.switch_settings.uplink_client_sampling_enabled
  mac_blocklist_enabled             = var.switch_settings.mac_blocklist_enabled
  uplink_selection_failback_enabled = var.switch_settings.uplink_selection_failback_enabled
  uplink_selection_candidates       = var.switch_settings.uplink_selection_candidates
}

resource "meraki_switch_stp" "this" {
  count = var.switch_settings != null ? 1 : 0

  network_id   = meraki_network.this.id
  rstp_enabled = var.switch_settings.rstp_enabled
  # One entry per priority: on refresh the provider merges every entry sharing a priority
  # into one, so per-switch/per-stack entries would show a perpetual diff.
  stp_bridge_priority = length(local.stp_switches) + length(local.stp_stacks) == 0 ? [] : [{
    switches     = length(local.stp_switches) > 0 ? local.stp_switches : null
    stacks       = length(local.stp_stacks) > 0 ? local.stp_stacks : null
    stp_priority = var.switch_settings.stp_priority
  }]
}

locals {
  stp_switches = [for k, s in var.switches : s.serial if !contains(local.stacked_switch_keys, k)]
  stp_stacks   = [for k, _ in var.switch_stacks : meraki_switch_stack.this[k].id]
}

resource "meraki_switch_mtu" "this" {
  count = var.switch_settings != null ? 1 : 0

  network_id       = meraki_network.this.id
  default_mtu_size = var.switch_settings.default_mtu_size
  overrides        = []
}

resource "meraki_switch_dhcp_server_policy" "this" {
  count = var.switch_settings != null ? 1 : 0

  network_id             = meraki_network.this.id
  default_policy         = var.switch_settings.dhcp_default_policy
  allowed_servers        = var.switch_settings.dhcp_allowed_servers
  blocked_servers        = var.switch_settings.dhcp_blocked_servers
  alerts_email_enabled   = var.switch_settings.dhcp_alerts_email_enabled
  arp_inspection_enabled = var.switch_settings.dhcp_arp_inspection_enabled
}

resource "meraki_switch_access_control_lists" "this" {
  count = var.switch_settings != null ? 1 : 0

  network_id = meraki_network.this.id
  rules      = var.switch_settings.acl_rules
}

resource "meraki_switch_ports" "this" {
  for_each = local.switch_port_items

  organization_id = var.organization_id
  serial          = var.switches[each.key].serial
  items           = each.value

  depends_on = [meraki_switch_stack.this]
}
