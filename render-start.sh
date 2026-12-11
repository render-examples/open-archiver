#!/bin/sh
# Render gives private-service addresses as host:port, without a scheme, and
# the public URL is only known at runtime. Values set explicitly win.
set -e
export MEILI_HOST="${MEILI_HOST:-http://$MEILI_HOSTPORT}"
export TIKA_URL="${TIKA_URL:-http://$TIKA_HOSTPORT}"
export APP_URL="${APP_URL:-$RENDER_EXTERNAL_URL}"
export ORIGIN="${ORIGIN:-$APP_URL}"
# The upstream entrypoint runs database migrations, then exec's the command.
exec docker-entrypoint.sh "$@"
