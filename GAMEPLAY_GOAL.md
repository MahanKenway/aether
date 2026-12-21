# GAMEPLAY GOAL — Aether Dual-Camera Core

**This is the product spine.** Agents: every feature must serve this or be cut.

---

## One sentence
**Aether is one world read from two cameras — top-down pressure combat and side-scroll platform verbs — bound by one gauge (Aether) and one companion (Wisp).**

---

## Two loops, one game

| Loop | Camera | Primary verbs | Feels like |
|------|--------|---------------|------------|
| **Arena** | Top-down | Dash, light/heavy, parry, mark, burst | HLD / Gungeon |
| **Shaft** | Side-scroll | Run, jump, Wisp Boost, Vent, climb pipes | Hollow Knight / Celeste-lite |

**They are not two demos.** Same map graph, same Pressure/Resonance pool, same Wisp.

---

## Glue rules (from F1/F2 research)

### 1. One resource spine
- **Pressure** builds from hits in *both* cameras
- **Overheat** can only be cleared by **Wisp Vent** (side-scroll or top-down F)
- **Resonance Burst** opens sealed gates in both modes
- Split currencies = two games. **One pool only.**

### 2. Transition = diegetic verb (never a cutscene)
| Transition | Diegetic |
|------------|----------|
| City ↔ crypt hall | train door / stair |
| Hall ↔ shaft | **elevator / steam pipe** (instant, no fade >0.3s) |
| Boss wing | shaft with climb tutorial |

Guacamelee / Messenger / SPM: mode-switch is an **instant verb** on the same room geometry — Aether should feel like flipping a reading of the building, not loading a level.

### 3. Shared geometry
The crypt is **one structure**:
- Top-down: rooms on floor plan
- Side-scroll: the *same* shafts/risers seen edge-on
- Landmark: Lich throne visible from both (plan view + elevation)

### 4. Companion owns the bridge
| In top-down | In side-scroll |
|-------------|----------------|
| Mark, auto-attack, vent | **Boost (double jump)**, tether, vent |

Wisp is the **pressure valve** — the only entity that can *absorb* overheat or *lift* you across a gap.

---

## Content budget (maturity, not feature soup)

```
City (top-down hub)
  ├─ Brasswater (top-down life + shops)
  ├─ Undercroft (top-down arena)
  └─ East shaft → SIDE-SCROLL climb → Crypt floors (top-down)
         └─ Lich boss (top-down, uses resonance from climb)
```

**~1 side-scroll wing for MVP** — polished, not three half-ways.

---

## Feel targets

### Top-down
- Coyote/buffer already; hitstop 40/100ms; parry 140ms
- 70–85% walkable combat floor

### Side-scroll
- Coyote **0.1s**, var jump **0.2s**, buffer **0.15s** (همگی در `game_balance.tres` — منبع حقیقت واحد)
- Jump ≈ 2.5 body heights (Hollow Knight lean, not floaty Celeste) — **tuned 2026-09-26: 56px = 2.55×** ✓ در قرارداد (Balance: jump_velocity=-323, gravity_mult=1.0)
- F in air = **Wisp Boost** (costs Resonance)

---

## Agent checklist (do / don't)

| Do | Don't |
|----|--------|
| One Pressure gauge everywhere | Separate stamina/mana |
| Elevator/pipe as transition | Long fade / loading screen |
| Wisp button = shared verb | Auto-DPS pet |
| Ability opens *both* readings of map | Side-scroll-only powerups |
| Grayscale silhouette test | New palette per district |
| Cutscenes ≤8s, letterbox only | Mocap / long cinematics |

## Research
`research/dual-camera-gameplay/REPORT.md` + F1/F2 · `research/peer-metroidvania/findings/F1.md` (Well Dweller/Islets/Animal Well — الگوهای P1–P8 با برچسب منبع؛ اعداد حس فقط از platformer-companion)
