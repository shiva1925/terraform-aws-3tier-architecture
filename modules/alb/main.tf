# ------------------------------------------------------------------------------
# ALB Module
# Application Load Balancers for web (external) and app (internal) tiers
# ------------------------------------------------------------------------------

# ------------------------------------------------------------------------------
# External ALB - Web Tier
# ------------------------------------------------------------------------------

resource "aws_lb" "external" {
  name               = "${var.project_name}-${var.environment}-ext-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_external_sg_id]
  subnets            = var.public_subnet_ids

  enable_deletion_protection = var.enable_deletion_protection
  drop_invalid_header_fields = true

  access_logs {
    bucket  = var.access_logs_bucket_id
    prefix  = "external-alb"
    enabled = var.enable_access_logs
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-external-alb"
  })
}

# External ALB Target Group
resource "aws_lb_target_group" "web" {
  name     = "${var.project_name}-${var.environment}-web-tg"
  port     = var.web_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  deregistration_delay = 30

  health_check {
    enabled             = true
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 10
    interval            = 30
    path                = var.web_health_check_path
    port                = "traffic-port"
    protocol            = "HTTP"
    matcher             = "200-299"
  }

  stickiness {
    type            = "lb_cookie"
    cookie_duration = 86400
    enabled         = true
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-web-tg"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# External ALB - HTTP Listener (redirect to HTTPS)
resource "aws_lb_listener" "http_redirect" {
  load_balancer_arn = aws_lb.external.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type = "redirect"

    redirect {
      port        = "443"
      protocol    = "HTTPS"
      status_code = "HTTP_301"
    }
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-http-redirect"
  })
}

# External ALB - HTTPS Listener
resource "aws_lb_listener" "https" {
  count = var.certificate_arn != "" ? 1 : 0

  load_balancer_arn = aws_lb.external.arn
  port              = 443
  protocol          = "HTTPS"
  ssl_policy        = "ELBSecurityPolicy-TLS13-1-2-2021-06"
  certificate_arn   = var.certificate_arn

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-https-listener"
  })
}

# External ALB - HTTP Listener (forward when no certificate)
resource "aws_lb_listener" "http_forward" {
  count = var.certificate_arn == "" ? 1 : 0

  load_balancer_arn = aws_lb.external.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.web.arn
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-http-forward"
  })
}

# ------------------------------------------------------------------------------
# Internal ALB - App Tier
# ------------------------------------------------------------------------------

resource "aws_lb" "internal" {
  name               = "${var.project_name}-${var.environment}-int-alb"
  internal           = true
  load_balancer_type = "application"
  security_groups    = [var.alb_internal_sg_id]
  subnets            = var.private_app_subnet_ids

  enable_deletion_protection = var.enable_deletion_protection
  drop_invalid_header_fields = true

  access_logs {
    bucket  = var.access_logs_bucket_id
    prefix  = "internal-alb"
    enabled = var.enable_access_logs
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-internal-alb"
  })
}

# Internal ALB Target Group
resource "aws_lb_target_group" "app" {
  name     = "${var.project_name}-${var.environment}-app-tg"
  port     = var.app_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id

  deregistration_delay = 30

  health_check {
    enabled             = true
    healthy_threshold   = 3
    unhealthy_threshold = 3
    timeout             = 10
    interval            = 30
    path                = var.app_health_check_path
    port                = "traffic-port"
    protocol            = "HTTP"
    matcher             = "200-299"
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-app-tg"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# Internal ALB Listener
resource "aws_lb_listener" "app" {
  load_balancer_arn = aws_lb.internal.arn
  port              = var.app_port
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app.arn
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-app-listener"
  })
}
