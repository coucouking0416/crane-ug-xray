# Xray VLESS+WS node for Crane Cloud MIRA (Git-based deploy)
# MIRA builds this on Crane's builder (has internet), so Xray is
# downloaded at build time; the repo stays tiny (no binary in git).
# Listens on 8080, ws path /tk-rail, UUID from $UUID env var.
# TLS is terminated by Crane Cloud's ingress at 443; inside the
# container is plain WS.
FROM busybox:1.35-musl
ADD https://github.com/XTLS/Xray-core/releases/download/v26.11.9/Xray-linux-64.zip /tmp/xray.zip
ADD https://curl.se/ca/cacert.pem /etc/ssl/certs/ca-certificates.crt
COPY entrypoint.sh /entrypoint.sh
RUN mkdir -p /usr/local/bin \
 && unzip -o -q /tmp/xray.zip -d /tmp/xray \
 && cp /tmp/xray/xray /usr/local/bin/xray \
 && chmod +x /usr/local/bin/xray /entrypoint.sh \
 && rm -rf /tmp/xray.zip /tmp/xray \
 && mkdir -p /tmp/xray && chmod 777 /tmp/xray
EXPOSE 8080
ENTRYPOINT ["/bin/sh", "/entrypoint.sh"]
