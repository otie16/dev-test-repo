  # Northbridge Commerce — Variables
  
  variable "environment" {
    description = "Deployment environment"
    type        = string
    default     = "production"
  }
  
  variable "aws_region" {
    description = "AWS region"
    type        = string
    default     = "eu-west-1"
  }
  
  variable "db_password" {
    description = "Database password"
    type        = string
    sensitive   = true
    # ISSUE: This should come from Secrets Manager, not a variable
  }
