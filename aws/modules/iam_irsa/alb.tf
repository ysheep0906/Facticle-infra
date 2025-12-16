# ALB AssumeRole
data "aws_iam_policy_document" "alb_assume_role" {
  statement {
    effect = "Allow"
    actions = ["sts:AssumeRoleWithWebIdentity"]

    principals {
      type        = "Federated"
      identifiers = [var.aws_iam_openid_connect_provider_arn]
    }

    condition {
    test     = "StringEquals"
    variable = "${replace(var.aws_iam_openid_connect_provider_url, "https://", "")}:sub"
    values   = ["system:serviceaccount:kube-system:aws-load-balancer-controller"] 
    }

    condition {
      test     = "StringEquals"
      variable = "${replace(var.aws_iam_openid_connect_provider_url, "https://", "")}:aud"
      values   = ["sts.amazonaws.com"]
    }
  }
}

# ALB IAM Role
resource "aws_iam_role" "alb_role" {
  name               = "${var.project}-aws-lb-controller-role"
  assume_role_policy = data.aws_iam_policy_document.alb_assume_role.json
}

# AWS 공식 정책
resource "aws_iam_policy" "alb_controller_policy" {
  name   = "${var.project}-alb-controller-policy"
  policy = file("${path.module}/policies/AWSLoadBalancerControllerIAMPolicyV1.json")
}

# ALB Role Attachment
resource "aws_iam_role_policy_attachment" "alb_attach" { 
  role       = aws_iam_role.alb_role.name
  policy_arn = aws_iam_policy.alb_controller_policy.arn
}