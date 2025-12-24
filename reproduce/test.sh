#!/bin/bash
set -e

echo "=== Testing otel_span_attr merge bug ==="
echo ""

echo "1. Request to /from-server (should have http + server attrs):"
curl -s http://localhost:8080/from-server
echo ""

echo "2. Request to /from-location (should have http + server + location attrs):"
curl -s http://localhost:8080/from-location
echo ""

echo "3. Request to /from-http (inherits http attrs correctly since no child attrs):"
curl -s http://localhost:8081/from-http
echo ""

echo "=== Check Jaeger UI at http://localhost:16686 ==="
echo "Look for service 'nginx-otel-bug-repro' and inspect span attributes."
echo ""
echo "BUG: You'll see that:"
echo "  - /from-server only has server-level attrs (missing http-level)"
echo "  - /from-location only has location-level attrs (missing http + server)"
echo "  - /from-http correctly has http-level attrs (because no override)"

