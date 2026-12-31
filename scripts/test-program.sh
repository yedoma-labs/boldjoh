#!/usr/bin/env bash
# Runs a built boldjoh against a local TLS server and files made for the test. Needs openssl.
set -euo pipefail
program=$(cd "$(dirname "$1")" && pwd)/$(basename "$1")
work=$(mktemp -d)
server=
trap '[ -z "$server" ] || { kill "$server"; wait "$server"; } 2>/dev/null || true; rm -rf "$work"' EXIT
fail() { echo "error: $1" >&2; exit 1; }
certificate() { openssl req -x509 -newkey rsa:2048 -nodes -keyout "$work/$1.key" -out "$work/$1.pem" -days "$2" -subj "/CN=$1" 2>/dev/null; }
certificate server 10
certificate file 200
port=$((20000 + RANDOM % 20000))
openssl s_server -accept "$port" -cert "$work/server.pem" -key "$work/server.key" -quiet >/dev/null 2>&1 &
server=$!
for _ in $(seq 1 50); do (exec 3<>"/dev/tcp/127.0.0.1/$port") 2>/dev/null && break; sleep 0.1; done

mkdir -p "$work/home/.config"
list="$work/home/.config/boldjoh.conf"
run() { HOME="$work/home" "$program" "$@"; }
expect() { # expect STATUS ARGUMENTS
  local want="$1" got=0
  shift
  run "$@" > "$work/out" 2> "$work/err" || got=$?
  [ "$got" = "$want" ] || { cat "$work/out" "$work/err"; fail "exit status $got instead of $want: $*"; }
}

printf 'tls localhost:%s\nfile ~/../file.pem\n' "$port" > "$list"
expect 0
grep -Eq "^ +(9|10)d .* tls +localhost:$port$" "$work/out" || { cat "$work/out"; fail "no TLS certificate"; }
expect 0 --all
grep -Eq '(199|200)d .* certificate +file$' "$work/out" || fail "no certificate from the list"
expect 0 --within 5
expect 1 --within 30
echo 'tls localhost:1' >> "$list"
expect 3 --within 5
grep -q 'tls localhost:1: no certificate received' "$work/err" || fail "an unreachable server is not reported"
echo 'tls -help' > "$list"
expect 2
echo ok
