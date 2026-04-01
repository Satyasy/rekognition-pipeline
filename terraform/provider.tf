terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
   region = "us-east-1"
   shared_config_files = ["C:/Users/Netra Ops/.aws/config"]
   shared_credentials_files = ["C:/Users/Netra Ops/.aws/credentials"]
}