locals {
  common_tags = {
    Environment   = var.environment
    Project-Name  = "ScroogeBank"
    Project-Group = var.base_tag
  }
}