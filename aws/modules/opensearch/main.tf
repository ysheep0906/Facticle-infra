resource "aws_opensearch_domain" "search" {
  domain_name = "${var.project}-search"
  
  engine_version = "OpenSearch_2.11"

  cluster_config {
    instance_type  = "t3.small.search"
    instance_count = 2

    zone_awareness_enabled = true
    zone_awareness_config {
      availability_zone_count = 2
    }
  }

  ebs_options {
    ebs_enabled = true
    volume_size = 20
    volume_type = "gp3"
  }

  vpc_options {
    subnet_ids = [var.private_subnets[0], var.private_subnets[1]]
    security_group_ids = [
      aws_security_group.os_sg.id
    ]
  }

  access_policies = data.aws_iam_policy_document.opensearch_access.json
}

data "aws_caller_identity" "current" {} 

data "aws_region" "current" {}

data "aws_iam_policy_document" "opensearch_access" { # 
  statement {
    effect = "Allow"

    principals {
      type        = "AWS"
      identifiers = [
        var.backend_irsa_role_arn,
        var.crawler_irsa_role_arn
      ]
    }

    actions = ["es:ESHttp*"]
    resources = [
      "arn:aws:es:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:domain/${var.project}-search/*"
    ]
  }
}


# OpenSearch Security Group
resource "aws_security_group" "os_sg" {
  name   = "${var.project}-os-sg"
  vpc_id = var.vpc_id

  ingress {
    description = "Allow access from EKS nodes"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    security_groups = [
      var.node_group_security_group_id
    ]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}