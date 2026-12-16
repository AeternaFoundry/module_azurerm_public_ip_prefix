variable "public_ip_prefixes" {
  description = <<EOT
Map of public_ip_prefixes, attributes below
Required:
    - location
    - name
    - resource_group_name
Optional:
    - custom_ip_prefix_id
    - ip_version
    - prefix_length
    - sku
    - sku_tier
    - tags
    - zones
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    location            = string
    name                = string
    resource_group_name = string
    custom_ip_prefix_id = optional(string)
    ip_version          = optional(string)
    prefix_length       = optional(number)
    sku                 = optional(string)
    sku_tier            = optional(string)
    tags                = optional(map(string))
    zones               = optional(set(string))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        length(trimspace(v.location)) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        length(v.resource_group_name) <= 90
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) > 90]"
  }
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        !endswith(v.resource_group_name, ".")
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must not end with \".\"]"
  }
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        length(v.resource_group_name) != 0
      )
    ])
    error_message = "[from resourcegroups.ValidateName: invalid when len(value) == 0]"
  }
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        can(regex("^[-\\w._()]+$", v.resource_group_name))
      )
    ])
    error_message = "[from resourcegroups.ValidateName: must match ^[-\\w._()]+$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        v.custom_ip_prefix_id == null || (can(regex("^(/[^/]+/[^/]+)+$", v.custom_ip_prefix_id)))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        v.sku == null || (contains(["Standard", "StandardV2"], v.sku))
      )
    ])
    error_message = "must be one of: \"Standard\", \"StandardV2\""
  }
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        v.sku_tier == null || (contains(["Global", "Regional"], v.sku_tier))
      )
    ])
    error_message = "must be one of: \"Global\", \"Regional\""
  }
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        v.prefix_length == null || (v.prefix_length >= 0 && v.prefix_length <= 127)
      )
    ])
    error_message = "must be between 0 and 127"
  }
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        v.ip_version == null || (contains(["IPv4", "IPv6"], v.ip_version))
      )
    ])
    error_message = "must be one of: \"IPv4\", \"IPv6\""
  }
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        v.zones == null || (alltrue([for x in v.zones : length(x) > 0]))
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.public_ip_prefixes : (
        v.tags == null || (length(v.tags) <= 50)
      )
    ])
    error_message = "[from tags.Validate: invalid when len(value) > 50]"
  }
  # Note: 3 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

