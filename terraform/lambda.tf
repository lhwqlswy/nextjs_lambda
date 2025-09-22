# Lambda関数（条件付き）
resource "aws_lambda_function" "main" {
  function_name = "${local.full_service_name}-lambda"
  role          = aws_iam_role.lambda_role.arn
  handler       = "run.sh"
  runtime       = "nodejs22.x"
  filename      = "lambda.zip"

  timeout     = 30
  memory_size = 128

  environment {
    variables = {
      AWS_LAMBDA_EXEC_WRAPPER = "/opt/bootstrap"
      NODE_ENV                = var.environment
    }
  }

  layers = [
    "arn:aws:lambda:${local.region_ap_northeast_1}:753240598075:layer:LambdaAdapterLayerX86:25"
  ]

  tags = {
    Name        = "${local.full_service_name}-lambda"
    Environment = var.environment
    Service     = var.service_name
  }
}

# Lambda実行ロール（条件付き）
resource "aws_iam_role" "lambda_role" {
  name = "${local.full_service_name}-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "lambda.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "${local.full_service_name}-lambda-role"
    Environment = var.environment
    Service     = var.service_name
  }
}

# Lambda基本実行ロールポリシー（条件付き）
resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role       = aws_iam_role.lambda_role.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Lambda Function URL（条件付き）
resource "aws_lambda_function_url" "main" {
  function_name      = aws_lambda_function.main.function_name
  authorization_type = "NONE"

  cors {
    allow_credentials = true
    allow_origins     = ["https://${local.web_domain_name}"]
    allow_methods     = ["GET", "POST", "PUT", "DELETE", "PATCH"]
    allow_headers = [
      "authorization",
      "content-type",
      "accept",
      "accept-encoding",
      "accept-language",
      "cache-control",
      "date",
      "keep-alive",
      "user-agent",
      "x-forwarded-for",
      "x-forwarded-host",
      "x-forwarded-proto",
      "next-action",
      "next-router-state-tree"
    ]
    expose_headers = ["keep-alive", "date"]
    max_age        = 86400
  }
}
