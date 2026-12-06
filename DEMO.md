# KudosLeague — demo video script (≤3 minutes)

Goal: show a real tip moving real testnet GNOT, a badge being earned,
the leaderboard updating, and a season being crowned — all against the
live Onyx deployment.

## Setup (before recording)

- Two funded testnet keys: `tavern` (g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre)
  and `guest` (g1jacrgw983hvna3dnfumkdd6qgpzqenffnh85f6).
- Terminal with `demo.sh` ready; browser tab on the realm gnoweb page:
  https://latest.testnets.gno.land/r/g1pqxpfr646fqh7ewsfqkp0c2rv7cph4d97j9sre/kudosleague/v1
- Second browser tab: GnoScan (https://gnoscan.io) for tx verification.

## Script

**0:00–0:20 — Hook.**
"This is KudosLeague, a tipping league that lives entirely in a Gno
realm. No backend, no database — the realm is the app." Show the
gnoweb home page: season banner, leaderboards, latest tips.

**0:20–0:50 — Set a name, send a tip.**
Run `./demo.sh` step 1–2 (SetName for guest, then guest tips tavern
0.5 GNOT with message "great realm"). Narrate: "The tip is forwarded
to the recipient in the same transaction — the realm never holds
funds." Show the tx result: OK, gas used, `Tipped` event.

**0:50–1:20 — Badge earned.**
Step 3: query `HasBadge(guest, "first-tip")` → true. Refresh gnoweb:
guest appears on Top Tippers, the tip shows in Latest Tips. Open
guest's profile page: stats, First Tip badge, streak 1.

**1:20–1:50 — Whale + Beloved.**
Step 4: tavern tips guest 10 GNOT. Query badges: tavern earns Whale,
guest earns Beloved. Show the badge catalogue page with holder counts
incrementing.

**1:50–2:20 — JSON APIs for builders.**
Step 5: `LeaderboardJSON` + `StatsJSON` via `gnokey query vm/qeval`.
"Any frontend or realm can read the same standings — badges are
soulbound and composable via HasBadge."

**2:20–2:50 — Season close.**
Explain 7-day seasons; show `SeasonJSON` for the live season and the
`CloseSeason` call that crowns the champion when it ends (show the
archived result page if a past season was closed during testing, else
show the season page's "crown the champion" prompt).

**2:50–3:00 — Close.**
"KudosLeague: tips, streaks, seasons and soulbound badges — one
realm, fully on-chain. Code and deployment links are in the
submission."

## Recording notes

- Record terminal + browser side by side, 1080p, font ≥16px.
- Keep each command's output on screen ≥2s.
- If a tx is slow, cut the wait; keep the OK + TX HASH frame.
- End card: repo URL + gnoweb realm URL (3s).
