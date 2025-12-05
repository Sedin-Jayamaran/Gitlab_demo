# VPC Module Import Guide

A comprehensive guide to importing existing AWS VPC infrastructure using this Terraform module.

---

## Table of Contents

1. [Overview](#overview)
2. [Prerequisites](#prerequisites)
3. [Module Resources](#module-resources)
4. [Import Workflow](#import-workflow)
5. [Step-by-Step Import Commands](#step-by-step-import-commands)
6. [Configuration Examples](#configuration-examples)
7. [Troubleshooting](#troubleshooting)

---

## Overview

This Terraform module manages AWS VPC infrastructure including:
- VPC with DNS configuration
- Public and Private Subnets (optional)
- Internet Gateway
- NAT Gateway (optional)
- Route Tables (Main, Public, Private)
- Route Table Associations

This guide explains how to import **existing** AWS resources into Terraform state using this module.

---

## Prerequisites

Before you start, ensure you have:

✅ **AWS CLI** installed and configured  
✅ **Terraform** installed (v1.0+)  
✅ **Existing VPC and resources** in AWS  
✅ Resource IDs from AWS Console (VPC ID, Subnet IDs, Route Table IDs, etc.)  
✅ Module configured in your `main.tf`

---

## Module Resources

| Resource | Terraform Name | Import Required |
|----------|---|---|
| **VPC** | `aws_vpc.this` | ✅ Yes |
| **Public Subnets** | `aws_subnet.public` | ✅ Yes (per subnet) |
| **Private Subnets** | `aws_subnet.private` | ✅ Yes (per subnet) |
| **Internet Gateway** | `aws_internet_gateway.this` | ✅ Yes |
| **Main Route Table** | `aws_route_table.main` | ✅ Yes |
| **Main RT Association** | `aws_main_route_table_association.main` | ✅ Yes |
| **Public Route Table** | `aws_route_table.public` | ❌ No (if `create_public_route_table=false`) |
| **Private Route Table** | `aws_route_table.private` | ❌ No (if `create_private_route_table=false`) |
| **NAT Gateway** | `aws_nat_gateway.this` | ✅ Yes (if `nat_enabled=true`) |
| **NAT EIP** | `aws_eip.nat` | ✅ Yes (if `nat_enabled=true`) |
| **Routes** | `aws_route.*` | ⚠️ May auto-create or need import |
| **RT Associations** | `aws_route_table_association.*` | ✅ Yes (per association) |

---

## Import Workflow

```
┌─────────────────────────────────────────┐
│ 1. Get AWS Resource IDs                 │
│    (VPC, Subnets, Route Tables, etc.)   │
└────────────┬────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│ 2. Configure main.tf with hardcoded     │
│    values from your existing resources   │
└────────────┬────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│ 3. Run terraform init                   │
└────────────┬────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│ 4. Import Resources Using Commands      │
│    (VPC → Subnets → IGW → Routes → RT)  │
└────────────┬────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│ 5. Run terraform plan to verify         │
│    (should show NO changes)             │
└────────────┬────────────────────────────┘
             ↓
┌─────────────────────────────────────────┐
│ 6. terraform apply to save state        │
└─────────────────────────────────────────┘
```

---

## Step-by-Step Import Commands

### **Step 1: Get Your Resource IDs**

From AWS Console or AWS CLI:

```bash
# Get VPC ID
aws ec2 describe-vpcs --region ap-south-1 --query 'Vpcs[*].[VpcId,Tags[?Key==`Name`].Value|[0]]' --output table

# Get Subnet IDs
aws ec2 describe-subnets --region ap-south-1 --query 'Subnets[*].[SubnetId,AvailabilityZone,CidrBlock]' --output table

# Get Route Table IDs
aws ec2 describe-route-tables --region ap-south-1 --query 'RouteTables[*].[RouteTableId,Tags[?Key==`Name`].Value|[0]]' --output table

# Get IGW ID
aws ec2 describe-internet-gateways --region ap-south-1 --query 'InternetGateways[*].[InternetGatewayId,Attachments[0].VpcId]' --output table

# Get NAT Gateway ID
aws ec2 describe-nat-gateways --region ap-south-1 --query 'NatGateways[*].[NatGatewayId,SubnetId,PublicIp]' --output table

# Get Elastic IP ID
aws ec2 describe-addresses --region ap-south-1 --query 'Addresses[*].[AllocationId,PublicIp,AssociationId]' --output table
```

---

### **Step 2: Configure main.tf**

Replace variable references with hardcoded values:

```hcl
provider "aws" {
  region = "ap-south-1"
}

module "vpc" {
  source = "../../../modules/vpc"
  
  vpc_cidr                  = "10.0.0.0/16"
  status_enable_dns_support = true
  enable_dns_hostnames      = true
  
  tags = {
    Name = "Dev-VPC"
  }
  
  public_subnets = {
    public1 = {
      cidr                    = "10.0.16.0/20"
      az                      = "ap-south-1a"
      map_public_ip_on_launch = false
      tags = {
        Name = "Dev-Subnet-Public"
      }
    }
  }
  
  private_subnets = {
    private1 = {
      cidr                    = "10.0.32.0/19"
      az                      = "ap-south-1a"
      map_public_ip_on_launch = false
      tags = {
        Name = "Dev-Subnet-Private"
      }
    }
  }
  
  igw_tags = {
    Name = "Dev-IGW"
  }
  
  nat_enabled   = true
  nat_subnet_id = "subnet-007a1ea7fc43750c5"
  
  create_public_route_table      = false
  existing_public_route_table_id = "rtb-074d0ad0186fb3b23"
  
  create_private_route_table      = true
  existing_private_route_table_id = "rtb-0ee4a2d49554464bf"
  
  public_rt_tags = {}
  main_rt_tags = {
    Name = "Dev-RT-Public"
  }
  private_rt_tags = {
    Name = "Dev-RT-Private"
  }
  
  manage_main_igw_route = true
  manage_public_assoc   = true
  manage_private_assoc  = true
}
```

---

### **Step 3: Initialize Terraform**

```bash
cd ~/Desktop/sedin-iac/ap-south-1/VPC/Dev-VPC
terraform init
```

---

### **Step 4: Import Resources (In Order)**

#### **4.1 Import VPC**

```bash
terraform import 'module.vpc.aws_vpc.this' vpc-0123456789abcdef0
```

---

#### **4.2 Import Public Subnets**

```bash
terraform import 'module.vpc.aws_subnet.public["public1"]' subnet-public1id
```

---

#### **4.3 Import Private Subnets**

```bash
terraform import 'module.vpc.aws_subnet.private["private1"]' subnet-private1id
```

---

#### **4.4 Import Internet Gateway**

```bash
terraform import 'module.vpc.aws_internet_gateway.this[0]' igw-0123456789abcdef0
```

---

#### **4.5 Import Main Route Table**

```bash
terraform import 'module.vpc.aws_route_table.main' rtb-mainid
```

---

#### **4.6 Import Main RT Association**

```bash
terraform import 'module.vpc.aws_main_route_table_association.main' vpc-0123456789abcdef0
```

---

#### **4.7 Import NAT Elastic IP**

```bash
terraform import 'module.vpc.aws_eip.nat[0]' eipalloc-0123456789abcdef0
```

---

#### **4.8 Import NAT Gateway**

```bash
terraform import 'module.vpc.aws_nat_gateway.this[0]' nat-0123456789abcdef0
```

---

#### **4.9 Import Public Route Table (if not created)**

```bash
terraform import 'module.vpc.aws_route_table.public[0]' rtb-public-id
```

---

#### **4.10 Import Private Route Table (if not created)**

```bash
terraform import 'module.vpc.aws_route_table.private[0]' rtb-private-id
```

---

#### **4.11 Import Route Table Associations**

**Public Subnet Association:**
```bash
terraform import 'module.vpc.aws_route_table_association.public_assoc["public1"]' subnet-public1id/rtb-public-id
```

**Private Subnet Association:**
```bash
terraform import 'module.vpc.aws_route_table_association.private_assoc["private1"]' subnet-private1id/rtb-private-id
```

---

#### **4.12 Import Routes (if not auto-created)**

**Main IGW Route (0.0.0.0/0 → IGW):**
```bash
terraform import 'module.vpc.aws_route.main_internet_route[0]' rtb-mainid_0.0.0.0/0
```

**Public IGW Route (0.0.0.0/0 → IGW):**
```bash
terraform import 'module.vpc.aws_route.public_internet_route[0]' rtb-publicid_0.0.0.0/0
```

**Private NAT Route (0.0.0.0/0 → NAT):**
```bash
terraform import 'module.vpc.aws_route.private_nat_route[0]' rtb-privateid_0.0.0.0/0
```

---

### **Step 5: Verify Imports**

After each import, run:

```bash
terraform plan
```

Expected output: **No changes**

If you see "Plan: X to add, Y to change, Z to destroy", check your configuration or re-import resources.

---

### **Step 6: Save State**

Once all imports complete and `terraform plan` shows no changes:

```bash
terraform apply
```

---

## Configuration Examples

### **Example 1: Simple VPC with Public Subnet Only**

```hcl
provider "aws" {
  region = "ap-south-1"
}

module "vpc" {
  source = "../../../modules/vpc"
  
  vpc_cidr                  = "10.0.0.0/16"
  status_enable_dns_support = true
  enable_dns_hostnames      = true
  
  tags = {
    Name = "Simple-VPC"
  }
  
  public_subnets = {
    public1 = {
      cidr                    = "10.0.1.0/24"
      az                      = "ap-south-1a"
      map_public_ip_on_launch = false
      tags = {
        Name = "Public-Subnet-1"
      }
    }
  }
  
  private_subnets = {}
  
  igw_tags = {
    Name = "IGW"
  }
  
  nat_enabled = false
  nat_subnet_id = null
  
  create_public_route_table = false
  existing_public_route_table_id = "rtb-existing-id"
  
  create_private_route_table = false
  
  manage_main_igw_route = true
  manage_public_assoc   = true
  manage_private_assoc  = false
}
```

---

### **Example 2: Full VPC with Public + Private Subnets + NAT**

```hcl
provider "aws" {
  region = "ap-south-1"
}

module "vpc" {
  source = "../../../modules/vpc"
  
  vpc_cidr                  = "10.0.0.0/16"
  status_enable_dns_support = true
  enable_dns_hostnames      = true
  
  tags = {
    Name = "Full-VPC"
  }
  
  public_subnets = {
    public1 = {
      cidr                    = "10.0.1.0/24"
      az                      = "ap-south-1a"
      map_public_ip_on_launch = false
      tags = {
        Name = "Public-1"
      }
    }
    public2 = {
      cidr                    = "10.0.2.0/24"
      az                      = "ap-south-1b"
      map_public_ip_on_launch = false
      tags = {
        Name = "Public-2"
      }
    }
  }
  
  private_subnets = {
    private1 = {
      cidr                    = "10.0.10.0/24"
      az                      = "ap-south-1a"
      map_public_ip_on_launch = false
      tags = {
        Name = "Private-1"
      }
    }
    private2 = {
      cidr                    = "10.0.11.0/24"
      az                      = "ap-south-1b"
      map_public_ip_on_launch = false
      tags = {
        Name = "Private-2"
      }
    }
  }
  
  igw_tags = {
    Name = "IGW-Full"
  }
  
  nat_enabled = true
  nat_subnet_id = "subnet-public1id"
  
  create_public_route_table = false
  existing_public_route_table_id = "rtb-public-existing"
  
  create_private_route_table = false
  existing_private_route_table_id = "rtb-private-existing"
  
  main_rt_tags = {
    Name = "Main-RT"
  }
  public_rt_tags = {
    Name = "Public-RT"
  }
  private_rt_tags = {
    Name = "Private-RT"
  }
  
  manage_main_igw_route = true
  manage_public_assoc   = true
  manage_private_assoc  = true
}
```

---

## Troubleshooting

### **❌ Error: "Unexpected format for import"**

**Problem:** Wrong import ID format for route table associations

**Solution:** Use format `subnet-id/route-table-id`

```bash
# ❌ Wrong
terraform import 'module.vpc.aws_route_table_association.public_assoc["public1"]' subnet-id

# ✅ Correct
terraform import 'module.vpc.aws_route_table_association.public_assoc["public1"]' subnet-id/rtb-id
```

---

### **❌ Error: "Resource already exists in state"**

**Problem:** Resource already imported or exists in state

**Solution:** Remove from state and re-import

```bash
terraform state rm 'module.vpc.aws_subnet.public["public1"]'
terraform import 'module.vpc.aws_subnet.public["public1"]' subnet-id
```

---

### **❌ Error: "Instance not found"**

**Problem:** AWS resource ID doesn't exist or wrong region

**Solution:** 
1. Verify resource ID in AWS Console
2. Check region in provider block matches your resources
3. Confirm AWS CLI credentials are correct

```bash
# Verify resource exists
aws ec2 describe-vpcs --vpc-ids vpc-0123456789abcdef0 --region ap-south-1
```

---

### **❌ terraform plan shows "Plan: X to add"**

**Problem:** Resources not properly imported or configuration mismatch

**Solution:**
1. Check if all resources were imported
2. Verify configuration values match AWS resources
3. Check for missing associations or routes

```bash
terraform state list
terraform state show 'module.vpc.aws_subnet.public["public1"]'
```

---

### **⚠️ Routes Not Auto-Importing**

**Problem:** Routes (aws_route.*) may need manual import

**Solution:** Check if routes exist, then import if needed

```bash
# For main IGW route
terraform import 'module.vpc.aws_route.main_internet_route[0]' rtb-mainid_0.0.0.0/0

# For public IGW route
terraform import 'module.vpc.aws_route.public_internet_route[0]' rtb-publicid_0.0.0.0/0
```

---

## Useful Commands

```bash
# View all imported resources
terraform state list

# Show specific resource details
terraform state show 'module.vpc.aws_vpc.this'

# Remove resource from state (without deleting in AWS)
terraform state rm 'module.vpc.aws_subnet.public["public1"]'

# Refresh state from AWS
terraform refresh

# Dry-run before apply
terraform plan -out=tfplan

# View plan details
terraform show tfplan
```

---

## Next Steps

After successfully importing all resources:

1. ✅ Run `terraform plan` → should show **no changes**
2. ✅ Run `terraform apply` → saves state
3. ✅ Commit `terraform.tfstate` to version control (if using remote backend)
4. ✅ Document your VPC configuration for team reference
5. ✅ Use this as base for future infrastructure changes

---

**Questions?** Check AWS CLI output or run `terraform import -help` for additional options.
