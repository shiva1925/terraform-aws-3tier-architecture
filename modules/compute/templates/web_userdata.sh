#!/bin/bash
# ------------------------------------------------------------------------------
# Web Tier Bootstrap Script
# Installs and configures Nginx as a reverse proxy to the app tier
# ------------------------------------------------------------------------------

set -euo pipefail

# Enable logging
exec > >(tee /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1
echo "Starting web tier bootstrap - $(date)"

# Update system packages
dnf update -y

# Install required packages
dnf install -y nginx amazon-cloudwatch-agent

# Configure Nginx as reverse proxy
cat > /etc/nginx/conf.d/app.conf << 'NGINX_CONF'
upstream app_backend {
    server ${internal_alb_dns}:${app_port};
}

server {
    listen ${app_port};
    server_name _;

    # Health check endpoint
    location /health {
        access_log off;
        return 200 'OK';
        add_header Content-Type text/plain;
    }

    # Proxy to application tier
    location / {
        proxy_pass         http://app_backend;
        proxy_set_header   Host             $host;
        proxy_set_header   X-Real-IP        $remote_addr;
        proxy_set_header   X-Forwarded-For  $proxy_add_x_forwarded_for;
        proxy_set_header   X-Forwarded-Proto $scheme;
        proxy_connect_timeout 60s;
        proxy_send_timeout    60s;
        proxy_read_timeout    60s;
    }

    # Static assets
    location /static/ {
        root /var/www/html;
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
}
NGINX_CONF

# Remove default server block
rm -f /etc/nginx/conf.d/default.conf

# Start and enable Nginx
systemctl enable nginx
systemctl start nginx

# Configure CloudWatch Agent
cat > /opt/aws/amazon-cloudwatch-agent/etc/amazon-cloudwatch-agent.json << 'CW_CONFIG'
{
  "agent": {
    "metrics_collection_interval": 60,
    "run_as_user": "root"
  },
  "logs": {
    "logs_collected": {
      "files": {
        "collect_list": [
          {
            "file_path": "/var/log/nginx/access.log",
            "log_group_name": "/aws/ec2/${environment}/web/nginx-access",
            "log_stream_name": "{instance_id}",
            "retention_in_days": 30
          },
          {
            "file_path": "/var/log/nginx/error.log",
            "log_group_name": "/aws/ec2/${environment}/web/nginx-error",
            "log_stream_name": "{instance_id}",
            "retention_in_days": 30
          }
        ]
      }
    }
  },
  "metrics": {
    "namespace": "Custom/WebTier",
    "metrics_collected": {
      "mem": {
        "measurement": ["mem_used_percent"]
      },
      "disk": {
        "measurement": ["used_percent"],
        "resources": ["/"]
      }
    },
    "append_dimensions": {
      "InstanceId": "$${aws:InstanceId}",
      "Environment": "${environment}"
    }
  }
}
CW_CONFIG

# Start CloudWatch Agent
systemctl enable amazon-cloudwatch-agent
systemctl start amazon-cloudwatch-agent

echo "Web tier bootstrap complete - $(date)"
