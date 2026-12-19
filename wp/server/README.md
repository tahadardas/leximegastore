# Public API cache on leximega.store

- A dedicated Varnish instance (`lexi-varnish.service`, 127.0.0.1:6089) runs with `lexi-varnish.vcl` (installed as `/etc/lexi-varnish/lexi.vcl`). The shared system Varnish is not used or modified.
- nginx sends only anonymous `GET`/`HEAD` requests (no `Authorization`, no cookies) for `/lexi/v1/products` and `/lexi/v1/home/sections` to it. The routing is the `lexi-varnish` block at the top of the site vhost. If the service is down, nginx falls back to WordPress.
- TTL is at most 30 s plus 10 s grace, so a price or stock change can take up to about 40 s to appear in these two endpoints.
- Saving the vhost from CloudPanel may overwrite the nginx block; re-add it if the cache stops hitting (`X-Lexi-Cache: HIT` header).

Rollback (on the server, as root):

    cp -p /root/lexi-nginx-before-varnish.conf "$(readlink -f /etc/nginx/sites-enabled/leximega.store.conf)"
    nginx -t && systemctl reload nginx
    systemctl disable --now lexi-varnish
