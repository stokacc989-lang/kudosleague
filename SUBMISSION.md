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
- Live realm (gnoweb): https://latest.testnets.gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague/v1
- Realm path: `gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague/v1`
- Rules package: `gno.land/p/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudos/v0`
- Demo video: <add after recording — see DEMO.md>

## Checklist

- [x] Realm + rules package written (real Gno component: stateful
      realm with banker forwarding, seasons, badges)
- [x] Unit tests written (flows, guards, badges, streaks, seasons,
      JSON, render) — run green before deploy
- [x] Public GitHub repo with README
- [x] Testnet keys funded via faucet (tavern + guest, 100 GNOT each,
      balances verified on-chain)
- [x] Deploy p/kudos/v0, then r/kudosleague/v1 to Onyx (`./deploy.sh`)
- [x] Verify on indexer + gnoweb Render + real Tip txs (`./demo.sh`)
      (GnoScan does not serve Onyx tx pages; verified via the Onyx
      indexer, gnoweb HTTP 200, and gnokey CLI queries instead)
- [ ] Record demo video (script: DEMO.md), upload, add link above
- [ ] Submit BUIDL on DoraHacks before 18 Dec 2026 08:00 WIB
- [ ] Post-submit: keep realm active (a few tips/week) for retention
      judging

## Deployment record

Network: Onyx testnet (`onyx-1`), RPC https://rpc.latest.testnets.gno.land:443.
Deployer `g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre`, demo key
`g1jacrgw983hvna3dnfumkdd6qgpzqenffnh85f6`. Onyx stores addpkg
submissions inert until the gpao approver enables them
(MsgEnablePackage) after typecheck; enable txs below.

- p/kudos/v0 addpkg tx: `VEzXRXSNlDQokQNVnHp7SNt3ihhyP2jdi1+v76c2k20=` (height 1655441)
- p/kudos/v0 enable tx: `6lV3zRcUP7J3/vvPrHweYguznRhJebu3Gnct0tNkzMA=` (height 1655450)
- r/kudosleague/v1 addpkg tx: `tpP9LpP4GmminoMXoWAzKL3CdB3fNRoyfkDQoQrM5xU=` (height 1656803)
- r/kudosleague/v1 enable tx: `jkJ9uhxi9Njy+FhsrW2cBQ7rS/0K3t69mAidqBM8NGE=` (height 1656812)
- First Tip tx (guest → tavern, 0.5 GNOT): `sFsWcw76e0J24XHWLRrAzlSFAMzCHn6CmoVxtoztPNU=` (height 1656838)
- Whale Tip tx (tavern → guest, 10 GNOT): `huWqSWeGiL2Lgv5qS+XTMPsPtlrs5zjU0mM68IkEw1s=` (height 1656841)
- SetName tx: `M+GVfpO7/3oKrT3IRhI+wyQkn9aNSgB+mQUhYYxjkKI=` (height 1656833)
- Season close tx: _pending — season 2970 ends 2026-12-10 00:00 UTC;
  first CloseSeason(2970) possible after that_
- Superseded v0 realm at `r/.../kudosleague` (addpkg
  `gLc87b/Phd0TKqDinUYNlO21f/EqhYLooi2OWc+xARg=` height 1656655,
  enable `0BA+EXM4UiixEQYZd/YJ23vuSunin6mBkTkoCW09LKk=` height
  1656664): replaced by v1 to fix the gas guidance in the rendered
  how-to-play snippet (enabled packages are immutable on Gno).

Verification (6 Dec 2026): indexer confirms all txs above
success=true; gnoweb realm + profile pages HTTP 200 with live
leaderboards; CLI qeval LeaderboardJSON/SeasonJSON/TipJSON correct;
realm balance 0 ugnot (tips forwarded same-tx); guest balance
reconciles to the ugnot (114,953,800 ugnot after demo).
