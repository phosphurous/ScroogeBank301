resource "aws_wafv2_web_acl" "waf" {
  name  = "web-acl"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "web-acl-rule"
    sampled_requests_enabled   = true
  }

  lifecycle {
    ignore_changes = [rule]
  }

  rule {
    name     = "rate-limit"
    priority = 30

    action {
    block {}
    }

    statement {
    rate_based_statement {
        limit              = 500
        aggregate_key_type = "IP"
    }
    }

    visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "rate-limit-rule"
    sampled_requests_enabled   = false
    }
  }

  rule {
    name     = "aws-managed"
    priority = 1

    override_action {
      count {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"

        rule_action_override {
          action_to_use {
            count {}
          }

          name = "SizeRestrictions_QUERYSTRING"
        }

        rule_action_override {
          action_to_use {
            count {}
          }

          name = "NoUserAgent_HEADER"
        }

        scope_down_statement {
          geo_match_statement {
            country_codes = ["US", "NL"]
          }
        }
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = false
      metric_name                = "aws-managed-rule"
      sampled_requests_enabled   = false
    }
  }
}


# to be replaced with api gateway arn
resource "aws_wafv2_web_acl_association" "alb_waf_association" {
  resource_arn = var.alb_arn
  web_acl_arn  = aws_wafv2_web_acl.waf.arn
}