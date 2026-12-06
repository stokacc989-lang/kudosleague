# KudosLeague

**The seasonal tipping league of Gno.land.** Tip anyone in GNOT, climb the
season leaderboard, keep your daily streak alive, and earn soulbound
achievement badges. Every 7 days the season closes and its top tipper is
crowned champion on-chain.

Built for the [Gnome Tavern Hackathon](https://dorahacks.io/hackathon/gnome-tavern)
on Gno.land.

## What it does

- **Tip anyone, instantly.** `Tip(to, message)` with ugnot attached: the
  realm forwards your GNOT to the recipient in the same transaction and
  records the tip publicly (amount, message, block height, season).
- **Seasons & leaderboards.** Time is split into 7-day seasons aligned to
  the Unix epoch. Each season tracks top tippers and most-loved players;
  standings are readable on gnoweb and via JSON APIs.
- **Streaks.** Tipping on consecutive days builds a streak (3-day and
  7-day badges); miss a day and it resets — your best streak is kept.
- **Soulbound badges.** Nine achievements (First Tip, Regular, Patron,
  Whale, Beloved, Warming Up, On Fire, Social Butterfly, Season
  Champion) are earned once, held forever, and can never be transferred
  or revoked. Any realm or frontend can check them with `HasBadge`.
- **Champions.** When a season ends, anyone can call `CloseSeason`:
  the top tipper (ties broken by most received, then address) is
  crowned Season Champion and the result is archived forever.
- **Profiles.** Optional display names, per-player pages with stats,
  badges, season standing and recent tips — all rendered by the realm
  itself on gnoweb.

## Deployment

| | |
|---|---|
| Network | Gno.land Onyx testnet (`onyx-1`) |
| Realm | `gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague/v1` |
| Rules package | `gno.land/p/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudos/v0` |
| gnoweb | https://latest.testnets.gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague/v1 |
| Explorer | https://gnoscan.io (search the realm path above) |

## How to use

You need the Gno toolchain (`gno`, `gnokey`) and a funded testnet key
(faucet: https://faucet.gno.land).

```sh
# Tip 0.5 GNOT with a message
gnokey maketx call \
  -pkgpath "gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague/v1" \
  -func Tip -args <recipient-g1-address> -args "great work" \
  -send 500000ugnot -gas-fee 30000ugnot -gas-wanted 20000000 \
  -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 <your-key>

# Set your display name
gnokey maketx call \
  -pkgpath "gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague/v1" \
  -func SetName -args "Your Name" \
  -gas-fee 30000ugnot -gas-wanted 20000000 \
  -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 <your-key>

# Crown a finished season's champion (anyone may call)
gnokey maketx call \
  -pkgpath "gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague/v1" \
  -func CloseSeason -args <season-number> \
  -gas-fee 30000ugnot -gas-wanted 20000000 \
  -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 <your-key>
```

Read-only queries (no key needed):

```sh
gnokey query vm/qeval \
  -data "gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague/v1.LeaderboardJSON(2970, \"sent\")" \
  -remote https://rpc.latest.testnets.gno.land:443
# (2970 was the season at deploy time; query CurrentSeason() for the live one)
```

Or just open the realm on gnoweb and use the Actions tab.

## API

Crossing (transactions):

| Function | Description |
|---|---|
| `Tip(to address, message string) int` | Tip the attached ugnot (0.01–1,000,000 GNOT); returns tip id. Direct user calls only. |
| `SetName(name string)` | Set your display name (1–24 chars). |
| `CloseSeason(season int64)` | Archive an ended season and crown its champion. |

Read-only:

| Function | Description |
|---|---|
| `StatsJSON(addr) string` | Full player record as JSON. |
| `LeaderboardJSON(season, kind) string` | Top 10 of a season; kind `"sent"` or `"received"`. |
| `TipJSON(id) string` | One tip as JSON. |
| `SeasonJSON(season) string` | Season summary / archived result. |
| `BadgesJSON(addr) string` | Badge IDs a player holds. |
| `HasBadge(addr, badgeID) bool` | Soulbound badge check for other realms/frontends. |
| `CurrentSeason() int64` | Season in progress. |
| `NameOf(addr) string` | Display name. |

Events: `Tipped`, `BadgeEarned`, `NameSet`, `SeasonClosed`.

## Architecture

```
p/kudos/v0/          pure package: the game rules
  kudos.gno            badge catalogue, season calendar, text validation, GNOT formatting
  kudos_test.gno
r/kudosleague/v1/       the realm (stateful)
  kudosleague.gno      tips, streaks, seasons, badges, JSON APIs
  render.gno           gnoweb pages: home, profiles, badges, seasons, tips
  kudosleague_test.gno
```

Design choices worth noting:

- **Rules in a pure package.** The badge catalogue, season math and
  text validation live in `p/kudos/v0`, so other realms and frontends
  read exactly the rules the league enforces.
- **Coins never rest in the realm.** A tip's ugnot is forwarded to the
  recipient in the same transaction (`BankerTypeRealmSend`); the realm
  balance stays zero, so there is no pot to drain.
- **OriginSend hygiene.** `Tip` requires a direct user call
  (`cur.Previous().IsUserCall()`) before trusting `unsafe.OriginSend()`,
  so intermediate realms and `maketx run` scripts cannot spoof a tip
  they kept the coins for.
- **Deterministic seasons.** Season boundaries are pure functions of
  Unix time (`season = unix / 604800`), and champion tie-breaks are
  fully ordered (sent desc, received desc, address asc), so every
  observer computes the same result.
- **Whitelist text validation.** Names and messages use a short rune
  whitelist instead of escaping, keeping stored text safe to embed in
  markdown pages and JSON.

## Develop

```sh
export GNOROOT=<path-to-gnolang/gno-checkout>   # stdlibs + examples
cd p/kudos/v0    && gno test ./...
cd r/kudosleague/v1 && gno test ./...
gnodev .         # local chain + gnoweb with hot reload
```

Deploy to Onyx testnet: `./deploy.sh` (see `SUBMISSION.md` for the
full checklist). Demo flow: `./demo.sh`.

## License

MIT
