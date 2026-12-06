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

deployed() { # deployed <gnoweb-path> : true if the package/realm page exists (200)
  [ "$(curl -sL -m 30 -A "Mozilla/5.0 Chrome/120.0" -o /dev/null -w '%{http_code}' "https://latest.testnets.gno.land/$1")" = "200" ]
}

echo "== deploy rules package p/kudos/v0 =="
if deployed "p/$ADDR/kudos/v0"; then
  echo "already deployed, skipping"
else
  cd "$HERE/p/kudos/v0"
  sign maketx addpkg \
    -pkgpath "gno.land/p/$ADDR/kudos/v0" \
    -pkgdir . \
    -gas-fee 40000ugnot -gas-wanted 30000000 \
    -chainid "$CHAINID" -remote "$REMOTE" \
    "$KEY"
fi

echo "== deploy realm r/kudosleague/v1 =="
if deployed "r/$ADDR/kudosleague/v1"; then
  echo "already deployed, skipping"
else
  cd "$HERE/r/kudosleague/v1"
  sign maketx addpkg \
    -pkgpath "gno.land/r/$ADDR/kudosleague/v1" \
    -pkgdir . \
    -gas-fee 100000ugnot -gas-wanted 80000000 \
    -chainid "$CHAINID" -remote "$REMOTE" \
    "$KEY"
fi

echo "== verify: wait for gpao approval (inert policy), then Render responds =="
# Onyx stores addpkg submissions inert; the gpao approval daemon enables
# them (MsgEnablePackage) after typecheck, typically within ~30 blocks.
for i in $(seq 1 36); do
  if gnokey query vm/qeval \
    -data "gno.land/r/$ADDR/kudosleague/v1.CurrentSeason()" \
    -remote "$REMOTE" 2>/dev/null | grep -q "int64"; then
    echo "realm enabled after ~$((i * 10))s"
    break
  fi
  if [ "$i" = "36" ]; then
    echo "realm not enabled after 360s — gpao may have skipped it (typecheck?); check indexer for enable/reject txs" >&2
    exit 1
  fi
  sleep 10
done
gnokey query vm/qrender \
  -data "gno.land/r/$ADDR/kudosleague/v1:" \
  -remote "$REMOTE" | head -40

echo "Deployed. gnoweb: https://latest.testnets.gno.land/r/$ADDR/kudosleague/v1"
echo "Explorer: https://gnoscan.io (search gno.land/r/$ADDR/kudosleague/v1)"
