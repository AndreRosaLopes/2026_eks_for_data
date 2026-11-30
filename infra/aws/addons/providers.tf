terraform {
  required_version = ">= 1.10"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.59"
    }
  }
}

# Credentials come from AWS_PROFILE (see .env); the region is fixed by D-001.
provider "aws" {
  region = "us-east-1"
}

locals {
  name = "eks-for-data"
}

# Found by name: no wiring between this state and the cluster state (D-077)
data "aws_eks_cluster" "this" {
  name = local.name
}
