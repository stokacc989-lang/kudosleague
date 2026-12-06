#!/usr/bin/env bash
# KudosLeague end-to-end demo against the Onyx testnet deployment.
# Uses two keys: tavern (deployer) and guest (demo tipper).
# Both must hold a little testnet GNOT (faucet: https://faucet.gno.land).
set -euo pipefail
export PATH="$HOME/.gno/bin:$PATH"
# Start the RPC forwarder if it is not running.
curl -s -m 3 http://127.0.0.1:8899/status >/dev/null 2>&1 || { nohup python3 "$(dirname "$0")/rpc_proxy.py" 8899 >/dev/null 2>&1 & sleep 2; }

REMOTE="http://127.0.0.1:8899"  # via rpc_proxy.py (gnokey Go client cannot reach the RPC directly through this VM egress; curl can)
CHAINID="onyx-1"
PKG="gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague/v1"
TAVERN="g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre"
GUEST="g1jacrgw983hvna3dnfumkdd6qgpzqenffnh85f6"
HERE="$(cd "$(dirname "$0")" && pwd)"
PW_FILE="$HERE/keys/key-password.txt"

sign() { printf '%s\n' "$(cat "$PW_FILE")" | gnokey "$@" -insecure-password-stdin; }
call() { # call <key> <func> [args...]  (extra gnokey flags via env EXTRA)
  local key="$1" fn="$2"; shift 2
  local args=()
  for a in "$@"; do args+=(-args "$a"); done
  sign maketx call -pkgpath "$PKG" -func "$fn" "${args[@]}" \
    ${EXTRA:-} -gas-fee 30000ugnot -gas-wanted 20000000 \
    -chainid "$CHAINID" -remote "$REMOTE" "$key"
}
qeval() { gnokey query vm/qeval -data "$PKG.$1" -remote "$REMOTE"; }

echo "== 1. guest sets a display name =="
call guest SetName "Guest Player"

echo "== 2. guest tips tavern 0.5 GNOT =="
EXTRA="-send 500000ugnot" call guest Tip "$TAVERN" "great realm"

echo "== 3. guest earned First Tip; standings update =="
qeval "HasBadge(address(\"$GUEST\"), \"first-tip\")"
qeval "StatsJSON(address(\"$GUEST\"))"

echo "== 4. tavern tips guest 10 GNOT: Whale + Beloved =="
EXTRA="-send 10000000ugnot" call tavern Tip "$GUEST" "whale incoming"
qeval "BadgesJSON(address(\"$TAVERN\"))"
qeval "BadgesJSON(address(\"$GUEST\"))"

echo "== 5. JSON APIs =="
SEASON=$(qeval "CurrentSeason()" | sed -n 's/.*(\([0-9]*\) int64).*/\1/p' | head -1)
qeval "LeaderboardJSON($SEASON, \"sent\")"
qeval "SeasonJSON($SEASON)"
qeval "TipJSON(1)"

echo "== 6. balances: tips landed, realm holds nothing =="
gnokey query "bank/balances/$GUEST" -remote "$REMOTE"
gnokey query "bank/balances/$TAVERN" -remote "$REMOTE"

echo "Demo complete. Browse: https://latest.testnets.gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague/v1"
