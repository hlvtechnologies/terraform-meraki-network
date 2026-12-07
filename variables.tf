variable "organization_id" {
  type        = string
  description = "The ID of the organization to create the network in"
  validation {
    condition     = length(var.organization_id) > 0
    error_message = "Organization ID must be provided"
  }
}

variable "network_name" {
  type        = string
  description = "The name of the network to create"
  default     = "City_ST"
}

variable "network_description" {
  type        = string
  description = "The description of the network to create"
  default     = ""
}

variable "emm_network" {
  type        = bool
  description = "Whether the network is an EMM network"
  default     = false

  validation {
    condition     = var.emm_network == true ? var.vlans_enabled == false : true
    error_message = "VLANs must be disabled for EMM networks"
  }
}

variable "time_zone" {
  type        = string
  description = "The time zone of the network to create"
  default     = "America/New_York"
}

variable "product_types" {
  type        = list(string)
  description = "The product types of the network to create"
  default     = ["appliance", "switch", "wireless"]
  validation {
    condition     = length(var.product_types) > 0
    error_message = "At least one product type must be provided"
  }
}

variable "network_tags" {
  type        = list(string)
  description = "The tags of the network to create"
  default     = ["managed_by_tofu"]
}

variable "vlans_enabled" {
  type        = bool
  description = "Whether to enable VLANs for the network"
  default     = false
}

variable "webhooks" {
  type = map(object({
    name                                 = optional(string) # deprecated: the map key is the server name
    url                                  = string
    payload_template_name                = optional(string)
    payload_template_payload_template_id = optional(string)
    shared_secret                        = optional(string)
  }))
  description = "Webhook HTTP servers keyed by name. Alert settings refer to them by that name."
  default     = {}
}

variable "syslog_servers" {
  type = map(object({
    host     = string
    port     = number
    protocol = optional(string, "UDP")
    roles    = list(string)
  }))
  default = {}
}

variable "gateway" {
  type = object({
    serial          = string
    address         = optional(string, "")
    latitude        = optional(number, 0)
    longitude       = optional(number, 0)
    move_map_marker = optional(bool, false)
    name            = optional(string, "")
    notes           = optional(string, "")
    tags            = optional(list(string), ["managed_by_tofu"])
  })
  description = "The gateway configuration for the network"
  default = {
    serial          = ""
    address         = ""
    latitude        = 0
    longitude       = 0
    move_map_marker = false
    name            = ""
    notes           = ""
    tags            = ["managed_by_tofu"]
  }
}

variable "switches" {
  type = map(object({
    serial          = string
    address         = optional(string, "")
    latitude        = optional(number, 0)
    longitude       = optional(number, 0)
    move_map_marker = optional(bool, false)
    notes           = optional(string, "")
    tags            = optional(list(string), ["managed_by_tofu"])
  }))
  description = "Switches keyed by device name"
  default     = {}
}

variable "access_points" {
  type = map(object({
    serial          = string
    address         = optional(string, "")
    latitude        = optional(number, 0)
    longitude       = optional(number, 0)
    move_map_marker = optional(bool, false)
    notes           = optional(string, "")
    tags            = optional(list(string), ["managed_by_tofu"])
  }))
  description = "Access points keyed by device name"
  default     = {}
}

variable "switch_stacks" {
  type = map(object({
    switch_keys = list(string)
  }))
  default = {}
}

variable "firewalled_services" {
  type = map(object({
    access      = string
    allowed_ips = optional(list(string))
  }))
  description = "Appliance services (ICMP, web, SNMP) reachable on the WAN, keyed by service"
  default     = {}
}

variable "content_filtering" {
  type = object({
    blocked_url_categories = optional(list(string), [])
    allowed_url_patterns   = optional(list(string), [])
    blocked_url_patterns   = optional(list(string), [])
    url_category_list_size = optional(string)
  })
  description = "Appliance content filtering; null leaves it unmanaged"
  default     = null
}

variable "security_malware" {
  type = object({
    mode = string
    allowed_urls = optional(list(object({
      url     = string
      comment = optional(string)
    })), [])
    allowed_files = optional(list(object({
      sha256  = string
      comment = optional(string)
    })), [])
  })
  description = "Appliance AMP malware protection; null leaves it unmanaged"
  default     = null
}

variable "security_intrusion" {
  type = object({
    mode                             = string
    ids_rulesets                     = optional(string)
    protected_networks_use_default   = optional(bool)
    protected_networks_included_cidr = optional(list(string))
    protected_networks_excluded_cidr = optional(list(string))
  })
  description = "Appliance intrusion detection/prevention; null leaves it unmanaged"
  default     = null
}

variable "appliance_settings" {
  type = object({
    client_tracking_method = optional(string, "MAC address")
    deployment_mode        = optional(string, "routed")
    dynamic_dns_enabled    = optional(bool, true)
    dynamic_dns_prefix     = optional(string)
  })
  description = "Appliance settings (client tracking, deployment mode, dynamic DNS); null leaves them unmanaged"
  default     = null
}

variable "uplink_bandwidth" {
  type = object({
    wan1_limit_up       = optional(number)
    wan1_limit_down     = optional(number)
    wan2_limit_up       = optional(number)
    wan2_limit_down     = optional(number)
    cellular_limit_up   = optional(number)
    cellular_limit_down = optional(number)
  })
  description = "Appliance uplink bandwidth limits in kbps; null leaves them unmanaged"
  default     = null
}

variable "site_to_site_vpn" {
  type = object({
    mode = string
    hubs = optional(list(object({
      hub_id            = string
      use_default_route = optional(bool, false)
    })), [])
    subnets = optional(list(object({
      local_subnet = string
      use_vpn      = optional(bool, true)
    })), [])
    subnet_nat_is_allowed = optional(bool, false)
    nat_traversal_mode    = optional(string, "automatic")
  })
  description = "Auto VPN mode (hub, spoke, none), hubs and advertised subnets; null leaves it unmanaged"
  default     = null
}


variable "traffic_analysis_mode" {
  type        = string
  description = "Traffic analysis mode (disabled, basic, detailed); null leaves it unmanaged"
  default     = null
}

variable "network_settings" {
  type = object({
    local_status_page_enabled  = optional(bool, true)
    remote_status_page_enabled = optional(bool, true)
    secure_port_enabled        = optional(bool, false)
    named_vlans_enabled        = optional(bool) # null leaves it unmanaged (only some networks support it)
    local_status_page_authentication = optional(object({
      enabled  = optional(bool, true)
      username = optional(string, "admin")
      # Set to manage the password from local_status_page_password; change it to push a new one:
      password_version = optional(number)
    }), {})
  })
  description = "Network settings (local/remote status page, secure port, named VLANs); null leaves them unmanaged"
  default     = null
}

variable "local_status_page_password" {
  type        = string
  description = "Local status page password, sent when network_settings sets a password_version. Ephemeral: never stored in state or plans."
  default     = null
  sensitive   = true
  ephemeral   = true
}

variable "vlans" {
  type = map(object({
    name                   = string
    subnet                 = string
    appliance_ip           = string
    dhcp_handling          = optional(string, "Run a DHCP server")
    dhcp_lease_time        = optional(string, "1 day")
    dns_nameservers        = optional(list(string), [])
    dhcp_boot_options      = optional(bool, false)
    mandatory_dhcp_enabled = optional(bool, false)
    reserved_ip_ranges = optional(list(object({
      start   = string
      end     = string
      comment = optional(string, "")
    })), [])
    fixed_ip_assignments = optional(map(object({
      ip   = string
      name = string
    })), {})
    uplinks = optional(list(object({
      interface   = string
      nat_enabled = optional(bool, true)
    })), [{ interface = "wan1" }, { interface = "wan2" }])
  }))
  description = <<-EOT
    Appliance VLANs keyed by VLAN ID (requires vlans_enabled = true). dns_nameservers is a list
    of IPs, or a single keyword (upstream_dns, google_dns, opendns); fixed_ip_assignments is keyed by MAC.
  EOT
  default     = {}
}

variable "single_lan" {
  type = object({
    subnet                 = string
    appliance_ip           = string
    mandatory_dhcp_enabled = optional(bool, false)
  })
  description = "Single-LAN addressing when vlans_enabled = false (the provider does not manage single-LAN DHCP); null leaves it unmanaged"
  default     = null
}

variable "appliance_ports" {
  type = map(object({
    enabled               = optional(bool, true)
    type                  = optional(string, "trunk")
    vlan                  = optional(number, 1)
    allowed_vlans         = optional(string, "all")
    drop_untagged_traffic = optional(bool, false)
    access_policy         = optional(string)
  }))
  description = "Appliance LAN ports keyed by port number"
  default     = {}
}

variable "ssids" {
  type = map(object({
    name                          = string
    enabled                       = optional(bool, true)
    auth_mode                     = optional(string, "psk")
    encryption_mode               = optional(string)
    wpa_encryption_mode           = optional(string)
    ip_assignment_mode            = optional(string, "NAT mode")
    splash_page                   = optional(string, "None")
    visible                       = optional(bool, true)
    available_on_all_aps          = optional(bool, true)
    band_selection                = optional(string, "Dual band operation")
    min_bitrate                   = optional(number, 1)
    lan_isolation_enabled         = optional(bool, false) # bridge mode only
    mandatory_dhcp_enabled        = optional(bool, false)
    use_vlan_tagging              = optional(bool, false) # bridge mode only
    default_vlan_id               = optional(number)
    per_client_bandwidth_limit_up = optional(number, 0)
    per_client_bandwidth_limit_dn = optional(number, 0)
    per_ssid_bandwidth_limit_up   = optional(number, 0)
    per_ssid_bandwidth_limit_dn   = optional(number, 0)
    dot11r_enabled                = optional(bool, false)
    dot11r_adaptive               = optional(bool, false)
    dot11w_enabled                = optional(bool, false)
    dot11w_required               = optional(bool, false)
    speed_burst_enabled           = optional(bool, false)
    availability_tags             = optional(list(string), [])
    # NAT-mode only:
    adult_content_filtering_enabled = optional(bool, false)
    dns_rewrite_enabled             = optional(bool, false)
    dns_rewrite_nameservers         = optional(list(string), [])
    # Splash pages only:
    walled_garden_enabled = optional(bool, false)
    # Set to manage the pre-shared key from ssid_psks; change it to push a rotated key:
    psk_version = optional(number)
  }))
  description = <<-EOT
    Wireless SSIDs keyed by slot number (0-14). Pre-shared keys are only managed for SSIDs with a
    psk_version: the key comes from the ephemeral ssid_psks input, so it never lands in state or
    plans. Without one, the dashboard keeps whatever key is set there. Mode-specific fields are
    only sent where the API applies them (bridge: LAN isolation, VLAN tagging; NAT: adult content
    filtering, DNS rewrite; splash pages: walled garden; non-open auth: 802.11r/w).
  EOT
  default     = {}
}

variable "ssid_psks" {
  type        = map(string)
  description = "Pre-shared keys keyed by SSID slot number, for SSIDs with a psk_version. Ephemeral: never stored in state or plans."
  default     = {}
  sensitive   = true
  ephemeral   = true
}

variable "wireless_settings" {
  type = object({
    meshing_enabled                           = optional(bool, true)
    ipv6_bridge_enabled                       = optional(bool, false)
    location_analytics_enabled                = optional(bool, false)
    led_lights_on                             = optional(bool, true)
    multicast_to_unicast_conversion_enabled   = optional(bool, false)
    upgrade_strategy                          = optional(string, "minimizeUpgradeTime")
    named_vlans_pool_dhcp_monitoring_enabled  = optional(bool, false)
    named_vlans_pool_dhcp_monitoring_duration = optional(number, 5)
  })
  description = "Network-wide wireless settings; null leaves them unmanaged"
  default     = null
}

variable "switch_settings" {
  type = object({
    vlan                              = optional(number, 1)
    use_combined_power                = optional(bool, false)
    uplink_client_sampling_enabled    = optional(bool, false)
    mac_blocklist_enabled             = optional(bool, false)
    uplink_selection_failback_enabled = optional(bool, false)
    uplink_selection_candidates       = optional(string, "all")
    rstp_enabled                      = optional(bool, true)
    stp_priority                      = optional(number, 32768)
    default_mtu_size                  = optional(number, 9578)
    dhcp_default_policy               = optional(string, "allow")
    dhcp_allowed_servers              = optional(list(string), [])
    dhcp_blocked_servers              = optional(list(string), [])
    dhcp_alerts_email_enabled         = optional(bool, false)
    dhcp_arp_inspection_enabled       = optional(bool, false)
    acl_rules = optional(list(object({
      policy     = string
      comment    = optional(string)
      ip_version = optional(string, "any")
      protocol   = optional(string, "any")
      src_cidr   = optional(string, "any")
      src_port   = optional(string, "any")
      dst_cidr   = optional(string, "any")
      dst_port   = optional(string, "any")
      vlan       = optional(string, "any")
    })), [])
  })
  description = <<-EOT
    Network-wide switch settings: general settings, STP (one bridge-priority entry per standalone
    switch and per stack, all at stp_priority), MTU, DHCP server policy and ACL rules (excluding the
    implicit default rule). null leaves them unmanaged.
  EOT
  default     = null
}

variable "switch_ports" {
  type = map(list(object({
    ports              = string # "1-11,13,15-52"
    name               = optional(string)
    enabled            = optional(bool, true)
    type               = optional(string, "trunk")
    vlan               = optional(number, 1)
    voice_vlan         = optional(number)
    allowed_vlans      = optional(string, "all")
    poe_enabled        = optional(bool, false)
    isolation_enabled  = optional(bool, false)
    rstp_enabled       = optional(bool, true)
    stp_guard          = optional(string, "disabled")
    link_negotiation   = optional(string, "Auto negotiate")
    access_policy_type = optional(string, "Open")
    udld               = optional(string, "Alert only")
    tags               = optional(list(string), [])
  })))
  description = <<-EOT
    Switch port configuration keyed by a var.switches key; each entry is a group of ports sharing
    settings. List every port of a switch: a port dropped from a managed switch is reset to defaults.
  EOT
  default     = {}
}

variable "alert_settings" {
  type = object({
    default_destinations = optional(object({
      emails     = optional(list(string), [])
      all_admins = optional(bool, false)
      snmp       = optional(bool, false)
      webhooks   = optional(list(string), []) # names from var.webhooks
    }), {})
    muting_by_port_schedules_enabled = optional(bool)
    alerts = optional(list(object({
      type    = string
      enabled = optional(bool, true)
      destinations = optional(object({
        emails      = optional(list(string), [])
        all_admins  = optional(bool, false)
        snmp        = optional(bool, false)
        webhooks    = optional(list(string), []) # names from var.webhooks
        sms_numbers = optional(list(string))
      }), {})
      filters = optional(object({
        timeout         = optional(number)
        threshold       = optional(number)
        period          = optional(number)
        selector        = optional(string)
        min_duration    = optional(number)
        lookback_window = optional(number)
        failure_type    = optional(string)
        priority        = optional(string)
        regex           = optional(string)
        name            = optional(string)
        tag             = optional(string)
        ssid_num        = optional(number)
        serials         = optional(set(string))
      }), {})
    })), [])
  })
  description = "Network alert settings; alerts lists the alert types to manage (others are left as-is by the API). null leaves alert settings unmanaged."
  default     = null
}

variable "traffic_shaping" {
  type = object({
    global_bandwidth_limit_up   = optional(number, 0) # kbps per client, 0 = unlimited
    global_bandwidth_limit_down = optional(number, 0)
    default_rules_enabled       = optional(bool, true)
    rules = optional(list(object({
      definitions = list(object({
        type  = string
        value = string
      }))
      priority                            = optional(string)
      dscp_tag_value                      = optional(number)
      per_client_bandwidth_limit_settings = optional(string)
      per_client_bandwidth_limit_up       = optional(number)
      per_client_bandwidth_limit_down     = optional(number)
    })), [])
  })
  description = "MX traffic shaping: global per-client limits and shaping rules (in order). null leaves them unmanaged."
  default     = null
}

variable "uplink_selection" {
  type = object({
    active_active_auto_vpn_enabled          = optional(bool, true)
    default_uplink                          = optional(string, "wan1")
    load_balancing_enabled                  = optional(bool, false)
    failover_and_failback_immediate_enabled = optional(bool, false)
    wan_traffic_uplink_preferences = optional(list(object({
      preferred_uplink = string
      vrf_id           = optional(string)
      traffic_filters = list(object({
        type             = string
        protocol         = optional(string)
        source_cidr      = optional(string)
        source_host      = optional(number)
        source_port      = optional(string)
        source_vlan      = optional(number)
        destination_cidr = optional(string)
        destination_port = optional(string)
      }))
    })), [])
    vpn_traffic_uplink_preferences = optional(list(object({
      preferred_uplink               = string
      vrf_id                         = optional(string)
      fail_over_criterion            = optional(string)
      performance_class_type         = optional(string)
      builtin_performance_class_name = optional(string)
      custom_performance_class_id    = optional(string)
      traffic_filters = list(object({
        type                = string
        id                  = optional(string)
        protocol            = optional(string)
        source_cidr         = optional(string)
        source_host         = optional(number)
        source_port         = optional(string)
        source_vlan         = optional(number)
        source_network      = optional(string)
        destination_cidr    = optional(string)
        destination_fqdn    = optional(string)
        destination_host    = optional(number)
        destination_port    = optional(string)
        destination_vlan    = optional(number)
        destination_network = optional(string)
      }))
    })), [])
  })
  description = "MX uplink selection: default uplink, load balancing, failover and uplink preferences. null leaves it unmanaged."
  default     = null
}
