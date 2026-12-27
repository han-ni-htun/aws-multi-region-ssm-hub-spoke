variable "region_name" {
  description = "Short name of the deployment region"
  type        = string
}

variable "vpc_cidrs" {
  description = "CIDR blocks for the hub and spoke VPCs"

  type = object({
    hub    = string
    spoke1 = string
    spoke2 = string
  })
}