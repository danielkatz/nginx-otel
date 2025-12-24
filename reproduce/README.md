# Reproducing otel_span_attr merge bug

This setup demonstrates that `otel_span_attr` directives are **not merged** across 
http/server/location levels - they **replace** parent attributes instead.

## Steps to reproduce

1. **Build and start the services:**

   ```bash
   cd reproduce
   docker compose up --build
   ```

2. **Send test requests:**

   ```bash
   # Request to location that should have BOTH http-level and server-level attrs
   curl http://localhost:8080/from-server

   # Request to location with its own attrs (should have all three levels)
   curl http://localhost:8080/from-location

   # Request to server without otel_span_attr (correctly inherits http-level)
   curl http://localhost:8081/from-http
   ```

3. **View traces in Jaeger UI:**

   Open http://localhost:16686 in your browser.
   
   Select service `nginx-otel-bug-repro` and click "Find Traces".

4. **Observe the bug:**

   Inspect the span attributes for each request:

   | Endpoint | Expected Attributes | Actual Attributes |
   |----------|---------------------|-------------------|
   | `/from-server` | `config.level=server`, `server.defined_at=server-block`, `http.defined_at=http-block` | Only `config.level=server`, `server.defined_at=server-block` |
   | `/from-location` | All three levels | Only `config.level=location`, `location.defined_at=location-block` |
   | `/from-http` | `config.level=http`, `http.defined_at=http-block` | ✅ Correct (no child attrs to override) |

## Expected behavior

Span attributes from parent levels should be **merged** with child level attributes,
not replaced. If the same attribute name is defined at multiple levels, the most 
specific (child) value should win.

## Root cause

In `src/http_module.cpp`, the `mergeLocationConf` function:

```cpp
if (conf->spanAttrs.elts == NULL) {
    conf->spanAttrs = prev->spanAttrs;
}
```

This only inherits parent attrs when child has **none**. When child has any attrs, 
parent attrs are completely discarded.

