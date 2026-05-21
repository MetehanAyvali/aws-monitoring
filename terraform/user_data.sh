#!/bin/bash
yum update -y
amazon-linux-extras install nginx1 -y
systemctl start nginx
systemctl enable nginx
yum install -y stress

echo "Kurulum tamamlandi" >> /var/log/user_data.log