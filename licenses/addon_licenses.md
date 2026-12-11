# Addon Licenses — GODOT_UNIVERSAL_TOOLKIT
All installed addons verified per-folder. Every license below allows commercial game use.

| Addon | Category | License | Commercial | Notes |
|---|---|---|---|---|
| statecharts (derkork/godot-statecharts ⭐1641) | ai | MIT | ✅ | pure GDScript |
| beehave (bitbrain/beehave ⭐3348) | ai | MIT | ✅ | branch godot-4.x, pure GDScript |
| limboai v1.8.1 (limbonaut/limboai ⭐3179) | ai | MIT | ✅ | GDExtension + prebuilt Godot 4.7.2 editor + Android AAR |
| phantom-camera | camera | MIT | ✅ | pure GDScript |
| fps-controller (expressobits/character-controller ⭐440) | character_controllers | MIT | ✅ | |
| tps-controller (gdquest-demos ⭐1058) | character_controllers | MIT (code) + CC0 (demo art) | ✅ | dual license stated in repo |
| hitbox-hurtbox (CodingQuests) | combat | MIT | ✅ | tested on Godot 4.7.2 |
| debug-draw-3d v1.7.3 (⭐1094) | optimization | MIT | ✅ | GDExtension incl. android arm64/arm32 .so |
| easy-vehicle-physics (DAShoe1) | physics | MIT | ✅ | attribution file included in sources |
| jolt-kit (cytsts) | physics | MIT | ✅ | Godot 4.7 has Jolt built-in; kit just activates it |
| shaders-showcase (UriiTogni) | shaders | MIT | ✅ | written for Godot 4.7 Compatibility renderer |
| hterrain (Zylann) | terrain | MIT | ✅ | alternative to Terrain3D — enable ONE only |
| terrain3d v1.1.0 (TokisanGames ⭐) | terrain | MIT | ✅ | GDExtension |
| aseprite-wizard | tools | MIT | ✅ | branch godot_4 |
| godot-sqlite | tools/database | MIT | ✅ | GDExtension incl. android .so |
| dialogic 2 (dialogic-godot) | tools/dialogue | MIT | ✅ | |
| inventory-save-kit-lite | tools/inventory_save | MIT | ✅ | targets Godot 4.7.x explicitly |
| godot-save-system (CodingQuests) | tools/inventory_save | MIT | ✅ | tested on Godot 4.7.2 |
| quest-system (ShomyKohai) | tools/quests | MIT | ✅ | v2 for Godot 4.4+ |
| gdunit4 | tools/testing | MIT | ✅ | test framework |
| git-plugin v3.3.0 (godotengine) | tools | MIT | ✅ | |
| tiled-importer | tools | MIT | ✅ | branch godot-4 |
| godotsteam v4.24 templates g472 | tools/networking | MIT (code) + Steamworks SDK terms | ✅ in games | Steamworks SDK redistribution rules apply to SDK binaries; built for Godot 4.7.2 |
| anima | ui | MIT | ✅ | |
| reeboo-vfx (free sample) | vfx | MIT | ✅ | tested on 4.7.2 |

## Asset licenses (UNIVERSAL_GAME_ASSETS)
- Poly Haven: **CC0** (all textures/HDRI/models) — no attribution required.
- ambientCG: **CC0** — no attribution required.
- Kenney: **CC0** — no attribution required.
- Quaternius: **QAL v1.0** (free commercial in games; NO redistribution as standalone assets → keep out of public repos).
- Mixamo characters/animations: Adobe license (commercial OK in games, NO raw redistribution) → **manual download only**, documented in report.

## Full texts
Per-addon license texts live inside each addon folder; copies collected under licenses/.

## Phase-2 additions (2026-12-10)
| Addon | Source | License | Notes |
|---|---|---|---|
| proton_scatter | github.com/HungryProton/scatter (main) | MIT | World-building scatter tool; nested addons/ flattened |
| wigglebone | github.com/detomon/wigglebone (master) | MIT | Skeleton jiggle modifiers (SkeletonModifier3D) |
| cyclops_level_builder | github.com/blackears/cyclopsLevelBuilder (master) | MIT | CSG block level builder; nested godot/addons/cyclops_level_builder flattened |
Import test Godot 4.7.2: exit 0, 0 script/parse errors; 12 cosmetic SVG-icon .ctex errors (sandbox headless icon pipeline) + Blender-path warning (cosmetic).
