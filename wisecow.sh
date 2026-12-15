#!/usr/bin/env bash

set -euo pipefail

export PATH="/usr/games:$PATH"

if [[ "${1:-}" != "--request" ]]; then
    echo "Wisecow listening on port 4499"

    exec socat -T 10 \
      TCP-LISTEN:4499,reuseaddr,fork \
      EXEC:'/app/wisecow.sh --request'
fi

IFS= read -r -t 5 request || exit 0

while IFS= read -r -t 5 header; do
    [[ "$header" == $'\r' || -z "$header" ]] && break
done

message=$(fortune | cowsay | sed \
    -e 's/&/\&amp;/g' \
    -e 's/</\&lt;/g' \
    -e 's/>/\&gt;/g')

body="<html><body><h1>Wisecow</h1><pre>${message}</pre></body></html>"

length=$(printf '%s' "$body" | wc -c)

printf 'HTTP/1.1 200 OK\r\n'
printf 'Content-Type: text/html; charset=utf-8\r\n'
printf 'Content-Length: %s\r\n' "$length"
printf 'Connection: close\r\n\r\n'
printf '%s' "$body"
