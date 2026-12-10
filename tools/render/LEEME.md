# Pipeline de sprites (prueba 0.1)
1. UE Viewer: `umodel -path=<cliente> -game=l2 -export -out=<salida> <paquete.ukx> [objeto]` (mallas .psk, animaciones .psa, texturas .tga).
2. `python3 build_scene.py --parts <.psk...> --psa <.psa> --anims <secuencias> --texdirs <carpeta tga> --out <escena>`
3. Servir la carpeta con `python3 -m http.server 8765` y `node render.js /<escena> <salida> <anims> 256 35 <half> <cy> 0,45,90,135,180,225,270,315 all`
Nota: el alfa de las texturas de ropa es mapa especular, no transparencia (solo el pelo y la cara usan alfa).

4. `python3 l2_to_stage.py --renders <out> --scene <escena>/scene.json --out stage --kind chars|monsters --tok <id> --name <nombre> --map nu=<Wait> rn=<Run> a1=<Atk> dt=<Death> --half <h> --cy <c> --height_px <alto>` y luego `python3 D2/tools/d2/pack.py stage assets/d2sd 85 chars,monsters` (atlas WebP + sprite.json para el motor).

## .dat del cliente
`tools/l2dat.py <entrada.dat> <salida.bin>` descifra los `.dat` (cabecera Lineage2Ver413). Esquema y clave del proyecto abierto https://github.com/acmi/L2crypt (licencia MIT).
