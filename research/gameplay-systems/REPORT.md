# REPORT — Aether: Game Feel, Animation, Rewards, Level Pacing

**Date:** 2026-09-11

## Conclusions

### 1. Combat feel
- Input buffer ~**150ms**; parry window ~**140ms**; light hitstop ~**40ms**, heavy ~**100ms** [1]
- Camera trauma² shake; max-wins when stacking hitstops [1]
- Aether already uses BUFFER 0.2, parry 0.14 — align buffer to **0.15** and hitstops to research values

### 2. Character animation
- Attack split: **~40% anticipation / ~15% strike / ~45% recovery**; light ~8f @10–12 FPS (~0.28s) [2]
- Idle 6–8 FPS breathe; walk 10 FPS; run 12–14 FPS [2]
- Hurt: 50–80ms flash + 3–6f one-shot; death one-shot hold [2]
- Map: light `duration 0.28 strike 0.11`; heavy `0.50 strike 0.22` (already close)

### 3. Rewards
- XP: mild curve, early levels fast (10–20 min to first levels) [3]
- Combo kill: extra gold + XP mult when no damage taken [3]
- Room clear: skill bonus not kill-spam [3]
- Boss: 6–10× trash HP, adds over sponges [4]

### 4. Level pacing
- 15–30 min dungeon: 6–10 combat rooms, 2–4 threats, 1 mid safe room, checkpoint at boss [4]
- Backtracking ≤10% clear time; cleared rooms stay cleared [4]
- Companion: follow 1–2 body lengths, auto-assist, revive with cooldown [4]

## Implemented in Aether
- `GameBalance`: combo_kill gold/XP, room_clear XP/gold (already present; wired on defeat)
- `CombatArea._on_enemy_defeated`: combo kill + room clear rewards
- Attack ability timings: light 0.28/0.11, heavy 0.50/0.22
- Input buffer 0.15 in player_controller
- Hitstop light 0.04 / heavy 0.10 via ability resources

## Sources
1. Celeste / game-feel notes (F1 findings)
2. Godot + CraftPix animation docs (F2)
3. Dead Cells / JRPG XP (F3)
4. Wikipedia level design / boss / companion AI (F4)
