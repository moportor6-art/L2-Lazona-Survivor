# Herramientas de mapas (0.2)
1. Descifrar el `.unr` con `tools/render/..` o `l2dec.py` (Ver111, XOR 0xAC).
2. `actors.py mapa.unr salida.json`: posiciones, rotación y escala de cada objeto 3D del mapa.
3. UE Viewer: `umodel -export -gltf -png <paquete>` de cada paquete de `staticmeshes` usado.
4. `link_textures.py <carpeta>`: enlaza las texturas con los materiales de los .gltf.
5. `prueba_giran.html`: ensambla la ciudad en three.js para comprobar posiciones (unidades: 1 UU = 0,01 m; yaw = -rot/65536*360°).
Pendiente: terreno (TerrainInfo), luces y agua.
