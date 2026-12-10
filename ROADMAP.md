# Roadmap hasta la 1.0 · L2 La Zona Survivor

Filosofía (la misma del D2 Survivor): **poco y sólido antes que mucho a medias**. Cada versión deja el juego jugable
y se entrega como actualización directa desde el juego. Prioridad: **Survivor sólido con la cara de Lineage 2** →
**mundo y economía** → **clases y progresión** → **Olimpiada, Héroe y modo La Zona**.

Leyenda: ✅ hecho · 🔧 en curso · ❌ pendiente · ⛔ bloqueado por algo que falta.
Las reglas completas del juego están en `DISENO.md`.

## Reglas fijas de diseño

- **Base: Interlude.** High Five solo para lo que Interlude no tenga. Datos reales del datapack (L2J Mobius) y recursos del cliente.
- **Misiones de 30 minutos** que terminan en un **raid boss**, con dificultad progresiva (Normal, Difícil, Épico). La base es **Giran**.
- **Salir** = Scroll of Escape (3 s, se interrumpe al recibir daño). Conservas EXP, botín y adena; sin recompensa del raid si no terminaste.
- **Equipo por grado:** NG, D, C, B, A, S y **Infinity**. (El grado C lo añadí yo: sigue pendiente de tu decisión.)
- **Olimpiada semanal:** 20 raid bosses; superar **17 de 20 (85 %)** da el estado de **Héroe** esa semana (brillo, skills de Héroe, diadema y armas Infinity).
- **Skills curadas:** por clase, 4 activas, 1 ultimate, 2 o 3 buffs y 3 a 5 pasivas.
- **Fidelidad:** interfaz con texturas L2UI, iconos, sonidos, música y números del juego original.
- **Actualizador:** cada versión se baja desde Giran. Solo se pide una APK nueva si cambia el motor o los permisos.
  Regla técnica: en las actualizaciones no se añaden `class_name` nuevos (se usa `preload`).
- **Proyecto de fans**, gratuito, sin donativos ni ánimo de lucro, con la autorización de NCSoft.

## Estado

### 0.1 · Prueba gráfica ✅
- ✅ Modelos del cliente a sprites de 8 direcciones (UE Viewer, escena 3D, render por dirección).
- ✅ Human Fighter y Queen Ant con texturas y animaciones reales (espera, correr, ataque, muerte).

### 0.2 · Datos y mundo ✅
- ✅ Datapack de Interlude convertido a JSON: 89 clases, 9.208 ítems, 51 sets, 6.519 NPCs, 2.694 skills y 225 raids.
- ✅ Comprobado: las 11 armas Infinity y la diadema de Héroe están marcadas; Queen Ant nivel 40, Baium 75, Antharas, Valakas.
- ✅ Giran extraído: 1.936 objetos colocados, modelos 3D y texturas (98,6 % enlazadas).

### 0.3 · Primer corte jugable ✅
- ✅ Juego en Godot: guerrero, hordas, jefe Queen Ant con invocaciones, subida de nivel con 3 mejoras a elegir.
- ✅ Guardado automático, botón Salir, joystick táctil, zoom y pellizco.
- ✅ APK compilada por GitHub en cada cambio.

### 0.3.1 · Actualizador integrado ✅
- ✅ Paquetes de código y de sprites + manifiesto con huella SHA-256; descarga solo lo que cambió.
- ✅ Notas de la versión, "Actualizar ahora", "Cerrar el juego para aplicar".
- ✅ Aviso cuando hace falta una APK nueva; los paquetes viejos no pisan una APK más reciente.
- ✅ Permiso de internet corregido y errores de red visibles. **Probado en tu móvil.**

### 0.4 · Combate con buena sensación 🔧
- ✅ Números de daño; sonidos del cliente (golpes, subida de nivel); música con fundido (Giran, misión, jefe).
- ✅ Panel de Opciones: volúmenes, calidad Baja/Media/Alta, límite de FPS, mostrar FPS, números de daño.
- ✅ Ajuste automático de calidad si los FPS caen.
- ✅ Tajo en arco al atacar; cámara con 5 presets; misión de prueba más difícil.
- ❌ Prueba de rendimiento: 300 enemigos y medición de FPS en tu móvil
- ❌ Fase del jefe Queen Ant revisada de principio a fin
- ❌ Arma en la mano del guerrero (se engancha a la mano pero se ve mal; falta saber cómo se sujeta)
- **Listo cuando:** 30 FPS estables con 300 enemigos en tu móvil.

### 0.5 · Interfaz de Lineage 2 🔧
- ✅ Barras de vida y experiencia con las texturas originales (`ps_hpbar`, `ps_expbar`).
- ✅ Botones originales en Giran, Opciones y controles; barra de skills con iconos reales y espera visible.
- ✅ Menú de mejoras al subir de nivel con iconos de skills y botones originales; insignia de nivel; nombre y nivel del jefe sobre su barra
- ❌ Marcos de ventana originales (opciones, diálogos, confirmaciones)
- ❌ Barras de MP y CP, nivel en el marco, barra de objetivo con nombre y nivel
- ❌ Buffs con icono y temporizador
- ❌ Escala y movimiento de elementos del HUD para el móvil
- **Listo cuando:** una captura junto a una del juego original tiene el mismo estilo.

### 0.5.1 · HUD completo ❌
- ❌ Minimapa y radar con las texturas originales; marca del jefe
- ❌ Registro de sistema (EXP ganada, adena, drops, "Level up!") con mensajes originales
- ❌ Vibración al recibir daño o aparecer un jefe, modo daltónico y movimiento reducido (opciones del D2)
- ❌ Pantalla de carga y créditos con arte del cliente

### 0.6 · Giran en 3D 🔧
- ✅ Edificios y decorado (1.213 objetos del mapa 22_22 en un radio de 90 m, MultiMesh por celdas) con texturas reducidas
- ❌ Terreno real, agua y luces del mapa (hoy: suelo adoquinado plano)
- ✅ Paquete propio `giran.pck` (~30 MB) cargado por el actualizador; sin él, el menú de siempre
- ✅ Moverse por la ciudad (joystick/WASD), colisión con edificios, tocar NPCs (13 NPCs reales de Giran con su posición original) y ventana de diálogo
- ❌ Modelos propios de NPC (hoy usan el sprite del Fighter)
- **Listo cuando:** Giran se ve bien y se mueve fluida en tu móvil.

### 0.6.1 · NPCs y menús de la ciudad ❌
- ❌ Teletransportador, tienda, herrero, buffer, maestro de skills y clases, almacén, Olimpiada Manager
- ❌ Ventana de diálogo de NPC en estilo original
- ❌ Mapa del mundo con misiones desbloqueables

### 0.7 · Estructura de misión de 30 minutos ❌
- ❌ Oleadas de 0 a 10 min, minijefe a los 10 y 20, raid boss a los 25, furia de 25 a 30
- ❌ Dificultades Normal / Difícil / Épico
- ❌ Salir con el Scroll de verdad: conserva EXP, botín y adena; sin recompensa del raid
- ❌ Resultados de misión con la recompensa

### 0.7.1 · Zonas con terreno real ❌
- ❌ Terrenos 3D de las zonas (mapas 17_25, 18_21, 19_23) en lugar del suelo verde
- ❌ Árboles, rocas y detalles con carga ligera para móvil

### 0.7.2 · Misiones 1 y 2 completas ❌
- ❌ Misión 1: Isla Parlante / Ruins of Agony con raids básicos
- ❌ Misión 2: Ant Nest con Queen Ant y sus fases
- **Listo cuando:** dos misiones completas, jugables y repetibles.

### 0.8 · Botín y economía ❌
- ❌ Botín real del datapack, adena, inventario con casillas e iconos reales
- ❌ Tienda (compra y venta) y almacén

### 0.8.1 · Herrero y enchant ❌
- ❌ Enchant (+3 seguro, rotura, brillo del arma), cristales
- ❌ Ventana de equipo (muñeco con ranuras por grado)

### 0.8.2 · El equipo se ve en el héroe ❌
- ❌ Arma en la mano de cada tipo (espada, daga, bastón, arco…)
- ❌ Sets de armadura NG, D y C con sus modelos y bonos de set
- **Listo cuando:** el personaje cambia de aspecto al cambiar el equipo.

### 0.9 · Clases: Human Fighter ❌
- ❌ Línea completa: 1ª profesión (nivel 20) y 2ª (nivel 40)
- ❌ Skills curadas de cada clase, maestro de skills (SP y adena) y cambio de clase
- ❌ Sprites de cada clase con el mismo proceso

### 0.9.1 · Clases: Human Mystic ❌
- ❌ Línea completa 1ª y 2ª profesión, con sus hechizos y buffs
- ❌ Misma regla de skills y de sprites

### 0.9.2 · Más clases y balance ❌
- ❌ De 4 a 6 clases jugables con identidad propia y balance entre ellas

### 0.95 · Olimpiada semanal ❌
- ❌ Lista de 20 raids que rota cada semana y se adapta al nivel (mini-runs de 3 a 5 minutos)
- ❌ Seguimiento del progreso y recompensas, con la fecha del móvil

### 0.96 · Equipo B y A, misiones 3 y 4 ❌
- ❌ Equipo B y A con sus sets
- ❌ Misión 3 (Cruma Tower: Core y Orfen) y misión 4 (Devil's Isle: Zaken)

### 0.97 · Héroe y armas Infinity ❌
- ❌ Estado de Héroe al superar 17 de 20: brillo, skills de Héroe, diadema y las 11 armas Infinity
- ❌ Pantalla de resultados de la Olimpiada

### 0.98 · 3ª profesión, grado S y misiones 5 y 6 ❌
- ❌ 3ª profesión (nivel 76) y equipo grado S
- ❌ Misión 5 y 6: Baium, Antharas, Valakas y jefes de catacumbas

### 0.99 · Modo La Zona ❌
- ❌ Clase principal más 3 subclases acumulativas; pasivas con tope; zonas de caza por nivel (solo mecánicas, con nombre propio)
- ⛔ Necesito que me cuentes las reglas que quieres de ese servidor (ya tengo su carpeta `system`, pero la lógica está en el servidor)

### 1.0 · Pulido final ❌
- ❌ Pase de fidelidad (HUD, ventanas, textos, sonidos y efectos frente al original)
- ❌ Balance general, pruebas de rendimiento en varios móviles, textos y créditos
- **Listo cuando:** el juego se puede jugar de principio a fin sin huecos.

### 1.1 · PC y gráficos HD ❌
- ❌ Exportar a Windows con el mismo actualizador
- ❌ Calidad Ultra con mejora de texturas por IA; selector de calidad; teclado, ratón y mando

## Recursos
- ✅ Cliente de Interlude: modelos, animaciones, texturas, mapas, meshes, música, sonidos, interfaz (`L2UI`), iconos y `.dat` (ya se descifran).
- ✅ Datos: datapack de Interlude en JSON, con enlaces a modelos y texturas de NPCs y armas.
- ✅ Cliente de La Zona recibido (solo mecánicas; lo propio del servidor no se usa).
- ⛔ Pendiente tuyo: decidir el grado C; cómo funciona el modo La Zona; conseguir de NCSoft los archivos legibles (o la clave) de Lineage 2M y Lineage 2 Revolution, si quieres usarlos.

## Qué se deja fuera y por qué
- **Multijugador, tienda de pago, donativos:** es offline, gratuito y sin lucro.
- **Contenido propio de servidores privados** (trajes, armas y sistemas propios): fuera del permiso de NCSoft.
- **Recursos de Lineage 2M y Revolution:** permitidos según NCSoft, pero solo cuando haya archivos legibles o una clave entregada por ellos; no se extraen claves de los juegos.
- **Más razas, mascotas, transformaciones y asedios:** después de la 1.1.


## Nota: skills por clase
Los skills curados por clase salen de los oficiales de Interlude (datos de aCis: `classes/*.xml`, 2,654 skills) y se eligen por fama/utilidad. Lista completa (31 clases) en `SKILLS.md` y `data/curated_skills.json` (4 activos, 1 definitivo, 3 buffs, 4 pasivas); se ajusta con el veto del usuario.

- 0.4 (feedback): cada skill debe tener identidad de golpe (ritmo, peso, empuje, sonido, animación propia) en vez de disparar todo a la vez; primera pasada hecha, falta animación por skill y escalonado.

- 0.5: hecho maná (MP) con costo por skill, CP como escudo, buffs con icono y temporizador (Furia, Viento veloz), mejoras de maná/CP. Falta: marcos de ventana L2 y escala de HUD.

- 0.5 (hecho): minimapa, registro de combate, marcos de ventana, tamaño del HUD, prueba de rendimiento 300 enemigos (Opciones). 0.5 casi cerrada; falta animacion/sonido propio por skill.

- 0.5.1 (hecho): vibracion, modo daltonico (protan/deutan/tritan), reducir movimiento, creditos. 0.4: sonido propio por skill, dagas escalonadas, 4.o skill Golpe aturdidor (Stun Attack).

- 0.6 (ajuste): escala del personaje corregida (más pequeño frente a la ciudad), colisión por paredes reales (se puede entrar a la iglesia y otros edificios con puerta), techos que se ocultan al entrar. Pendiente: que el camino hacia un NPC rodee paredes (hoy va en línea recta).

- 0.6.2 (Giran interiores): materiales de doble cara, 43 puertas abiertas en colision (la pared se ve cerrada pero se puede cruzar), pendiente: huecos visuales de puerta, modelos de NPC, terreno/agua/luces.
