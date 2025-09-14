# CloudFront Origin Access Control - S3用
resource "aws_cloudfront_origin_access_control" "s3" {
  name                              = "${local.full_service_name}-s3-oac"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# CloudFront Origin Access Control - Lambda用（条件付き）
resource "aws_cloudfront_origin_access_control" "lambda" {
  name                              = "${local.full_service_name}-lambda-oac"
  description                       = "Policy for Lambda Function URL origins"
  origin_access_control_origin_type = "lambda"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# CloudFront関数 - Next.js Server Actions用のヘッダー修正
resource "aws_cloudfront_function" "fix_headers" {
  name    = "${local.full_service_name}-fix-headers"
  runtime = "cloudfront-js-1.0"
  publish = true
  code    = <<EOF
function handler(event) {
  var request = event.request;
  var headers = request.headers;

  // Set the correct host header for Next.js Server Actions
  // This ensures x-forwarded-host matches the origin domain
  // headers['host'] = { value: '${local.web_domain_name}' };
  
  // Ensure x-forwarded-host is set correctly
  headers['x-forwarded-host'] = { value: '${local.web_domain_name}' };
  
  // Set x-forwarded-proto for HTTPS
  // headers['x-forwarded-proto'] = { value: 'https' };

  return request;
}
EOF
}

# CloudFrontディストリビューション
resource "aws_cloudfront_distribution" "main" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "${local.full_service_name} distribution"
  default_root_object = "index.html"

  # S3オリジン
  origin {
    domain_name              = aws_s3_bucket.static_assets.bucket_regional_domain_name
    origin_id                = "s3Origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.s3.id
  }

  # Lambdaオリジン（条件付き）
  origin {
    domain_name              = replace(replace(aws_lambda_function_url.main.function_url, "https://", ""), "/", "")
    origin_id                = "lambdaOrigin"
    origin_access_control_id = aws_cloudfront_origin_access_control.lambda.id

    custom_origin_config {
      http_port                = 80
      https_port               = 443
      origin_protocol_policy   = "https-only"
      origin_ssl_protocols     = ["TLSv1.2"]
      origin_keepalive_timeout = 5
      origin_read_timeout      = 30
    }
  }

  # 静的アセット用キャッシュビヘイビア - S3
  ordered_cache_behavior {
    path_pattern           = "/_next/static/*"
    target_origin_id       = "s3Origin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    # AWS Managed CachingOptimized
    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  }

  # パブリックアセット用キャッシュビヘイビア - S3
  ordered_cache_behavior {
    path_pattern           = "/public/*"
    target_origin_id       = "s3Origin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true
    # AWS Managed CachingOptimized
    cache_policy_id = "658327ea-f89d-4fab-a63d-7e88639e58f6"
  }

  # デフォルトキャッシュビヘイビア - Lambda（条件付き）またはS3
  default_cache_behavior {
    target_origin_id       = "lambdaOrigin"
    viewer_protocol_policy = "redirect-to-https"
    allowed_methods        = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods         = ["GET", "HEAD"]
    compress               = true

    # Use CachingDisabled for dynamic Lambda responses
    cache_policy_id = "4135ea2d-6df8-44a3-9df3-4b5a84be39ad"

    # Lambda用の場合は全ヘッダーを転送
    origin_request_policy_id = "b689b0a8-53d0-40ab-baf2-68738e2966ac"

    # Next.js Server Actions用のヘッダー修正
    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.fix_headers.arn
    }
  }

  # 地理的制限
  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  # カスタムドメイン
  aliases = [local.web_domain_name]

  # SSL証明書
  viewer_certificate {
    acm_certificate_arn      = aws_acm_certificate.main.arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  # エラーページ設定
  custom_error_response {
    error_code         = 403
    response_code      = "200"
    response_page_path = "/index.html"
  }

  custom_error_response {
    error_code         = 404
    response_code      = "200"
    response_page_path = "/index.html"
  }

  tags = {
    Name        = "${local.full_service_name}-distribution"
    Environment = var.environment
    Service     = var.service_name
  }
}
