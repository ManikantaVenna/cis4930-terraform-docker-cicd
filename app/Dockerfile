FROM nginx:1.27-alpine

COPY default.conf /etc/nginx/conf.d/default.conf

HEALTHCHECK --interval=5s --timeout=3s --retries=10 \
  CMD wget -qO- http://127.0.0.1/health | grep -q '"status":"healthy"' || exit 1

