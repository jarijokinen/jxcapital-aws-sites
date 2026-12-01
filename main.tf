locals {
  sites = {
    "jxcapital_com" = {
      domain_name = "jxcapital.com"
      github_repository = "jxcapital/jxcapital-com"
    },
    "jxcapital_fi" = {
      domain_name = "jxcapital.fi"
      github_repository = "jxcapital/jxcapital-fi"
    }
  }
}

data "tls_certificate" "gha" {
  url = "https://token.actions.githubusercontent.com/.well-known/openid-configuration"
}

resource "aws_iam_openid_connect_provider" "github" {
  url             = "https://token.actions.githubusercontent.com"
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.gha.certificates[0].sha1_fingerprint]

  lifecycle {
    prevent_destroy = true
  }
}

resource "aws_cloudfront_function" "s3_viewer_request" {
  name = "s3_viewer_request"
  runtime = "cloudfront-js-2.0"
  publish = true
  code = file("${path.module}/functions/s3_viewer_request.js")
}

resource "aws_cloudfront_function" "s3_viewer_response" {
  name    = "s3_viewer_response"
  runtime = "cloudfront-js-2.0"
  publish = true
  code    = file("${path.module}/functions/s3_viewer_response.js")
}

resource "aws_cloudfront_origin_request_policy" "origin_request_policy" {
  name = "origin_request_policy"
  headers_config {
    header_behavior = "whitelist"
    headers { items = ["CloudFront-Viewer-Country"] }
  }
  cookies_config       { cookie_behavior       = "none" }
  query_strings_config { query_string_behavior = "none" }
}

module "site" {
  for_each = local.sites

  source = "github.com/jarijokinen/terraform-aws-static-site"
  cloudfront_viewer_request_handler_arn = aws_cloudfront_function.s3_viewer_request.arn
  cloudfront_viewer_response_handler_arn = aws_cloudfront_function.s3_viewer_response.arn
  cloudfront_origin_request_policy_id = aws_cloudfront_origin_request_policy.origin_request_policy.id

  domain_name = each.value.domain_name

  oidc_provider_arn = aws_iam_openid_connect_provider.github.arn
  oidc_role_name = "gh-${replace(each.value.domain_name, ".", "-")}"
  oidc_subject = "repo:${each.value.github_repository}:ref:refs/heads/main"

  providers = {
    aws = aws,
    aws.route53 = aws.route53
  }
}

output "github_action_secrets" {
  value = {
    for site_name, mod in module.site :
    site_name => mod.github_action_secrets
  }
}
