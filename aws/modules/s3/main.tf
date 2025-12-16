resource "aws_s3_bucket" "image_bucket" { # S3 버킷 생성
  bucket = "${var.project}-bucket"

  tags = {
    Name = "${var.project}-bucket"
  }
}

resource "aws_s3_bucket_public_access_block" "image_public_block" {  # S3 버킷 퍼블릭 액세스 차단 설정
  bucket = aws_s3_bucket.image_bucket.id

  block_public_acls   = true # S3 버킷에 대한 모든 퍼블릭 ACL 차단
  block_public_policy = true # 퍼블릭 정책 차단
  ignore_public_acls  = true # 퍼블릭 ACL 무시
  restrict_public_buckets = true # 퍼블릭 버킷 제한
}

resource "aws_s3_bucket_server_side_encryption_configuration" "sse" { # S3 버킷 서버 측 암호화 설정
  bucket = aws_s3_bucket.image_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}