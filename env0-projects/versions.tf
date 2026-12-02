terraform {
  required_version = ">= 1.5.0"
  required_providers {
    env0 = {
      source  = "env0/env0"
      version = "~> 1.35"
    }
  }
}

provider "env0" {}
