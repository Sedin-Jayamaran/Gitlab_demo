provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "../../../modules/vpc"

  # VPC configuration
  vpc_cidr                  = "10.0.0.0/16"
  status_enable_dns_support = true
  enable_dns_hostnames      = true

  # VPC tags
  tags = {}

  ############################################
  # PUBLIC SUBNET
  ############################################
  public_subnets = {
    public1 = {
      cidr                    = "10.0.0.0/24"
      az                      = "us-east-1d"
      map_public_ip_on_launch = false
      tags                    = {}
    }
  }

  ############################################
  # NO PRIVATE SUBNETS
  ############################################
  private_subnets = {}

  ############################################
  # IGW TAGS
  ############################################
  igw_tags = {}

  ############################################
  # NAT DISABLED
  ############################################
  nat_enabled   = false
  nat_subnet_id = null

  ############################################
  # ROUTE TABLE SETTINGS
  ############################################
  create_public_route_table      = true
  existing_public_route_table_id = "rtb-22521249"

  public_rt_tags  = {}
  private_rt_tags = {}

  create_private_route_table      = false
  existing_private_route_table_id = null

  ############################################
  # ASSOCIATION SETTINGS
  ############################################
  manage_public_assoc  = true
  manage_private_assoc = false
}
