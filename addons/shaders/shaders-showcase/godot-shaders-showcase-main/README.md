# Godot Shaders Showcase

Shaders and VFX for **Godot 4.7**, all written for the **Compatibility** renderer, so they also run in web builds.
Every shader is a standalone `.gdshader` with commented, exposed parameters: drop it on a `ShaderMaterial` and tweak it in the inspector.

Run the project to try every shader live: the panel on the right is generated from each shader's uniforms.

| Shader | Preview | Use cases |
|---|---|---|
| [Dissolve](shaders/2d/dissolve.gdshader) | ![dissolve](docs/dissolve.png) | Enemy death, breaking platforms, teleport, spawn |
| [Hit flash](shaders/2d/hit_flash.gdshader) | ![hit flash](docs/hit_flash.png) | Damage feedback (tween `flash_amount` 1 → 0 in ~0.1 s) |
| [Pulsing outline](shaders/2d/outline.gdshader) | ![outline](docs/outline.png) | Interactables, selection, power-ups |
| [Wind sway](shaders/2d/wind_sway.gdshader) | ![wind sway](docs/wind_sway.png) | Grass, plants, flags, hair; per-instance phase so a field doesn't move in sync |

## Used in my games
These shaders are integrated, with game feel, into my Godot projects (Resurge, Pool Parry and other jam games). Clips coming soon.

## Add a shader
1. Put the `.gdshader` in `shaders/2d/` or `shaders/3d/`.
2. Add one entry to `SHADERS` in `main.gd`. The controls are built from its uniforms.
3. Regenerate the previews: `godot --path . -- --capture`.

## Hire me
I make shaders, VFX, gameplay systems and playable prototypes in Godot 4 (GDScript and C#). Contact: GitHub [@UriiTogni](https://github.com/UriiTogni).

MIT license.
