# 📦 Meraki Network Tofu Module

OpenTofu/Terraform module that creates a [Cisco Meraki network](https://developer.cisco.com/meraki/api-v1/) resource and attaches all of the trimmings.

## 🚀 Usage

```hcl
module "meraki_network_somewhere_usa" {
  source  = "hlvtechnologies/network"
  version = "~> 0.7"

  organization_id = "123456"
  network_name    = "Somewhere_USA"
  vlans_enabled   = false
  webhooks        = {}
  syslog_servers  = []

  # Optional appliance settings; each defaults to unmanaged.
  firewalled_services = {
    ICMP = { access = "unrestricted" }
    web  = { access = "blocked" }
  }
  content_filtering  = { blocked_url_categories = ["meraki:contentFiltering/category/C6"] }
  security_malware   = { mode = "enabled" }
  security_intrusion = { mode = "prevention", ids_rulesets = "balanced" }
  appliance_settings = { dynamic_dns_prefix = "somewhere" }
  uplink_bandwidth   = { wan1_limit_up = 1000000, wan1_limit_down = 1000000 }
  site_to_site_vpn = {
    mode    = "hub"
    subnets = [{ local_subnet = "10.0.0.0/24" }]
  }
  traffic_analysis_mode = "detailed"

  # LAN: VLANs (vlans_enabled = true) or a single LAN, plus MX LAN ports.
  vlans = {
    "1" = {
      name            = "Default"
      subnet          = "10.0.0.0/24"
      appliance_ip    = "10.0.0.1"
      dns_nameservers = ["10.0.0.53"]
      fixed_ip_assignments = {
        "00:11:22:33:44:55" = { ip = "10.0.0.10", name = "printer" }
      }
    }
  }
  appliance_ports = { "5" = { type = "trunk", vlan = 1 } }

  # Wireless: SSIDs keyed by slot number. PSKs are never sent, so the dashboard keeps its keys.
  ssids = {
    "0" = { name = "Office", encryption_mode = "wpa", wpa_encryption_mode = "WPA2 only", ip_assignment_mode = "Bridge mode" }
    "1" = { name = "Guest", encryption_mode = "wpa", wpa_encryption_mode = "WPA2 only", splash_page = "Click-through splash page" }
  }
  wireless_settings = {}

  # Switching: network-wide settings and per-switch port groups (keys of var.switches).
  switch_settings = { dhcp_alerts_email_enabled = true }
  switch_ports = {
    "switch-01" = [
      { ports = "1-46", type = "access", voice_vlan = 100, poe_enabled = true },
      { ports = "47-52" },
    ]
  }
}
```

> `switch_ports` uses the provider's bulk `meraki_switch_ports` resource (one per switch). List every port: removing a port from a managed switch resets it to defaults. Include stack ports as `type = "stack"`.

> SSID pre-shared keys are not managed. On import the provider reads the PSK into state, so the first plan shows `psk -> null` for each PSK SSID. Applying sends no PSK (the dashboard keeps it) and drops it from state.

> `single_lan` manages only the subnet and appliance IP: provider 1.16 has no single-LAN DHCP settings.

> `blocked_url_categories` is write-only in the provider: importing an existing network shows a one-time update, and dashboard changes to categories are not detected.

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
| ---- | ------- |
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.10.0 |
| <a name="requirement_meraki"></a> [meraki](#requirement\_meraki) | >= 1.16.0 |

## Providers

| Name | Version |
| ---- | ------- |
| <a name="provider_meraki"></a> [meraki](#provider\_meraki) | 1.16.0 |

## Modules

No modules.

## Resources

| Name | Type |
| ---- | ---- |
| [meraki_appliance_content_filtering.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_content_filtering) | resource |
| [meraki_appliance_firewalled_service.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_firewalled_service) | resource |
| [meraki_appliance_network_security_intrusion.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_network_security_intrusion) | resource |
| [meraki_appliance_port.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_port) | resource |
| [meraki_appliance_security_malware.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_security_malware) | resource |
| [meraki_appliance_settings.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_settings) | resource |
| [meraki_appliance_single_lan.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_single_lan) | resource |
| [meraki_appliance_site_to_site_vpn.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_site_to_site_vpn) | resource |
| [meraki_appliance_traffic_shaping.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_traffic_shaping) | resource |
| [meraki_appliance_traffic_shaping_rules.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_traffic_shaping_rules) | resource |
| [meraki_appliance_traffic_shaping_uplink_bandwidth.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_traffic_shaping_uplink_bandwidth) | resource |
| [meraki_appliance_traffic_shaping_uplink_selection.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_traffic_shaping_uplink_selection) | resource |
| [meraki_appliance_vlan.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_vlan) | resource |
| [meraki_appliance_vlans_settings.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/appliance_vlans_settings) | resource |
| [meraki_device.access_point](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/device) | resource |
| [meraki_device.gateway](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/device) | resource |
| [meraki_device.switch](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/device) | resource |
| [meraki_network.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/network) | resource |
| [meraki_network_alerts_settings.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/network_alerts_settings) | resource |
| [meraki_network_syslog_servers.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/network_syslog_servers) | resource |
| [meraki_network_traffic_analysis.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/network_traffic_analysis) | resource |
| [meraki_network_webhook_http_server.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/network_webhook_http_server) | resource |
| [meraki_switch_access_control_lists.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/switch_access_control_lists) | resource |
| [meraki_switch_dhcp_server_policy.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/switch_dhcp_server_policy) | resource |
| [meraki_switch_mtu.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/switch_mtu) | resource |
| [meraki_switch_ports.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/switch_ports) | resource |
| [meraki_switch_settings.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/switch_settings) | resource |
| [meraki_switch_stack.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/switch_stack) | resource |
| [meraki_switch_stp.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/switch_stp) | resource |
| [meraki_wireless_settings.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/wireless_settings) | resource |
| [meraki_wireless_ssid.this](https://registry.terraform.io/providers/ciscodevnet/meraki/latest/docs/resources/wireless_ssid) | resource |

## Inputs

| Name | Description | Type | Default | Required |
| ---- | ----------- | ---- | ------- | :------: |
| <a name="input_access_points"></a> [access\_points](#input\_access\_points) | Access points keyed by device name | <pre>map(object({<br/>    serial          = string<br/>    address         = optional(string, "")<br/>    latitude        = optional(number, 0)<br/>    longitude       = optional(number, 0)<br/>    move_map_marker = optional(bool, false)<br/>    notes           = optional(string, "")<br/>    tags            = optional(list(string), ["managed_by_tofu"])<br/>  }))</pre> | `{}` | no |
| <a name="input_alert_settings"></a> [alert\_settings](#input\_alert\_settings) | Network alert settings; alerts lists the alert types to manage (others are left as-is by the API). null leaves alert settings unmanaged. | <pre>object({<br/>    default_destinations = optional(object({<br/>      emails     = optional(list(string), [])<br/>      all_admins = optional(bool, false)<br/>      snmp       = optional(bool, false)<br/>      webhooks   = optional(list(string), []) # names from var.webhooks<br/>    }), {})<br/>    muting_by_port_schedules_enabled = optional(bool)<br/>    alerts = optional(list(object({<br/>      type    = string<br/>      enabled = optional(bool, true)<br/>      destinations = optional(object({<br/>        emails      = optional(list(string), [])<br/>        all_admins  = optional(bool, false)<br/>        snmp        = optional(bool, false)<br/>        webhooks    = optional(list(string), []) # names from var.webhooks<br/>        sms_numbers = optional(list(string))<br/>      }), {})<br/>      filters = optional(object({<br/>        timeout         = optional(number)<br/>        threshold       = optional(number)<br/>        period          = optional(number)<br/>        selector        = optional(string)<br/>        min_duration    = optional(number)<br/>        lookback_window = optional(number)<br/>        failure_type    = optional(string)<br/>        priority        = optional(string)<br/>        regex           = optional(string)<br/>        name            = optional(string)<br/>        tag             = optional(string)<br/>        ssid_num        = optional(number)<br/>        serials         = optional(set(string))<br/>      }), {})<br/>    })), [])<br/>  })</pre> | `null` | no |
| <a name="input_appliance_ports"></a> [appliance\_ports](#input\_appliance\_ports) | Appliance LAN ports keyed by port number | <pre>map(object({<br/>    enabled               = optional(bool, true)<br/>    type                  = optional(string, "trunk")<br/>    vlan                  = optional(number, 1)<br/>    allowed_vlans         = optional(string, "all")<br/>    drop_untagged_traffic = optional(bool, false)<br/>    access_policy         = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_appliance_settings"></a> [appliance\_settings](#input\_appliance\_settings) | Appliance settings (client tracking, deployment mode, dynamic DNS); null leaves them unmanaged | <pre>object({<br/>    client_tracking_method = optional(string, "MAC address")<br/>    deployment_mode        = optional(string, "routed")<br/>    dynamic_dns_enabled    = optional(bool, true)<br/>    dynamic_dns_prefix     = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_content_filtering"></a> [content\_filtering](#input\_content\_filtering) | Appliance content filtering; null leaves it unmanaged | <pre>object({<br/>    blocked_url_categories = optional(list(string), [])<br/>    allowed_url_patterns   = optional(list(string), [])<br/>    blocked_url_patterns   = optional(list(string), [])<br/>    url_category_list_size = optional(string)<br/>  })</pre> | `null` | no |
| <a name="input_emm_network"></a> [emm\_network](#input\_emm\_network) | Whether the network is an EMM network | `bool` | `false` | no |
| <a name="input_firewalled_services"></a> [firewalled\_services](#input\_firewalled\_services) | Appliance services (ICMP, web, SNMP) reachable on the WAN, keyed by service | <pre>map(object({<br/>    access      = string<br/>    allowed_ips = optional(list(string))<br/>  }))</pre> | `{}` | no |
| <a name="input_gateway"></a> [gateway](#input\_gateway) | The gateway configuration for the network | <pre>object({<br/>    serial          = string<br/>    address         = optional(string, "")<br/>    latitude        = optional(number, 0)<br/>    longitude       = optional(number, 0)<br/>    move_map_marker = optional(bool, false)<br/>    name            = optional(string, "")<br/>    notes           = optional(string, "")<br/>    tags            = optional(list(string), ["managed_by_tofu"])<br/>  })</pre> | <pre>{<br/>  "address": "",<br/>  "latitude": 0,<br/>  "longitude": 0,<br/>  "move_map_marker": false,<br/>  "name": "",<br/>  "notes": "",<br/>  "serial": "",<br/>  "tags": [<br/>    "managed_by_tofu"<br/>  ]<br/>}</pre> | no |
| <a name="input_network_description"></a> [network\_description](#input\_network\_description) | The description of the network to create | `string` | `""` | no |
| <a name="input_network_name"></a> [network\_name](#input\_network\_name) | The name of the network to create | `string` | `"City_ST"` | no |
| <a name="input_network_tags"></a> [network\_tags](#input\_network\_tags) | The tags of the network to create | `list(string)` | <pre>[<br/>  "managed_by_tofu"<br/>]</pre> | no |
| <a name="input_organization_id"></a> [organization\_id](#input\_organization\_id) | The ID of the organization to create the network in | `string` | n/a | yes |
| <a name="input_product_types"></a> [product\_types](#input\_product\_types) | The product types of the network to create | `list(string)` | <pre>[<br/>  "appliance",<br/>  "switch",<br/>  "wireless"<br/>]</pre> | no |
| <a name="input_security_intrusion"></a> [security\_intrusion](#input\_security\_intrusion) | Appliance intrusion detection/prevention; null leaves it unmanaged | <pre>object({<br/>    mode                             = string<br/>    ids_rulesets                     = optional(string)<br/>    protected_networks_use_default   = optional(bool)<br/>    protected_networks_included_cidr = optional(list(string))<br/>    protected_networks_excluded_cidr = optional(list(string))<br/>  })</pre> | `null` | no |
| <a name="input_security_malware"></a> [security\_malware](#input\_security\_malware) | Appliance AMP malware protection; null leaves it unmanaged | <pre>object({<br/>    mode = string<br/>    allowed_urls = optional(list(object({<br/>      url     = string<br/>      comment = optional(string)<br/>    })), [])<br/>    allowed_files = optional(list(object({<br/>      sha256  = string<br/>      comment = optional(string)<br/>    })), [])<br/>  })</pre> | `null` | no |
| <a name="input_single_lan"></a> [single\_lan](#input\_single\_lan) | Single-LAN addressing when vlans\_enabled = false (the provider does not manage single-LAN DHCP); null leaves it unmanaged | <pre>object({<br/>    subnet                 = string<br/>    appliance_ip           = string<br/>    mandatory_dhcp_enabled = optional(bool, false)<br/>  })</pre> | `null` | no |
| <a name="input_site_to_site_vpn"></a> [site\_to\_site\_vpn](#input\_site\_to\_site\_vpn) | Auto VPN mode (hub, spoke, none), hubs and advertised subnets; null leaves it unmanaged | <pre>object({<br/>    mode = string<br/>    hubs = optional(list(object({<br/>      hub_id            = string<br/>      use_default_route = optional(bool, false)<br/>    })), [])<br/>    subnets = optional(list(object({<br/>      local_subnet = string<br/>      use_vpn      = optional(bool, true)<br/>    })), [])<br/>    subnet_nat_is_allowed = optional(bool, false)<br/>    nat_traversal_mode    = optional(string, "automatic")<br/>  })</pre> | `null` | no |
| <a name="input_ssids"></a> [ssids](#input\_ssids) | Wireless SSIDs keyed by slot number (0-14). Pre-shared keys are never managed: the module<br/>doesn't send psk, so the dashboard keeps whatever key is set there. Mode-specific fields are<br/>only sent where the API applies them (bridge: LAN isolation, VLAN tagging; NAT: adult content<br/>filtering, DNS rewrite; splash pages: walled garden; non-open auth: 802.11r/w). | <pre>map(object({<br/>    name                          = string<br/>    enabled                       = optional(bool, true)<br/>    auth_mode                     = optional(string, "psk")<br/>    encryption_mode               = optional(string)<br/>    wpa_encryption_mode           = optional(string)<br/>    ip_assignment_mode            = optional(string, "NAT mode")<br/>    splash_page                   = optional(string, "None")<br/>    visible                       = optional(bool, true)<br/>    available_on_all_aps          = optional(bool, true)<br/>    band_selection                = optional(string, "Dual band operation")<br/>    min_bitrate                   = optional(number, 1)<br/>    lan_isolation_enabled         = optional(bool, false) # bridge mode only<br/>    mandatory_dhcp_enabled        = optional(bool, false)<br/>    use_vlan_tagging              = optional(bool, false) # bridge mode only<br/>    default_vlan_id               = optional(number)<br/>    per_client_bandwidth_limit_up = optional(number, 0)<br/>    per_client_bandwidth_limit_dn = optional(number, 0)<br/>    per_ssid_bandwidth_limit_up   = optional(number, 0)<br/>    per_ssid_bandwidth_limit_dn   = optional(number, 0)<br/>    dot11r_enabled                = optional(bool, false)<br/>    dot11r_adaptive               = optional(bool, false)<br/>    dot11w_enabled                = optional(bool, false)<br/>    dot11w_required               = optional(bool, false)<br/>    speed_burst_enabled           = optional(bool, false)<br/>    availability_tags             = optional(list(string), [])<br/>    # NAT-mode only:<br/>    adult_content_filtering_enabled = optional(bool, false)<br/>    dns_rewrite_enabled             = optional(bool, false)<br/>    dns_rewrite_nameservers         = optional(list(string), [])<br/>    # Splash pages only:<br/>    walled_garden_enabled = optional(bool, false)<br/>  }))</pre> | `{}` | no |
| <a name="input_switch_ports"></a> [switch\_ports](#input\_switch\_ports) | Switch port configuration keyed by a var.switches key; each entry is a group of ports sharing<br/>settings. List every port of a switch: a port dropped from a managed switch is reset to defaults. | <pre>map(list(object({<br/>    ports              = string # "1-11,13,15-52"<br/>    name               = optional(string)<br/>    enabled            = optional(bool, true)<br/>    type               = optional(string, "trunk")<br/>    vlan               = optional(number, 1)<br/>    voice_vlan         = optional(number)<br/>    allowed_vlans      = optional(string, "all")<br/>    poe_enabled        = optional(bool, false)<br/>    isolation_enabled  = optional(bool, false)<br/>    rstp_enabled       = optional(bool, true)<br/>    stp_guard          = optional(string, "disabled")<br/>    link_negotiation   = optional(string, "Auto negotiate")<br/>    access_policy_type = optional(string, "Open")<br/>    udld               = optional(string, "Alert only")<br/>    tags               = optional(list(string), [])<br/>  })))</pre> | `{}` | no |
| <a name="input_switch_settings"></a> [switch\_settings](#input\_switch\_settings) | Network-wide switch settings: general settings, STP (one bridge-priority entry per standalone<br/>switch and per stack, all at stp\_priority), MTU, DHCP server policy and ACL rules (excluding the<br/>implicit default rule). null leaves them unmanaged. | <pre>object({<br/>    vlan                              = optional(number, 1)<br/>    use_combined_power                = optional(bool, false)<br/>    uplink_client_sampling_enabled    = optional(bool, false)<br/>    mac_blocklist_enabled             = optional(bool, false)<br/>    uplink_selection_failback_enabled = optional(bool, false)<br/>    uplink_selection_candidates       = optional(string, "all")<br/>    rstp_enabled                      = optional(bool, true)<br/>    stp_priority                      = optional(number, 32768)<br/>    default_mtu_size                  = optional(number, 9578)<br/>    dhcp_default_policy               = optional(string, "allow")<br/>    dhcp_allowed_servers              = optional(list(string), [])<br/>    dhcp_blocked_servers              = optional(list(string), [])<br/>    dhcp_alerts_email_enabled         = optional(bool, false)<br/>    dhcp_arp_inspection_enabled       = optional(bool, false)<br/>    acl_rules = optional(list(object({<br/>      policy     = string<br/>      comment    = optional(string)<br/>      ip_version = optional(string, "any")<br/>      protocol   = optional(string, "any")<br/>      src_cidr   = optional(string, "any")<br/>      src_port   = optional(string, "any")<br/>      dst_cidr   = optional(string, "any")<br/>      dst_port   = optional(string, "any")<br/>      vlan       = optional(string, "any")<br/>    })), [])<br/>  })</pre> | `null` | no |
| <a name="input_switch_stacks"></a> [switch\_stacks](#input\_switch\_stacks) | n/a | <pre>map(object({<br/>    switch_keys = list(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_switches"></a> [switches](#input\_switches) | Switches keyed by device name | <pre>map(object({<br/>    serial          = string<br/>    address         = optional(string, "")<br/>    latitude        = optional(number, 0)<br/>    longitude       = optional(number, 0)<br/>    move_map_marker = optional(bool, false)<br/>    notes           = optional(string, "")<br/>    tags            = optional(list(string), ["managed_by_tofu"])<br/>  }))</pre> | `{}` | no |
| <a name="input_syslog_servers"></a> [syslog\_servers](#input\_syslog\_servers) | n/a | <pre>map(object({<br/>    host     = string<br/>    port     = number<br/>    protocol = optional(string, "UDP")<br/>    roles    = list(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_time_zone"></a> [time\_zone](#input\_time\_zone) | The time zone of the network to create | `string` | `"America/New_York"` | no |
| <a name="input_traffic_analysis_mode"></a> [traffic\_analysis\_mode](#input\_traffic\_analysis\_mode) | Traffic analysis mode (disabled, basic, detailed); null leaves it unmanaged | `string` | `null` | no |
| <a name="input_traffic_shaping"></a> [traffic\_shaping](#input\_traffic\_shaping) | MX traffic shaping: global per-client limits and shaping rules (in order). null leaves them unmanaged. | <pre>object({<br/>    global_bandwidth_limit_up   = optional(number, 0) # kbps per client, 0 = unlimited<br/>    global_bandwidth_limit_down = optional(number, 0)<br/>    default_rules_enabled       = optional(bool, true)<br/>    rules = optional(list(object({<br/>      definitions = list(object({<br/>        type  = string<br/>        value = string<br/>      }))<br/>      priority                            = optional(string)<br/>      dscp_tag_value                      = optional(number)<br/>      per_client_bandwidth_limit_settings = optional(string)<br/>      per_client_bandwidth_limit_up       = optional(number)<br/>      per_client_bandwidth_limit_down     = optional(number)<br/>    })), [])<br/>  })</pre> | `null` | no |
| <a name="input_uplink_bandwidth"></a> [uplink\_bandwidth](#input\_uplink\_bandwidth) | Appliance uplink bandwidth limits in kbps; null leaves them unmanaged | <pre>object({<br/>    wan1_limit_up       = optional(number)<br/>    wan1_limit_down     = optional(number)<br/>    wan2_limit_up       = optional(number)<br/>    wan2_limit_down     = optional(number)<br/>    cellular_limit_up   = optional(number)<br/>    cellular_limit_down = optional(number)<br/>  })</pre> | `null` | no |
| <a name="input_uplink_selection"></a> [uplink\_selection](#input\_uplink\_selection) | MX uplink selection: default uplink, load balancing, failover and uplink preferences. null leaves it unmanaged. | <pre>object({<br/>    active_active_auto_vpn_enabled          = optional(bool, true)<br/>    default_uplink                          = optional(string, "wan1")<br/>    load_balancing_enabled                  = optional(bool, false)<br/>    failover_and_failback_immediate_enabled = optional(bool, false)<br/>    wan_traffic_uplink_preferences = optional(list(object({<br/>      preferred_uplink = string<br/>      vrf_id           = optional(string)<br/>      traffic_filters = list(object({<br/>        type             = string<br/>        protocol         = optional(string)<br/>        source_cidr      = optional(string)<br/>        source_host      = optional(number)<br/>        source_port      = optional(string)<br/>        source_vlan      = optional(number)<br/>        destination_cidr = optional(string)<br/>        destination_port = optional(string)<br/>      }))<br/>    })), [])<br/>    vpn_traffic_uplink_preferences = optional(list(object({<br/>      preferred_uplink               = string<br/>      vrf_id                         = optional(string)<br/>      fail_over_criterion            = optional(string)<br/>      performance_class_type         = optional(string)<br/>      builtin_performance_class_name = optional(string)<br/>      custom_performance_class_id    = optional(string)<br/>      traffic_filters = list(object({<br/>        type                = string<br/>        id                  = optional(string)<br/>        protocol            = optional(string)<br/>        source_cidr         = optional(string)<br/>        source_host         = optional(number)<br/>        source_port         = optional(string)<br/>        source_vlan         = optional(number)<br/>        source_network      = optional(string)<br/>        destination_cidr    = optional(string)<br/>        destination_fqdn    = optional(string)<br/>        destination_host    = optional(number)<br/>        destination_port    = optional(string)<br/>        destination_vlan    = optional(number)<br/>        destination_network = optional(string)<br/>      }))<br/>    })), [])<br/>  })</pre> | `null` | no |
| <a name="input_vlans"></a> [vlans](#input\_vlans) | Appliance VLANs keyed by VLAN ID (requires vlans\_enabled = true). dns\_nameservers is a list<br/>of IPs, or a single keyword (upstream\_dns, google\_dns, opendns); fixed\_ip\_assignments is keyed by MAC. | <pre>map(object({<br/>    name                   = string<br/>    subnet                 = string<br/>    appliance_ip           = string<br/>    dhcp_handling          = optional(string, "Run a DHCP server")<br/>    dhcp_lease_time        = optional(string, "1 day")<br/>    dns_nameservers        = optional(list(string), [])<br/>    dhcp_boot_options      = optional(bool, false)<br/>    mandatory_dhcp_enabled = optional(bool, false)<br/>    reserved_ip_ranges = optional(list(object({<br/>      start   = string<br/>      end     = string<br/>      comment = optional(string, "")<br/>    })), [])<br/>    fixed_ip_assignments = optional(map(object({<br/>      ip   = string<br/>      name = string<br/>    })), {})<br/>    uplinks = optional(list(object({<br/>      interface   = string<br/>      nat_enabled = optional(bool, true)<br/>    })), [{ interface = "wan1" }, { interface = "wan2" }])<br/>  }))</pre> | `{}` | no |
| <a name="input_vlans_enabled"></a> [vlans\_enabled](#input\_vlans\_enabled) | Whether to enable VLANs for the network | `bool` | `false` | no |
| <a name="input_webhooks"></a> [webhooks](#input\_webhooks) | Webhook HTTP servers keyed by name. Alert settings refer to them by that name. | <pre>map(object({<br/>    name                                 = optional(string) # deprecated: the map key is the server name<br/>    url                                  = string<br/>    payload_template_name                = optional(string)<br/>    payload_template_payload_template_id = optional(string)<br/>    shared_secret                        = optional(string)<br/>  }))</pre> | `{}` | no |
| <a name="input_wireless_settings"></a> [wireless\_settings](#input\_wireless\_settings) | Network-wide wireless settings; null leaves them unmanaged | <pre>object({<br/>    meshing_enabled                           = optional(bool, true)<br/>    ipv6_bridge_enabled                       = optional(bool, false)<br/>    location_analytics_enabled                = optional(bool, false)<br/>    led_lights_on                             = optional(bool, true)<br/>    multicast_to_unicast_conversion_enabled   = optional(bool, false)<br/>    upgrade_strategy                          = optional(string, "minimizeUpgradeTime")<br/>    named_vlans_pool_dhcp_monitoring_enabled  = optional(bool, false)<br/>    named_vlans_pool_dhcp_monitoring_duration = optional(number, 5)<br/>  })</pre> | `null` | no |

## Outputs

No outputs.
<!-- END_TF_DOCS -->

## 🤝 Contributing

See [CONTRIBUTING.md](CONTRIBUTING.md). This project is licensed under the [MIT License](LICENSE).

## 🧩 Template repository

If you created this repository from a template, see [TEMPLATE.md](TEMPLATE.md) for setup steps.
