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
- Demo video: https://youtu.be/PMjj-bb_arY (unlisted; uploaded 6 Dec 2026, 119s, 1080p, EN narration + burned subtitles; source `demo-video/kudosleague-demo.mp4`)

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
- [x] Record demo video (script: DEMO.md) — done 6 Dec 2026, `demo-video/kudosleague-demo.mp4` (119s, 1920×1080, EN narration + burned subtitles; follows DEMO.md beats with live realm data + real demo.sh tx outputs)
- [ ] Upload demo video (unlisted, channel junikovlak — brief in `demo-video/youtube-upload.md`), add link above
- [x] Submit BUIDL (7 Des 2026, build/53461) on DoraHacks before 18 Dec 2026 08:00 WIB
- [ ] Post-submit: keep realm active (a few tips/week) for retention
      judging — CloseSeason(2970) + weekly tip #3 on 10 Dec 2026,
      CloseSeason(2971) + weekly tip #4 on 17 Dec 2026 (see
      deployment record); next close 24 Dec 2026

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
- Season 2970 close tx (CloseSeason(2970), 10 Dec 2026):
  `pOKWtIf7oXRHxZamLidGuapEuGXDMyBvRKuXEIQxUv0=` (height 1745892) —
  champion `g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre` (tipped
  10 GNOT), most loved `g1jacrgw983hvna3dnfumkdd6qgpzqenffnh85f6`
  (received 10 GNOT); 2 tips, 10.5 GNOT volume; gas used 11,704,063,
  total cost 768,100 ugnot (incl. 738,100 storage fee)
- Weekly retention tip, season 2971 (guest → tavern, 0.25 GNOT,
  tip #3, 10 Dec 2026): `OL8b7HlG3aEYUuQp3SMezKGDFBlLLRo7CAbPfSzcax0=`
  (height 1745935)
- Season 2971 close tx (CloseSeason(2971), 17 Dec 2026):
  `3LgLlFRoyN74lbJ7KAZ5Qgzrvzh8AfYTMbCAoD2BxEI=` (height 1912603) —
  champion `g1jacrgw983hvna3dnfumkdd6qgpzqenffnh85f6` (Guest Player,
  tipped 0.25 GNOT), most loved
  `g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre` (received 0.25 GNOT);
  1 tip, 0.25 GNOT volume; gas used 12,152,428, total cost
  665,500 ugnot (incl. 635,500 storage fee)
- Weekly retention tip, season 2972 (tavern → guest, 0.25 GNOT,
  tip #4, 17 Dec 2026): `ispbjhMt4eJ97MYbUjYcW9OOdB9YQpxp0yju5cTgC/s=`
  (height 1912625)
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

Verification (10 Dec 2026, season close): simulated CloseSeason(2970)
first (OK, gas used 11,704,073), then broadcast. Two-sided check:
Onyx indexer `getTransactions` success=true for both the close tx
(height 1745892) and the weekly tip tx (height 1745935); RPC `/tx`
shows SeasonClosed + BadgeEarned(champion) events; SeasonJSON(2970)
closed=true with champion/most-loved above; gnoweb season/2970 page
shows "Result (closed 2026-12-10 00:31 UTC)" and home shows season
2971 live (ends 2026-12-17 00:00 UTC) with Guest Player leading
after tip #3. Balances reconcile to the ugnot: tavern 61,335,400,
guest 113,445,400 ugnot after both txs.

Verification (17 Dec 2026, season close): simulated CloseSeason(2971)
first (OK, gas used 12,152,438), then broadcast; simulated the
season-2972 weekly tip first too (OK, gas used 15,176,624), then
broadcast. Two-sided check: Onyx indexer `getTransactions`
success=true for both the close tx (height 1912603) and the weekly
tip tx (height 1912625); RPC `/tx` shows SeasonClosed +
BadgeEarned(champion, guest) events; SeasonJSON(2971) closed=true
with champion/most-loved above; gnoweb season/2971 page shows
"Result (closed 2026-12-17 00:30 UTC)" with Champion Guest Player
(tipped 0.25 GNOT) and home shows season 2972 live (ends
2026-12-24 00:00 UTC), 4 tips / 11 GNOT all time, tavern leading
season 2972 after tip #4. Balances reconcile to the ugnot: tavern
59,160,000, guest 113,695,400 ugnot after both txs.
