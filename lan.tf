resource "meraki_appliance_vlan" "this" {
  for_each = var.vlans

  network_id                = meraki_network.this.id
  vlan_id                   = each.key
  name                      = each.value.name
  subnet                    = each.value.subnet
  appliance_ip              = each.value.appliance_ip
  dhcp_handling             = each.value.dhcp_handling
  dhcp_lease_time           = each.value.dhcp_lease_time
  dhcp_boot_options_enabled = each.value.dhcp_boot_options
  dhcp_options              = []
  dns_nameservers           = join("\n", each.value.dns_nameservers)
  mandatory_dhcp_enabled    = each.value.mandatory_dhcp_enabled
  ipv6_enabled              = false
  reserved_ip_ranges        = each.value.reserved_ip_ranges
  fixed_ip_assignments      = each.value.fixed_ip_assignments
  uplinks                   = each.value.uplinks

  lifecycle {
    precondition {
      condition     = var.vlans_enabled
      error_message = "vlans requires vlans_enabled = true."
    }
  }

  depends_on = [meraki_appliance_vlans_settings.this]
}

resource "meraki_appliance_single_lan" "this" {
  count = var.single_lan != null ? 1 : 0

  network_id             = meraki_network.this.id
  subnet                 = var.single_lan.subnet
  appliance_ip           = var.single_lan.appliance_ip
  mandatory_dhcp_enabled = var.single_lan.mandatory_dhcp_enabled
  ipv6_enabled           = false

  lifecycle {
    precondition {
      condition     = !var.vlans_enabled
      error_message = "single_lan requires vlans_enabled = false."
    }
  }
}

resource "meraki_appliance_port" "this" {
  for_each = var.appliance_ports

  network_id            = meraki_network.this.id
  port_id               = each.key
  enabled               = each.value.enabled
  type                  = each.value.type
  vlan                  = each.value.vlan
  allowed_vlans         = each.value.allowed_vlans
  drop_untagged_traffic = each.value.drop_untagged_traffic
  access_policy         = each.value.access_policy
}
