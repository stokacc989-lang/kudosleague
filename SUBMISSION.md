# Gnome Tavern submission — KudosLeague

Hackathon: https://dorahacks.io/hackathon/gnome-tavern
Submission deadline: **18 Dec 2026 08:00 WIB** (01:00 UTC)

## Submission draft (paste into "Submit Build")

**Project name:** KudosLeague

**One-liner:** A seasonal on-chain tipping league for Gno.land — tip
anyone in GNOT, climb 7-day season leaderboards, keep daily streaks,
and earn soulbound achievement badges, with season champions crowned
on-chain.

**Description:**

KudosLeague turns tipping into a game that lives entirely in a Gno
realm. Anyone can tip anyone else in ugnot with a short message: the
realm forwards the GNOT to the recipient in the same transaction
(it never holds funds), records the tip publicly, and updates streaks
and season standings.

Time runs in 7-day seasons aligned to the Unix epoch, so every client
computes the same boundaries. Each season tracks top tippers and
most-loved players. Nine soulbound badges — First Tip, Regular,
Patron, Whale, Beloved, Warming Up, On Fire, Social Butterfly, Season
Champion — are earned once and held forever; any other realm or
frontend can check them through `HasBadge`. When a season ends,
anyone can call `CloseSeason` to crown its top tipper (deterministic
tie-breaks) and archive the result.

The realm renders its own gnoweb UI: home with live leaderboards and
a tip feed, per-player profiles with stats and badges, a badge
catalogue, season pages and tip detail pages. JSON APIs
(`StatsJSON`, `LeaderboardJSON`, `TipJSON`, `SeasonJSON`) make it
composable for frontends and bots.

Technical highlights: game rules factored into a pure package
(`p/kudos/v0`) that other realms can import; strict OriginSend
hygiene (direct user calls only, so intermediate realms cannot spoof
tips); whitelist text validation for markdown-safe user content;
full unit-test coverage of flows, guards, badges, streaks, season
closing and rendering.

**Category/tags:** Social, DeFi (tipping), Gaming (seasons/badges), dApps

**Links:**
- GitHub repo: https://github.com/stokacc989-lang/kudosleague
- Live realm (gnoweb): https://latest.testnets.gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague
- Realm path: `gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague`
- Rules package: `gno.land/p/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudos/v0`
- Demo video: <add after recording — see DEMO.md>

## Checklist

- [x] Realm + rules package written (real Gno component: stateful
      realm with banker forwarding, seasons, badges)
- [x] Unit tests written (flows, guards, badges, streaks, seasons,
      JSON, render) — run green before deploy
- [x] Public GitHub repo with README
- [ ] Testnet keys funded via faucet (tavern + guest)
- [ ] Deploy p/kudos/v0, then r/kudosleague to Onyx (`./deploy.sh`)
- [ ] Verify on GnoScan + gnoweb Render + real Tip txs (`./demo.sh`)
- [ ] Record demo video (script: DEMO.md), upload, add link above
- [ ] Submit BUIDL on DoraHacks before 18 Dec 2026 08:00 WIB
- [ ] Post-submit: keep realm active (a few tips/week) for retention
      judging

## Deployment record (fill at deploy time)

- p/kudos/v0 addpkg tx: _pending_
- r/kudosleague addpkg tx: _pending_
- First Tip tx: _pending_
- Season close tx: _pending (first closeable season ends ~7 days after deploy)_
