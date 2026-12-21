# REPORT — Platformer Feel + Wisp as Unique Platformer Verb

**Date:** 2026-09-12 · Sources: F1 (feel), F2 (companion verbs)

---

## 1. Platformer feel (F1)

| Parameter | Practice | Aether starting point |
|-----------|----------|----------------------|
| Jump curve | impulse + gravity + half-grav near apex + terminal | expose all 5, don't ship one `jump_velocity` |
| Coyote time | ~0.1s ledge grace | **0.1s** |
| Variable jump | ~0.2s hold-clamp | **0.2s** |
| Jump buffer | input before land | **0.15s** (reuse combat buffer) |
| Celeste band | jump ~2.5 body heights, 0.35–0.55s | side-scroll rooms only |

**Two poles:**
- **Celeste** — floaty apex, infinite forgiveness
- **Hollow Knight** — Mega Man X: snappy lift, release cuts fall, dash locks Y

**Aether pick:** Hollow-Knight-ish for combat side-scroll (dash already exists) + coyote/buffer always on.

---

## 2. Companion as verb (F2) — Kazooie rule

> Rare wanted Banjo to double-jump; the bear looked wrong — so **wings grew from the backpack**. Companion = **missing movement kit made character**.

| Game | Companion owns |
|------|----------------|
| Banjo-Kazooie | Talon Trot, Shock Spring (extra jump), Beak Bomb, glide |
| Ratchet & Clank | Clank dive, propeller, jetpack |
| Yooka-Laylee | Laylee sonar, glide, shared HP |
| Ori | Ori traverses, Sein fights (asymmetric) |

**Rule:** companion must own something the player **cannot do alone** — not ambient DPS.

---

## 3. Wisp → platformer mechanic (Aether design)

### Core verbs (side-scroll + top-down both)

| Verb | Button | Effect |
|------|--------|--------|
| **Wisp Boost** | F (ally) in air | Extra jump / dash cancel — Kazooie Shock Spring |
| **Tether** | Hold F near gap | Wisp anchors, player swings or lifts (short) |
| **Vent** | F when overheat | Wisp **absorbs** overheat, player safe — pressure valve |
| **Mark** | T | Already exists — keep |

### One strong idea
Wisp is the **pressure valve**: it eats your risk.  
- Boost = spend resonance  
- Vent = clear overheat  
- Tether = explore-only, disabled in combat rooms

### Level implication
Side-scroll zone needs **rooms that require Wisp Boost** (gap only clearable with double jump). Same as Banjo: kit gates progress.

---

## 4. Implementation checklist (do not overbuild)

1. Side-scroll: coyote 0.1 + var jump 0.2 + buffer 0.15
2. **F in air → Wisp Boost** (one extra impulse, cost resonance)
3. **F on overheat → Vent** (clear gauge, long cooldown)
4. One tutorial room: gap that needs Boost
5. No free-roam pet AI in platformer mode — Wisp follows hard, own button

## Sources
`findings/F1.md` (Celeste Player.cs, arXiv, HK interview) · `findings/F2.md` (Banjo, Clank, Ori, It Takes Two)
