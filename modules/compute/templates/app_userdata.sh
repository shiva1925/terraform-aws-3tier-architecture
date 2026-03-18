#!/bin/bash
# ------------------------------------------------------------------------------
# App Tier Bootstrap Script
# Installs application dependencies and configures the application server
# ------------------------------------------------------------------------------

set -euo pipefail

# Enable logging
exec > >(tee /var/log/user-data.log | logger -t user-data -s 2>/dev/console) 2>&1
echo "Starting app tier bootstrap - $(date)"

# Update system packages
dnf update -y

# Install required packages
dnf install -y python3 python3-pip amazon-cloudwatch-agent jq

# Create application user
useradd -r -s /bin/false appuser || true

# Create application directory
mkdir -p /opt/app
chown appuser:appuser /opt/app

# Create a sample Flask application
cat > /opt/app/app.py << 'APP_CODE'
from flask import Flask, jsonify
import os
import socket

app = Flask(__name__)

@app.route('/api/health')
def health():
    return jsonify({
        'status': 'healthy',
        'hostname': socket.gethostname(),
        'environment': os.environ.get('ENVIRONMENT', 'unknown')
    })

@app.route('/api/info')
def info():
    return jsonify({
        'service': 'app-tier',
        'version': '1.0.0',
        'database': os.environ.get('DB_HOST', 'not-configured'),
        'environment': os.environ.get('ENVIRONMENT', 'unknown')
    })

@app.route('/')
def root():
    return jsonify({
        'message': 'Welcome to the 3-Tier Architecture App Tier',
        'endpoints': ['/api/health', '/api/info']
    })

if __name__ == '__main__':
    app.run(host='0.0.0.0', port=int(os.environ.get('APP_PORT', 8080)))
APP_CODE

# Install Python dependencies
pip3 install flask gunicorn

# Create systemd service
cat > /etc/systemd/system/app.service << SERVICE
[Unit]
Description=Application Tier Service
After=network.target

[Service]
User=appuser
Group=appuser
WorkingDirectory=/opt/app
Environment="ENVIRONMENT=${environment}"
Environment="APP_PORT=${app_port}"
Environment="DB_HOST=${db_host}"
Environment="DB_NAME=${db_name}"
ExecStart=/usr/local/bin/gunicorn --bind 0.0.0.0:${app_port} --workers 4 --threads 2 --timeout 120 app:app
Restart=always
RestartSec=5

[Install]
WantedBy=multi-user.target
SERVICE

# Start application
systemctl daemon-reload
systemctl enable app
systemctl start app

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
            "file_path": "/var/log/user-data.log",
            "log_group_name": "/aws/ec2/${environment}/app/bootstrap",
            "log_stream_name": "{instance_id}",
            "retention_in_days": 30
          },
          {
            "file_path": "/opt/app/logs/*.log",
            "log_group_name": "/aws/ec2/${environment}/app/application",
            "log_stream_name": "{instance_id}",
            "retention_in_days": 30
          }
        ]
      }
    }
  },
  "metrics": {
    "namespace": "Custom/AppTier",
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

echo "App tier bootstrap complete - $(date)"
