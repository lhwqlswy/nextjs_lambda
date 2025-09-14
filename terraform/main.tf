# フロントエンドモジュール - Next.jsアプリケーション用
# S3、CloudFront、Route53、Lambda Function URLを統合管理

provider "aws" {
  region  = local.region_ap_northeast_1
  profile = "private"
}

provider "aws" {
  alias   = "us_east_1"
  region  = local.region_us_east_1
  profile = "private"
}

locals {
  tf                    = "terraform"
  full_service_name     = "${var.project_name}-${var.service_name}"
  web_domain_name       = "${var.service_name}.${var.domain_name}"
  region_ap_northeast_1 = "ap-northeast-1"
  region_us_east_1      = "us-east-1"
}
