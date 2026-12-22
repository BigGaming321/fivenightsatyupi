# FIVE NIGHTS AT CIRIACO'S (v2)

Five Nights at Ciriaco's is a 2D first-person POV survival horror game inspired by the *Five Nights at Freddy's* (FNAF) franchise. Set inside a fictional version of the university campus after hours, you play as a student staying overnight on school premises who must survive five terrifying nights until 6:00 AM.

The university's antagonistic characters, modeled after campus staff and familiar figures, come to life at night—each with its own unique quirks and weaknesses. Use the interactive campus security camera map, office lights, limited power reserves, and two lockable office doors to hold out until morning. Survive all five nights to escape and win.

---

## Controls

| Action | Mouse | Keyboard |
| :--- | :--- | :--- |
| **Open / Switch Camera** | Click any room on the bottom-right **Map** | `Tab` (toggle), `A` / `D` or `←` / `→` (cycle) |
| **Close Camera** | Click the active room, **You**, or **Close Cam** | `Tab` |
| **Left Door** | Click **`<< Door`** | `Q` |
| **Right Door** | Click **`Door >>`** | `E` |
| **Office Lights** | Click **`Lights`** | `F` |
| **Troll Audio** | — | `0` |

---

## Campus Cameras

1. **Canteen** *(CAM 0)* — Approaches the **Left Door**
2. **Faculty / Office** *(CAM 1)* — Approaches the **Right Door**
3. **Library** *(CAM 2)*
4. **Oblation Square** *(CAM 3)*
5. **Hallway** *(CAM 4)*

---

## Antagonists & Mechanics

| Character | First Night | Approach | Move / Reaction | Special Mechanic & Counter |
| :--- | :--- | :--- | :--- | :--- |
| **Dean** | Night 1 | Left Door only | `10–17s` / `5.5s` | Close the **Left Door** when at the door. |
| **Student** | Night 2 | Right Door only | `9–15s` / `5.0s` | Close the **Right Door** when at the door. |
| **Librarian** | Night 2 | Left & Right Doors | `11–18s` / `5.5s` | Blinds cameras with static for `4s` on move; close the matching door. |
| **Janitor** | Night 3 | Left & Right Doors | `8–14s` / `5.5s` | Drains `5.5%` power on every move; close the matching door. |
| **Oble** | Night 4 | Left & Right Doors | `6.5–11s` / `4.0s` | Statue — freezes while you watch its current camera. |
| **Ryan** | Night 5 | Left & Right Doors | `4–6.5s` (`2.5–4s` off-cam) / `4.0s` | Stops when watched, **ignores closed doors** — turn on **Office Lights** to repel. |

---

## Power & Night Progression

- **Night Duration:** `60` real seconds per night (`12:00 AM` → `6:00 AM`).
- **Power Drain Rates:**
  - Office Lights: `1.2% / sec`
  - Cameras Open: `+2.0% / sec`
  - Closed Doors: `+1.1% / sec` per closed door
- **Power Outage:** At `0%` power, lights, cameras, and doors shut down, followed by a `4.5s` grace window before a blackout jumpscare.
- **Difficulty Scaling:** Animatronic movement intervals scale per night (`1.00x`, `0.90x`, `0.80x`, `0.68x`, `0.55x` across Nights 1–5), with a `6–30s` spawn delay and a `55%` despawn chance when blocked at a door.

---

## What's New in v2

- **Interactive Camera Map Overlay:** Added an on-screen campus map (`MapLayer` + `map_overlay.gd`) with clickable room hotspots, active-camera highlighting, and mouse close controls.
- **Gameplay & Engine Fixes:**
  - Fixed `CameraManager` loading `main.webp`, audio bus routing, and `ClassDB` bindings.
  - Aligned `Student` (Right door) and multi-door animatronic attack paths with the campus map.
  - Wired `Office Lights` to repel `Ryan` and prevented `light_overlay` from blocking clicks.
  - Wired `Janitor`'s `power_drained` signal, gated power/hotkeys on active nights, and reset `PowerUI` blackout state between nights.
  - Added blackout jumpscare sequence when power reaches `0%`.
  - Applied per-night speed multipliers, reused a single `spawn_timer` across nights, and removed missing `icon.svg` preloads and duplicate menu signal connections.
- **Balance Tuning:** Calibrated power drain rates, per-night speed multipliers, and animatronic move/reaction windows for a tense-but-fair progression curve across all 5 nights.

---

## Tech Stack & Building from Source

- **Engine:** Godot 4.7 (`Forward Plus`, `1920x1080`)
- **Logic:** C++ GDExtension (`godot-cpp` + SCons) + GDScript (`scenes/map_overlay.gd`)

```powershell
git submodule update --init --recursive
scons platform=windows target=template_debug -j8
```

---

## More Information

https://drive.google.com/drive/folders/1w9uBrOD6z2s2Z0ePRjUg9N8Iem5iG08b?usp=drive_link

## Developed by BSCS-1A Group E

- June Anthonie Abadia
- Alyanna Miñoza
- Kate Saguin
