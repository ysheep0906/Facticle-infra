data "aws_iam_policy_document" "backend_irsa_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.aws_iam_openid_connect_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.aws_iam_openid_connect_provider_url, "https://", "")}:sub"
      values = [
        "system:serviceaccount:facticle-backend:facticle-backend-sa"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.aws_iam_openid_connect_provider_url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "backend_irsa_role" {
  name               = "${var.project}-backend-irsa"
  assume_role_policy = data.aws_iam_policy_document.backend_irsa_assume.json
}

data "aws_iam_policy_document" "backend_policy" {
  statement { # S3 Bucket Access
    effect = "Allow"
    actions = ["s3:ListBucket"]
    resources = [var.s3_bucket_arn]
  }

  statement { # S3 Object Access
    effect = "Allow"
    actions = ["s3:GetObject","s3:PutObject","s3:DeleteObject"]
    resources = ["${var.s3_bucket_arn}/*"]
  }

  statement { # OpenSearch Access
    effect = "Allow"
    actions = ["es:ESHttp*"]
    resources = ["${var.opensearch_domain_arn}/*"]
  }

  statement { # RDS Secrets Manager Access
    effect = "Allow"
    actions = ["secretsmanager:GetSecretValue"]
    resources = [var.rds_secret_arn]
  }

  statement { # General Secrets Manager Access
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]
    resources = [
      "arn:aws:secretsmanager:${var.aws_region}:*:secret:${var.project}/*"
    ]
  }
}

resource "aws_iam_policy" "backend_policy" {
  name   = "${var.project}-backend-policy"
  policy = data.aws_iam_policy_document.backend_policy.json
}

resource "aws_iam_role_policy_attachment" "backend_attach" {
  role       = aws_iam_role.backend_irsa_role.name
  policy_arn = aws_iam_policy.backend_policy.arn
}

data "aws_iam_policy_document" "crawler_irsa_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.aws_iam_openid_connect_provider_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.aws_iam_openid_connect_provider_url, "https://", "")}:sub"
      values = [
        "system:serviceaccount:facticle-crawler:facticle-crawler-sa"
      ]
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.aws_iam_openid_connect_provider_url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "crawler_irsa_role" {
  name               = "${var.project}-crawler-irsa"
  assume_role_policy = data.aws_iam_policy_document.crawler_irsa_assume.json
}

data "aws_iam_policy_document" "crawler_policy" {
  statement { # OpenSearch Access
    effect = "Allow"
    actions = ["es:ESHttp*"]
    resources = ["${var.opensearch_domain_arn}/*"]
  }

  statement { # RDS Secrets Manager Access
    effect = "Allow"
    actions = ["secretsmanager:GetSecretValue"]
    resources = [var.rds_secret_arn]
  }

  statement { # Additional Secrets Manager Access
    effect = "Allow"
    actions = [
      "secretsmanager:GetSecretValue",
      "secretsmanager:DescribeSecret"
    ]
    resources = [
      "arn:aws:secretsmanager:${var.aws_region}:*:secret:${var.project}/*"
    ]
  }
}

resource "aws_iam_policy" "crawler_policy" {
  name   = "${var.project}-crawler-policy"
  policy = data.aws_iam_policy_document.crawler_policy.json
}

resource "aws_iam_role_policy_attachment" "crawler_attach" {
  role       = aws_iam_role.crawler_irsa_role.name
  policy_arn = aws_iam_policy.crawler_policy.arn
}

