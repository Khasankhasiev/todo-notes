FROM node:20-alpine AS builder

WORKDIR /app

COPY package*.json ./

RUN npm ci

COPY . .

RUN npm run generate

FROM nginx:1.27-alpine

RUN rm /etc/nginx/conf.d/default.conf && \
    printf '%s\n' \
      'server {' \
      '    listen 80;' \
      '    server_name localhost;' \
      '    root /usr/share/nginx/html;' \
      '    index index.html;' \
      '' \
      '    location / {' \
      '        try_files $uri $uri/ /index.html;' \
      '    }' \
      '' \
      '    location ~* \.(js|css|png|jpg|jpeg|gif|ico|svg|woff|woff2|ttf|eot|webp|avif)$ {' \
      '        expires 1y;' \
      '        add_header Cache-Control "public, immutable";' \
      '        access_log off;' \
      '    }' \
      '' \
      '    location ~* \.html$ {' \
      '        expires -1;' \
      '        add_header Cache-Control "no-store, no-cache, must-revalidate";' \
      '    }' \
      '' \
      '    gzip on;' \
      '    gzip_vary on;' \
      '    gzip_min_length 1024;' \
      '    gzip_proxied any;' \
      '    gzip_comp_level 6;' \
      '    gzip_types' \
      '        text/plain' \
      '        text/css' \
      '        text/xml' \
      '        text/javascript' \
      '        application/javascript' \
      '        application/x-javascript' \
      '        application/json' \
      '        application/xml' \
      '        application/rss+xml' \
      '        image/svg+xml;' \
      '}' \
      > /etc/nginx/conf.d/default.conf

COPY --from=builder /app/.output/public /usr/share/nginx/html

EXPOSE 80

CMD ["nginx", "-g", "daemon off;"]
