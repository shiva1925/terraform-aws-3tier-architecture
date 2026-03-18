# ------------------------------------------------------------------------------
# Compute Module
# Launch Templates and Auto Scaling Groups for web and app tiers
# ------------------------------------------------------------------------------

# ------------------------------------------------------------------------------
# Data Sources
# ------------------------------------------------------------------------------

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners      = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  filter {
    name   = "root-device-type"
    values = ["ebs"]
  }
}

# ------------------------------------------------------------------------------
# Web Tier - Launch Template
# ------------------------------------------------------------------------------

resource "aws_launch_template" "web" {
  name_prefix   = "${var.project_name}-${var.environment}-web-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.web_instance_type

  iam_instance_profile {
    arn = var.instance_profile_arn
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [var.web_security_group_id]
  }

  user_data = base64encode(templatefile("${path.module}/templates/web_userdata.sh", {
    environment      = var.environment
    app_port         = var.web_port
    internal_alb_dns = var.internal_alb_dns_name
  }))

  monitoring {
    enabled = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2 enforced
    http_put_response_hop_limit = 1
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = var.web_volume_size
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  tag_specifications {
    resource_type = "instance"

    tags = merge(var.common_tags, {
      Name = "${var.project_name}-${var.environment}-web"
      Tier = "web"
    })
  }

  tag_specifications {
    resource_type = "volume"

    tags = merge(var.common_tags, {
      Name = "${var.project_name}-${var.environment}-web-volume"
    })
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-web-lt"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# ------------------------------------------------------------------------------
# Web Tier - Auto Scaling Group
# ------------------------------------------------------------------------------

resource "aws_autoscaling_group" "web" {
  name_prefix = "${var.project_name}-${var.environment}-web-"

  min_size         = var.web_asg_min
  max_size         = var.web_asg_max
  desired_capacity = var.web_asg_desired

  vpc_zone_identifier = var.web_subnet_ids
  target_group_arns   = [var.web_target_group_arn]
  health_check_type   = "ELB"

  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.web.id
    version = "$Latest"
  }

  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 50
      instance_warmup        = 300
    }
  }

  enabled_metrics = [
    "GroupMinSize",
    "GroupMaxSize",
    "GroupDesiredCapacity",
    "GroupInServiceInstances",
    "GroupTotalInstances",
  ]

  dynamic "tag" {
    for_each = merge(var.common_tags, {
      Name = "${var.project_name}-${var.environment}-web"
    })

    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Web Tier - Scaling Policy (Target Tracking on CPU)
resource "aws_autoscaling_policy" "web_cpu" {
  name                   = "${var.project_name}-${var.environment}-web-cpu-policy"
  autoscaling_group_name = aws_autoscaling_group.web.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = var.cpu_target_value
  }
}

# Web Tier - Scaling Policy (Target Tracking on ALB Request Count)
resource "aws_autoscaling_policy" "web_request_count" {
  name                   = "${var.project_name}-${var.environment}-web-request-policy"
  autoscaling_group_name = aws_autoscaling_group.web.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ALBRequestCountPerTarget"
      resource_label         = var.web_alb_resource_label
    }

    target_value = var.request_count_target_value
  }
}

# ------------------------------------------------------------------------------
# App Tier - Launch Template
# ------------------------------------------------------------------------------

resource "aws_launch_template" "app" {
  name_prefix   = "${var.project_name}-${var.environment}-app-"
  image_id      = data.aws_ami.amazon_linux.id
  instance_type = var.app_instance_type

  iam_instance_profile {
    arn = var.instance_profile_arn
  }

  network_interfaces {
    associate_public_ip_address = false
    security_groups             = [var.app_security_group_id]
  }

  user_data = base64encode(templatefile("${path.module}/templates/app_userdata.sh", {
    environment = var.environment
    app_port    = var.app_port
    db_host     = var.db_host
    db_name     = var.db_name
  }))

  monitoring {
    enabled = true
  }

  metadata_options {
    http_endpoint               = "enabled"
    http_tokens                 = "required" # IMDSv2 enforced
    http_put_response_hop_limit = 1
  }

  block_device_mappings {
    device_name = "/dev/xvda"

    ebs {
      volume_size           = var.app_volume_size
      volume_type           = "gp3"
      encrypted             = true
      delete_on_termination = true
    }
  }

  tag_specifications {
    resource_type = "instance"

    tags = merge(var.common_tags, {
      Name = "${var.project_name}-${var.environment}-app"
      Tier = "app"
    })
  }

  tag_specifications {
    resource_type = "volume"

    tags = merge(var.common_tags, {
      Name = "${var.project_name}-${var.environment}-app-volume"
    })
  }

  tags = merge(var.common_tags, {
    Name = "${var.project_name}-${var.environment}-app-lt"
  })

  lifecycle {
    create_before_destroy = true
  }
}

# ------------------------------------------------------------------------------
# App Tier - Auto Scaling Group
# ------------------------------------------------------------------------------

resource "aws_autoscaling_group" "app" {
  name_prefix = "${var.project_name}-${var.environment}-app-"

  min_size         = var.app_asg_min
  max_size         = var.app_asg_max
  desired_capacity = var.app_asg_desired

  vpc_zone_identifier = var.app_subnet_ids
  target_group_arns   = [var.app_target_group_arn]
  health_check_type   = "ELB"

  health_check_grace_period = 300

  launch_template {
    id      = aws_launch_template.app.id
    version = "$Latest"
  }

  instance_refresh {
    strategy = "Rolling"

    preferences {
      min_healthy_percentage = 50
      instance_warmup        = 300
    }
  }

  enabled_metrics = [
    "GroupMinSize",
    "GroupMaxSize",
    "GroupDesiredCapacity",
    "GroupInServiceInstances",
    "GroupTotalInstances",
  ]

  dynamic "tag" {
    for_each = merge(var.common_tags, {
      Name = "${var.project_name}-${var.environment}-app"
    })

    content {
      key                 = tag.key
      value               = tag.value
      propagate_at_launch = true
    }
  }

  lifecycle {
    create_before_destroy = true
  }
}

# App Tier - Scaling Policy (Target Tracking on CPU)
resource "aws_autoscaling_policy" "app_cpu" {
  name                   = "${var.project_name}-${var.environment}-app-cpu-policy"
  autoscaling_group_name = aws_autoscaling_group.app.name
  policy_type            = "TargetTrackingScaling"

  target_tracking_configuration {
    predefined_metric_specification {
      predefined_metric_type = "ASGAverageCPUUtilization"
    }

    target_value = var.cpu_target_value
  }
}
