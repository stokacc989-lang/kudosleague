#!/usr/bin/env bash
# Deploy KudosLeague to the Gno.land Onyx testnet.
# Prerequisites: gnokey on PATH, keys "tavern" funded via https://faucet.gno.land
# (needs ~5 GNOT: storage deposit is 100ugnot/byte of code+state).
set -euo pipefail
export PATH="$HOME/.gno/bin:$PATH"
# Start the RPC forwarder if it is not running.
curl -s -m 3 http://127.0.0.1:8899/status >/dev/null 2>&1 || { nohup python3 "$(dirname "$0")/rpc_proxy.py" 8899 >/dev/null 2>&1 & sleep 2; }

REMOTE="http://127.0.0.1:8899"  # via rpc_proxy.py (gnokey Go client cannot reach the RPC directly through this VM egress; curl can)
CHAINID="onyx-1"
ADDR="g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre"
KEY="tavern"
HERE="$(cd "$(dirname "$0")" && pwd)"
PW_FILE="$HERE/keys/key-password.txt"

sign() { # sign <cmd...> : run gnokey with the key password on stdin
  printf '%s\n' "$(cat "$PW_FILE")" | gnokey "$@" -insecure-password-stdin
}

echo "== balance =="
gnokey query "bank/balances/$ADDR" -remote "$REMOTE"

echo "== deploy rules package p/kudos/v0 =="
cd "$HERE/p/kudos/v0"
sign maketx addpkg \
  -pkgpath "gno.land/p/$ADDR/kudos/v0" \
  -pkgdir . \
  -gas-fee 10000ugnot -gas-wanted 10000000 \
  -chainid "$CHAINID" -remote "$REMOTE" \
  "$KEY"

echo "== deploy realm r/kudosleague =="
cd "$HERE/r/kudosleague"
sign maketx addpkg \
  -pkgpath "gno.land/r/$ADDR/kudosleague" \
  -pkgdir . \
  -gas-fee 10000ugnot -gas-wanted 10000000 \
  -chainid "$CHAINID" -remote "$REMOTE" \
  "$KEY"

echo "== verify: package enabled + Render responds =="
sleep 5
gnokey query vm/qeval \
  -data "gno.land/r/$ADDR/kudosleague.CurrentSeason()" \
  -remote "$REMOTE"
gnokey query vm/qeval \
  -data "gno.land/r/$ADDR/kudosleague.Render(\"\")" \
  -remote "$REMOTE" | head -40

echo "Deployed. gnoweb: https://latest.testnets.gno.land/r/$ADDR/kudosleague"
echo "Explorer: https://gnoscan.io (search gno.land/r/$ADDR/kudosleague)"
