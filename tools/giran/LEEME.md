# Giran (0.6)
1. `build_giran.py <giran_gltf> <actors_22_22.json> assets/giran <layout.json>`: meshes glTF sin primitivas vacías, texturas a 256 px (JPG; PNG con alpha recortado), layout compacto (1 UU = 0,01 m).
2. `npcs.py <aCis xml> <layout.json> assets/giran/layout.json`: NPCs reales de Giran y nivel del suelo.
3. Godot los importa en CI; `assets/giran/*` va solo en `giran.pck` (preset PackGiran), no en la APK ni en codigo.pck.
Pendiente: terreno real (TerrainInfo), agua, luces, modelos de NPC propios (hoy usan el sprite del Fighter).
