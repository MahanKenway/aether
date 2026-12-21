# REPORT — Animation Creation & Cutscenes for Aether

**Date:** 2026-09-12 · Sources: F1 (pixel pipeline), F2 (Godot 4), F3 (indie cutscenes)

---

## 1. Pixel animation pipeline (F1)

| Step | Practice |
|------|----------|
| **Key poses** first | walk: contact / down / pass / up; attack: windup / strike / recover |
| **Timing** | Per-frame ms in Aseprite; holds = long duration; strike = 1–2 frames |
| **Onion skin** | Aseprite F3 — required for walk cycles |
| **Export** | Horizontal or matrix **spritesheet PNG** + equal cells |
| **Tags** | One tag per clip: `walk_down`, `attack_down`, `hurt`, `death` |

**Aether fit:** CraftPix swordsman already ships tagged sheets — keep that convention. New anims must use **tags + equal cells**, not random crops.

**Timing cheat (synthesized, low–medium confidence):**
- walk ~100ms/frame · run ~80ms · attack strike 50–80ms · hurt 50–80ms · death 100ms hold

---

## 2. Godot 4 systems (F2)

| Tool | Use in Aether |
|------|----------------|
| **AnimatedSprite2D** | State clips (idle/walk/attack) — already used |
| **AnimationPlayer** | **Cutscene workhorse** — camera, fade, dialogue, Call Method |
| **AnimationTree** | Only if blending overlay later — skip for now |
| **Tween** | Camera punch, dialog gates — dynamic, code-driven |

**Cutscene recipe (AnimationPlayer tracks):**
1. Property tracks (CanvasModulate, Camera2D zoom/offset, letterbox ColorRect)
2. Animation Playback (character one-shots)
3. Call Method (`open_dialogue`, `release_pause`)
4. Audio track (sting / ambience duck)

**Camera rule:** dedicated cutscene camera or property-track the player camera, then `make_current()` back — don't fight follow smoothing.

---

## 3. Indie cutscene patterns (F3)

> Mocap is irrelevant. **Letterbox = beat; pan = place; freeze = shock; dialogue = relationship.**

| Game | Pattern | Aether use |
|------|---------|------------|
| **HLD** | Silence + ≤5 comic panels, no text | Intro: image panels + music only |
| **Tunic** | Fade + diegetic manual | Beacon / train boarding: fade + sign |
| **Hades** | Dense hub dialogue on return | Brasswater NPCs densify after crypt |
| **Celeste** | Letterboxed freeze | Boss intro, overheat death moment |

**Budget:** ≤4 letterbox/freeze beats per wing · **no sequence > 8s** · city hub = dialogue, not cinematics.

---

## Aether implementation checklist

1. **Intro cutscene** — 3 panels, fade, no text (HLD style) + train whistle
2. **Boss intro** — freeze 0.4s + letterbox + Lich roar (Celeste/HLD)
3. **Crypt return** — NPC bark densify (Hades hub)
4. **Overheat death** — whiteout + cough-like SFX, no long death cam
5. **Tooling** — Aseprite tags → SpriteFrames; AnimationPlayer only for cutscenes
6. **Do not** build a general cutscene framework this week — one intro + one boss freeze is enough

## Open questions
- Exact Aseprite→Godot import plugin vs manual sheet? (manual is fine for few clips)
- F3 was saved under `game-creativity/findings/` by agent path mistake — summary still valid

## Sources
See `findings/F1.md`, `F2.md` and `research/game-creativity/findings/F3.md`
