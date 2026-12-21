# PLAYBOOK — Game Craft, Direction, Scope (for Aether agents)

**Date:** 2026-09-12 · Sources: F1 (fun craft), F2 (production)

---

## 1. Fun techniques most teams underuse (F1)

| Technique | What it is | Aether apply |
|-----------|------------|--------------|
| **Juice as amplification** | Same event, louder feedback (shake, flash, sfx) | hitstop already — add spark burst on crit |
| **Anticipation frames** | Windup before strike (readability + fairness) | attack strike_at already — keep 40/15/45 split |
| **Input buffer ~9–10f** | Intent over frame-perfect | 0.15–0.18s — done |
| **Compulsion loop** | anticipate → act → **variable** reward | combo clean gold ×1.15, not flat XP |
| **Readability** | Enemy color language, silhouette test | grayscale test per room |
| **Diegetic feedback** | Status on the world (pipe gauges) | Ironreach gauges, not only HUD |

**Secret sauce:** juice that *clarifies* (which enemy? which meter?) beats juice that *decorates*.

---

## 2. Production method (F2)

### Vertical slice (not horizontal demo)
One path through **every layer**:
```
City hub → train → Brasswater → shaft (side-scroll) → crypt room → Wisp Vent → boss freeze → loot
```
+ art + audio + UI + fail/success. **This is the ship unit.**

### MoSCoW every week
| Must | Should | Could | Won't (this slice) |
|------|--------|-------|---------------------|
| Pressure combat | Pipe gauges | Skill tree UI | Multiplayer |
| Dual camera glue | Cutscene letterbox | More districts | Crafting |

**Cut Could first. Never cut the core loop or slice path.** Keep a **cut-log**.

### Risk-first order
1. Spike scariest unknown **first** (dual-camera transition, save, perf)
2. Then content scale-up
3. Playtest every 1–2 weeks — **change one variable**, retest

### Art bible (1 enforceable page)
Palette + silhouettes + materials + do/don't + export (tiles 16px, tags).
Aether: `DESIGN.md` + `GAMEPLAY_GOAL.md` + accent `#E8A040`.

---

## 3. Agent working rules

1. **Read `GAMEPLAY_GOAL.md` before any feature.** If it doesn't serve dual-camera + one gauge → cut.
2. **Ship the vertical slice path first** — no new districts until shaft→boss works.
3. **One change per playtest note** — don't stack 5 systems then wonder why it feels off.
4. **Juice = clarity.** If a VFX doesn't tell the player *what* happened, remove it.
5. **Keep cut-log** when dropping features (so they don't silently return as half-features).
6. **No new research docs this week** — implement the slice.

---

## 4. Failure modes agents repeat

| Anti-pattern | Fix |
|--------------|-----|
| Horizontal demo (many 50% features) | Vertical slice |
| Cut-log empty; features resurrect | Write cuts in `research/CUT_LOG.md` |
| New district before old is fun | Freeze content until slice playtest |
| Juice = random particles | Every VFX maps to a readable event |
| "Just one more system" | MoSCoW gate |

## Sources
F1: Wikipedia Game feel, arXiv juice survey, SmashWiki lag/buffer, Compulsion loop, Dead Space UI (Polygon)  
F2: Wikipedia Vertical slice, Playtest, MVP, Scope, Risk, Agile — see `findings/F1.md` `F2.md`
