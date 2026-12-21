# Cross-Platform & Gamepad — Aether

## Platforms (Godot 4.7)
| Target | Export | Notes |
|--------|--------|-------|
| **Windows** | `.exe` | Current dev (Steam Godot) |
| **Linux** | `.x86_64` | Official templates |
| **macOS** | `.app` | Official templates |
| **Android / iOS** | APK/IPA | Touch = virtual stick later |
| **Web (HTML5)** | WASM | Audio latency higher |
| **PlayStation / Xbox / Switch** | Console SDKs | Need licensed export templates |

Same code base. Only export presets change.

## Gamepad map (runtime `gamepad_map.gd`)

| Action | DualShock / DualSense | Xbox |
|--------|----------------------|------|
| Move | Left stick | Left stick |
| Light | **Square** (X) | X |
| Heavy | **Triangle** (Y) | Y |
| Dash | **Circle** (B) | B |
| Interact | **Cross** (A) | A |
| Parry | **R1** | RB |
| Burst | **L1** | LB |
| Potion | **R3** (stick click) | RS |
| Ally / Wisp | **L3** | LS |
| Skills / Pause | **Options** | Start |

Triggers reserved for future aim / special.

## Already cross-platform
- InputMap actions (not raw keys)
- `user://` save paths
- GL Compatibility renderer
- No Windows-only APIs in gameplay code

## Not done yet
- Touch virtual stick (mobile)
- Steam Input glyphs
- Console export templates
- Gamepad UI navigation (`ui_accept` / focus)

## Test
Connect DualSense → Steam → run Aether → stick moves, Square light, Circle dash.
