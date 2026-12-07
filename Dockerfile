FROM nginx:stable

RUN apt update && apt -y install iputils-ping curl \
    && rm -rf /var/lib/apt/lists/*

RUN rm -f /etc/nginx/conf.d/default.conf \
    && mkdir -p /etc/nginx/stream.conf.d

# Balanceamento de carga via TCP (camada 4).
RUN printf '%s\n' \
    'upstream http_read {' \
    '    zone wordpress_backend 64k;' \
    '    resolver 127.0.0.11 valid=10s ipv6=off;' \
    '    server webserver:80 resolve;' \
    '}' \
    '' \
    'server {' \
    '    listen 8080;' \
    '    proxy_pass http_read;' \
    '}' > /etc/nginx/stream.conf.d/tcp_loadbalance.conf

RUN printf '\nstream {\n    include /etc/nginx/stream.conf.d/*.conf;\n}\n' \
    >> /etc/nginx/nginx.conf

EXPOSE 8080
