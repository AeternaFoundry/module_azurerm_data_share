variable "data_shares" {
  description = <<EOT
Map of data_shares, attributes below
Required:
    - account_id
    - kind
    - name
Optional:
    - description
    - terms
    - snapshot_schedule (block):
        - name (required)
        - recurrence (required)
        - start_time (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    account_id  = string
    kind        = string
    name        = string
    description = optional(string)
    terms       = optional(string)
    snapshot_schedule = optional(object({
      name       = string
      recurrence = string
      start_time = string
    }))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.data_shares : (
        can(regex("^[\\w-]{2,90}$", v.name))
      )
    ])
    error_message = "DataShare name can only contain numbers, letters, - and _, and must be between 2 and 90 characters long."
  }
  validation {
    condition = alltrue([
      for k, v in var.data_shares : (
        can(regex("^(/[^/]+/[^/]+)+$", v.account_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_shares : (
        contains(["CopyBased", "InPlace"], v.kind)
      )
    ])
    error_message = "must be one of: \"CopyBased\", \"InPlace\""
  }
  validation {
    condition = alltrue([
      for k, v in var.data_shares : (
        v.snapshot_schedule == null || (can(regex("^[^&%#/]{1,90}$", v.snapshot_schedule.name)))
      )
    ])
    error_message = "Data share snapshot schedule name should have length of 1 - 90, and cannot contain &%#/"
  }
  validation {
    condition = alltrue([
      for k, v in var.data_shares : (
        v.snapshot_schedule == null || (contains(["Day", "Hour"], v.snapshot_schedule.recurrence))
      )
    ])
    error_message = "must be one of: \"Day\", \"Hour\""
  }
  # Note: 1 additional provider-side validator is enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

