vcl 4.0;

# Dedicated cache for the public read-only API of leximega.store.
# Anything not explicitly allowed here goes straight to WordPress.

backend default {
    .host = "127.0.0.1";
    .port = "8080";
    .first_byte_timeout = 120s;
}

sub vcl_recv {
    if (req.method != "GET" && req.method != "HEAD") { return (pass); }
    if (req.http.Authorization || req.http.Cookie) { return (pass); }
    if (req.url !~ "^/(index\.php\?rest_route=/lexi/v1/(products|categories|home/sections|shipping/cities)(&|$)|wp-json/lexi/v1/(products|categories|home/sections|shipping/cities)(\?|$))") {
        return (pass);
    }
    if (req.url ~ "rest_route=.*rest_route=" || req.url ~ "^/wp-json/.*rest_route=") { return (pass); }
    if (req.url ~ "[?&](nocache|_method|_wpnonce|_envelope)=") { return (pass); }
    if (req.http.X-HTTP-Method-Override || req.http.X-WP-Nonce) { return (pass); }
    return (hash);
}

sub vcl_hash {
    hash_data(req.url);
    hash_data(req.http.host);
    if (req.http.Accept-Language) { hash_data(req.http.Accept-Language); }
    if (req.http.Origin) { hash_data(req.http.Origin); }
    return (lookup);
}

sub vcl_backend_response {
    if (bereq.uncacheable) { return (deliver); }
    if (beresp.status != 200 || beresp.http.Set-Cookie
        || beresp.http.Cache-Control !~ "public"
        || beresp.http.Cache-Control ~ "(private|no-store|no-cache)") {
        set beresp.uncacheable = true;
        set beresp.ttl = 10s;
        return (deliver);
    }
    if (beresp.ttl > 30s) { set beresp.ttl = 30s; }
    # Prices and stock: never serve anything much older than the TTL.
    set beresp.grace = 10s;
    set beresp.keep = 0s;
    return (deliver);
}

sub vcl_deliver {
    if (obj.hits > 0) { set resp.http.X-Lexi-Cache = "HIT"; } else { set resp.http.X-Lexi-Cache = "MISS"; }
    unset resp.http.X-Varnish;
    unset resp.http.Via;
    unset resp.http.Age;
}
