# REPORT — Metroidvania Mechanics for Aether

**Date:** 2026-09-12 · Sources: F1, F2

---

## Definition

**Metroidvania = one interconnected map + ability-as-key gates + designed backtracking**  
(guided nonlinearity — not sandbox)

---

## Core rules (F1 + F2)

| Rule | Meaning |
|------|---------|
| **Ability = key** | Unlock both *gates terrain* and *stays a permanent verb* |
| **Hard gate** | Impossible until ability/flag (Morph Ball tunnel) |
| **Soft gate** | Skill/knowledge can sequence-break early |
| **Backtracking payload** | Revisit must give shortcut / secret / remix / break |
| **Map density** | Loops + landmarks; every ability re-opens old rooms |
| **Budget** | ~8–15 critical keys; one late world-rewrite |

---

## Ability archetypes → Aether

| Classic | Aether equivalent | Lock type |
|---------|-------------------|-----------|
| Morph Ball | **Wisp Tether** (crouch/pass under pipes) | tunnel |
| Double jump | **Wisp Boost** (F in air) | high ledge |
| Dash | **Aether Dash** (already) | wide gap / spike |
| Wall climb | **Steam Climb** (vent pipes) | shaft |
| — | **Vent** (clear overheat) | opens “hot” rooms |
| — | **Resonance Burst** | opens “sealed” gates |

---

## Recommended Aether graph (MVP)

```
City ──train── Brasswater
                  │
         ┌────────┼────────┐
         ▼        ▼        ▼
     Undercroft  Ironreach  Harbor
         │        │
         ▼        ▼
   [Wisp Boost]  [Vent]
         │        │
         └────┬───┘
              ▼
         Sunken Crypt
              │
         [Resonance]
              ▼
           Warden
```

1. **Wisp Boost** unlocks high ledges in Undercroft / side rooms  
2. **Vent** unlocks steam-shaft shortcuts back to Brasswater  
3. **Resonance Burst** seals the crypt boss door  
4. Revisit Undercroft after Boost → secret chest (payload)

---

## Anti-bloat checklist

- [ ] No new currency/map markers this pass  
- [ ] Each ability: **one lock type + one combat use**  
- [ ] Soft sequence-break allowed for skilled players  
- [ ] Fast travel only after mid-game key (train already exists)  
- [ ] Grayscale silhouette test still applies to new rooms  

## Sources
`findings/F1.md`, `findings/F2.md` — Wikipedia Metroidvania / Super Metroid / SotN / Hollow Knight / Ori / Sequence breaking; metroid2002.com
