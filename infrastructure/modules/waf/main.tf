resource "aws_wafv2_web_acl" "waf" {
  name  = "web-acl"
  scope = "REGIONAL"

  default_action {
    allow {}
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "web-acl"
    sampled_requests_enabled   = true
  }

  lifecycle {
    ignore_changes = [rule]
  }
}

resource "aws_wafv2_web_acl_rule_group_association" "common" {
  rule_name   = "aws-common-rule-set"
  priority    = 50
  web_acl_arn = aws_wafv2_web_acl.waf.arn

  managed_rule_group {
    name        = "AWSManagedRulesCommonRuleSet"
    vendor_name = "AWS"
  }
}
resource "aws_wafv2_web_acl_rule_group_association" "ip_reputation" {
  rule_name   = "ip-reputation-rule-set"
  priority    = 50
  web_acl_arn = aws_wafv2_web_acl.waf.arn

  managed_rule_group {
    name        = "AWSManagedRulesAmazonIpReputationList"
    vendor_name = "AWS"
  }
}

resource "aws_wafv2_rule_group" "rate_limiting" {
  name     = "rate-limiting-rule-group"
  scope    = "REGIONAL"
  capacity = 10

  rule {
    name     = "rate-limit"
    priority = 30

    action {
    block {}
    }

    statement {
    rate_based_statement {
        limit              = 2000
        aggregate_key_type = "IP"
    }
    }

    visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "rate-limit-rule"
    sampled_requests_enabled   = false
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "rate-limit"
    sampled_requests_enabled   = false
  }
}
resource "aws_wafv2_web_acl_rule_group_association" "rate_limiting" {
  rule_name   = "rate-limiting-rule"
  priority    = 100
  web_acl_arn = aws_wafv2_web_acl.waf.arn

  rule_group_reference {
    arn = aws_wafv2_rule_group.rate_limiting.arn
  }
}

resource "aws_wafv2_web_acl_association" "example" {
  resource_arn = var.alb_arn
  web_acl_arn  = aws_wafv2_web_acl.waf.arn
}