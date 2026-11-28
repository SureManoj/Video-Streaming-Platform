#!/bin/bash
set -euxo pipefail

dnf update -y
dnf install -y httpd amazon-efs-utils
systemctl enable --now httpd

mkdir -p /mnt/efs
echo "${efs_id}:/ /mnt/efs efs _netdev,tls 0 0" >> /etc/fstab
mount -a

cat > /var/www/html/index.html <<'HTML'
<!doctype html>
<html>
<head><title>Video Platform</title></head>
<body>
  <h1>Video Platform Web Server</h1>
  <p>Served by an EC2 instance in a private application subnet.</p>
  <p>Shared EFS mount: /mnt/efs</p>
</body>
</html>
HTML

systemctl restart httpd
