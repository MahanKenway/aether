# Aether Skill Catalog (dual-camera · Pressure · Wisp)

One spine: **Pressure / Resonance**. Skills change *how you spend risk*, not just +damage.

---

## Light · ATTACK (top-down Arena)

| ID | Name | Effect | Unlock |
|----|------|--------|--------|
| `swift_slash` | Swift Slash | Light ×1.15, shorter recovery | start |
| `riposte_edge` | Riposte Edge | Light after parry = ×2, costs 0 pressure | parry 10× |
| `chain_pull` | Chain Pull | Finisher pulls nearby enemy to you | combo 15 |
| `pressure_edge` | Pressure Edge | Light generates +50% pressure (faster overheat risk) | level 3 |

## Heavy · ATTACK

| ID | Name | Effect | Unlock |
|----|------|--------|--------|
| `steam_cleave` | Steam Cleave | Heavy ×1.2, knockback + | start |
| `overheat_crown` | Overheat Crown | If overheat armed, heavy = AoE burst, then vent | overheat survive 3× |
| `fracture_hammer` | Fracture Hammer | Double damage on staggered (fracture broken) | crypt |
| `mark_execution` | Mark Execution | Heavy on marked target = execute <15% HP | mark 20× |

## Dash · MOBILITY

| ID | Name | Effect | Unlock |
|----|------|--------|--------|
| `ghost_step` | Ghost Step | +0.15s i-frames | level 2 |
| `pressure_rail` | Pressure Rail | Dash through enemy = pressure siphon +10 | dash kills 15 |
| `cross_slash` | Cross Slash | Dash + light = sliding strike (top-down) | side-scroll first clear |
| `wisp_boost` | **Wisp Boost** | **F in air** — extra jump; costs 20 Resonance | **shaft tutorial** |

## Vent · DEFENSE (Wisp = valve)

| ID | Name | Effect | Unlock |
|----|------|--------|--------|
| `vent_clear` | Vent Clear | F when overheat — Wisp eats gauge | start |
| `vent_blast` | Vent Blast | Vent also stuns nearby 1s | vent 5× |
| `resonance_bank` | Resonance Bank | Vent stores charge; next Burst +30% | mid-game |

## Utility · F (Ally)

| ID | Name | Effect | Unlock |
|----|------|--------|--------|
| `mark_target` | Mark Target | T — companion prioritizes | start |
| `tether_lift` | Tether Lift | F near gap in side-scroll — short lift | shaft |
| `clean_combo` | Clean Combo | Kill with combo≥5 → gold +XP mult | already wired |

## Burst · R

| ID | Name | Effect | Unlock |
|----|------|--------|--------|
| `twin_strike` | Twin Strike | Area damage both characters | start |
| `rupture_seal` | Rupture Seal | Burst opens sealed gates | boss door |

---

## Design rules (for agents)

1. **Each skill = verb**, not a bigger number.
2. **At most one new skill per vertical-slice milestone.**
3. Side-scroll skills (`wisp_boost`, `tether_lift`) must appear in a room that *requires* them.
4. UI: **I / Tab** panel — group by slot (Light / Heavy / Dash / Vent / Utility / Burst).
5. Persistence: `SkillLoadout.unlocked_ids` already in save.

## MVP ship list (this slice)
1. `swift_slash` · `steam_cleave` · `ghost_step` · `vent_clear` · `mark_target`  
2. **`wisp_boost`** in shaft room (gates progress)  
3. Rest = post-slice
