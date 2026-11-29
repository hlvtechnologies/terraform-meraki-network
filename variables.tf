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
    name                                 = string
    url                                  = string
    payload_template_name                = string
    payload_template_payload_template_id = string
    shared_secret                        = string
  }))
  default = {}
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
