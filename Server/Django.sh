#!/usr/bin/env bash

set -euo pipefail

# 在 Django 项目根目录（如 /var/www/django）以项目所有者运行。
# 新项目可先在空目录中执行：
# sudo apt install python3-venv
# python3 -m venv .venv
# .venv/bin/python -m pip install django
# .venv/bin/django-admin startproject mysite .
# 优先复用已激活的虚拟环境，否则使用项目内的 .venv。
if [[ ! -f manage.py ]]; then
    echo '请在包含 manage.py 的项目目录中运行。' >&2
    exit 1
fi

sudo apt install python3-venv python3-dev build-essential
venv=${VIRTUAL_ENV:-$PWD/.venv}
if [[ ! -e $venv ]]; then
    python3 -m venv "$venv"
fi
if [[ -f requirements.txt ]]; then
    "$venv/bin/python" -m pip install -r requirements.txt
fi
"$venv/bin/python" -m pip install django uwsgi

# 以下示例按实际项目路径、虚拟环境和 WSGI 模块调整。
# /var/www/django/uwsgi.ini
# [uwsgi]
# chdir = /var/www/django
# home = /var/www/django/.venv
# module = mysite.wsgi:application
# master = true
# processes = 2
# threads = 4
# max-requests = 5000
# vacuum = true
# socket = /run/uwsgi/django.sock
# chmod-socket = 660

# /etc/systemd/system/uwsgi.service
# [Unit]
# Description=uWSGI Django
#
# [Service]
# User=www-data
# Group=www-data
# RuntimeDirectory=uwsgi
# ExecStart=/var/www/django/.venv/bin/uwsgi --ini /var/www/django/uwsgi.ini
# KillSignal=SIGQUIT
# Restart=always
#
# [Install]
# WantedBy=multi-user.target
# sudo systemctl daemon-reload
# sudo systemctl enable --now uwsgi

# /etc/nginx/conf.d/django.conf（static 对应 collectstatic 的输出目录）
# server {
#     listen 8000;
#     listen [::]:8000;
#     server_name django.example.com;
#     charset utf-8;
#     client_max_body_size 100M;
#     location / {
#         include uwsgi_params;
#         uwsgi_pass unix:/run/uwsgi/django.sock;
#     }
#     location /static/ {
#         alias /var/www/django/static/;
#     }
#     location = /favicon.ico {
#         root /var/www/django/static;
#         log_not_found off;
#         access_log off;
#     }
# }
