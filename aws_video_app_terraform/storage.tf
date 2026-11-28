resource "aws_efs_file_system" "shared" {
  creation_token = "${var.project_name}-efs"
  encrypted      = true
  tags           = merge(local.common_tags, { Name = "${var.project_name}-efs" })
}

resource "aws_efs_mount_target" "app_a" {
  file_system_id  = aws_efs_file_system.shared.id
  subnet_id       = aws_subnet.app_a.id
  security_groups = [aws_security_group.efs.id]
}

resource "aws_efs_mount_target" "app_b" {
  file_system_id  = aws_efs_file_system.shared.id
  subnet_id       = aws_subnet.app_b.id
  security_groups = [aws_security_group.efs.id]
}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

resource "aws_s3_bucket" "videos" {
  bucket        = "${var.project_name}-videos-${random_id.bucket_suffix.hex}"
  force_destroy = false
  tags          = merge(local.common_tags, { Name = "${var.project_name}-videos" })
}

resource "aws_s3_bucket_public_access_block" "videos" {
  bucket                  = aws_s3_bucket.videos.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "videos" {
  bucket = aws_s3_bucket.videos.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_cloudfront_origin_access_control" "s3" {
  name                              = "${var.project_name}-s3-oac"
  description                       = "CloudFront access to private video bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

resource "aws_cloudfront_distribution" "videos" {
  enabled             = true
  comment             = "${var.project_name} video bucket distribution"
  default_root_object = "index.html"

  origin {
    domain_name              = aws_s3_bucket.videos.bucket_regional_domain_name
    origin_id                = "private-video-s3"
    origin_access_control_id = aws_cloudfront_origin_access_control.s3.id
  }

  # Optional application path routed through CloudFront to the ALB.
  origin {
    domain_name = aws_lb.app.dns_name
    origin_id   = "application-alb"
    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  ordered_cache_behavior {
    path_pattern           = "/app/*"
    target_origin_id       = "application-alb"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true

    forwarded_values {
      query_string = true
      headers      = ["*"]
      cookies {
        forward = "all"
      }
    }
  }

  default_cache_behavior {
    target_origin_id       = "private-video-s3"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = local.common_tags
}

data "aws_iam_policy_document" "cloudfront_s3_read" {
  statement {
    sid    = "AllowCloudFrontReadOnly"
    effect = "Allow"
    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.videos.arn}/*"]
    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [aws_cloudfront_distribution.videos.arn]
    }
  }
}

resource "aws_s3_bucket_policy" "videos" {
  bucket = aws_s3_bucket.videos.id
  policy = data.aws_iam_policy_document.cloudfront_s3_read.json
  depends_on = [aws_s3_bucket_public_access_block.videos]
}
