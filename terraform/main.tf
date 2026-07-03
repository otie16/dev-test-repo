# Northbridge Commerce — Infrastructure
  # WARNING: This file contains intentional misconfigs for the lab
  
  terraform {
    required_providers {
      aws = {
        source  = "hashicorp/aws"
        version = "~> 5.0"
      }
    }
  }
  
  provider "aws" {
    region = "eu-west-1"
  }
  
  # ── S3: Document storage ──────────────────────────────────────
  resource "aws_s3_bucket" "documents" {
    bucket = "northbridge-documents-prod"
    # ISSUE: No versioning, no encryption, public ACL below
  }
  
  resource "aws_s3_bucket_acl" "documents" {
    bucket = aws_s3_bucket.documents.id
    acl    = "public-read"   # ISSUE: Publicly readable bucket
  }
  
  # ── Security Group: Web tier ──────────────────────────────────
  resource "aws_security_group" "web_tier" {
    name        = "northbridge-web-sg"
    description = "Web tier security group"
  
    ingress {
      description = "SSH from anywhere"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]   # ISSUE: SSH open to internet
    }
  
    ingress {
      description = "RDP from anywhere"
      from_port   = 3389
      to_port     = 3389
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]   # ISSUE: RDP open to internet
    }
  
    ingress {
      description = "HTTP"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  
    egress {
      from_port   = 0
      to_port     = 0
      protocol    = "-1"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }
  
  # ── EC2: App server ───────────────────────────────────────────
  resource "aws_instance" "app_server" {
    ami                    = "ami-0c55b159cbfafe1f0"
    instance_type          = "t3.medium"
    security_groups        = [aws_security_group.web_tier.name]
    # ISSUE: IMDSv2 not enforced (Capital One attack vector)
    # ISSUE: No monitoring enabled
    # ISSUE: No EBS encryption
  
    tags = {
      Name = "northbridge-app"
      # ISSUE: Missing Environment and Owner tags
    }
  }
  
  # ── RDS: Payment database ─────────────────────────────────────
  resource "aws_db_instance" "payments_db" {
    engine                 = "postgres"
    engine_version         = "14.7"
    instance_class         = "db.t3.medium"
    allocated_storage      = 100
    db_name                = "northbridge_payments"
    username               = "nb_admin"
    password               = "Northbridge2024!"   # ISSUE: Hardcoded password
    publicly_accessible    = true                  # ISSUE: Public DB!
    skip_final_snapshot    = true                  # ISSUE: No backup on delete
    deletion_protection    = false                 # ISSUE: Can be deleted
    # ISSUE: No storage encryption
    # ISSUE: No performance insights
  }
  
  # ── IAM Role: Lambda execution ────────────────────────────────
  resource "aws_iam_role" "lambda_exec" {
    name = "northbridge-lambda-exec"
  
    assume_role_policy = jsonencode({
      Version = "2012-10-17"
      Statement = [{
        Action    = "sts:AssumeRole"
        Effect    = "Allow"
        Principal = { Service = "lambda.amazonaws.com" }
      }]
    })
  }
  
  # ISSUE: Wildcard permissions — way too broad
  resource "aws_iam_role_policy" "lambda_exec_policy" {
    name = "northbridge-lambda-policy"
    role = aws_iam_role.lambda_exec.id
  
    policy = jsonencode({
      Version = "2012-10-17"
      Statement = [{
        Effect   = "Allow"
        Action   = "*"       # ISSUE: Wildcard — grants ALL permissions
        Resource = "*"
      }]
    })
  }
