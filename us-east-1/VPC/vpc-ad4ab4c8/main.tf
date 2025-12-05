provider "aws" {
  region = "us-east-1"
}

module "vpc" {
  source = "../../../modules/vpc"
  
  # VPC Configuration
  vpc_cidr                  = "172.16.0.0/16"
  status_enable_dns_support = true
  enable_dns_hostnames      = false
  
  # VPC Tags
  tags = {
    AWSServiceAccount = "697148468905"
  }
  
  # Public Subnets Configuration
  public_subnets = {
    public1 = {
      cidr                    = "172.16.1.0/24"
      az                      = "us-east-1d"
      map_public_ip_on_launch = false
      tags = {
        AWSServiceAccount = "697148468905"
      }
    }

    public2 = {
      cidr                    = "172.16.0.0/24"
      az                      = "us-east-1e"
      map_public_ip_on_launch = false
      tags = {
        AWSServiceAccount = "697148468905"
      }
    }
  }
  
  # Private Subnets - Empty (No private subnets)
  private_subnets = {}
  
  # Internet Gateway Tags
  igw_tags = {
    AWSServiceAccount = "697148468905"
  }
  
  # Public Route Table Settings
  create_public_route_table      = true
  existing_public_route_table_id = "rtb-b237c5d7"
  
  public_rt_tags = {
    AWSServiceAccount = "697148468905"
  }
  
  # Private Route Table Settings
  create_private_route_table      = false
  existing_private_route_table_id = null
  
  private_rt_tags = {}
  
  # Main Route Table Tags
  main_rt_tags = {}
  
  # NAT Configuration - Disabled (No private subnets)
  nat_enabled   = false
  nat_subnet_id = null
  
  # Association Settings
  manage_public_assoc  = true   # Link public subnets to public RT
  manage_private_assoc = false  # No private subnets
}
