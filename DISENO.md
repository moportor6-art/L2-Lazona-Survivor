# Diseño del juego (decisiones fijas)

Este documento reúne las reglas del juego. El orden de trabajo y el estado están en `ROADMAP.md`.

## 1. Flujo de juego: base en Giran, misiones y salida con pergamino
- **Base permanente: Giran.** Es la ciudad central del mundo: tiene puerto (con la Isla Parlante), está junto a Devil's Isle, Valle del Dragón y la guarida de Antharas, y su Olympiad Manager entra en la lista de ciudades principales. Aden queda como destino de fin de juego (Coliseo, castillo).
- **Hub de Giran** (pantalla de ciudad con NPCs, sin exploración libre): teletransportador (mapa del mundo), tienda, herrero (enchant), buffer, maestro de skills y de clases, almacén y Olympiad Manager.
- **Mapa del mundo**: desde Giran se elige el destino. Cada misión superada desbloquea la siguiente.
- **Botón Salir en cualquier momento**: el personaje lanza el **Scroll of Escape** (barra de lanzamiento de unos segundos, interrumpible si lo golpean) y vuelve a Giran.
- **Guardado**: se guarda en local el personaje (nivel, XP, SP, equipo, adena, inventario, subclases) y la misión desbloqueada. Además hay autoguardado de la partida en curso cada minuto, por si entra una llamada o se cierra la app.
- **Qué pasa al salir** (decidido): se conserva todo lo conseguido (XP, loot, adena), pero la misión no se completa y no da las recompensas del raid. Al volver a entrar se reinicia desde el minuto 0.

## 2. Misiones de 30 minutos con un raid como jefe final
Cada misión es un mapa de 30 minutos en una isla, zona o catacumba, que termina contra el raid boss propio de ese lugar.
- 00:00 a 10:00 · oleadas normales de los monstruos reales de la zona.
- 10:00 y 20:00 · minijefe (élite de la zona).
- 25:00 · aparece el raid boss con fases por porcentaje de vida e invocaciones.
- 25:00 a 30:00 · hay que matarlo; si se acaba el tiempo, "furia" (más enemigos y daño) en vez de terminar de golpe.
- Al ganar: drops reales del raid, XP, adena y desbloqueo de la siguiente misión. Se puede repetir en Normal, Difícil y Épico.

### Progresión
Jefes y niveles son una propuesta inicial; los datos definitivos se confirman en la 0.4. ✔ = modelo verificado en el cliente de Interlude.

| Nivel | Rango | Zona / isla | Jefe final (raid) |
|---|---|---|---|
| 1 | Lv 1 a 20 | Isla Parlante, Ruins of Agony y alrededores | Raids básicos de bajo nivel (por confirmar) |
| 2 | Lv 20 a 40 | Ant Nest (Gludio) | Queen Ant ✔ |
| 3 | Lv 40 a 60 | Cruma Tower y guaridas cercanas | Core y Orfen ✔ (Orfen) |
| 4 | Lv 60 a 75 | Devil's Isle (Giran) | Zaken ✔ |
| 5 | Lv 75 a 85 | Valle del Dragón y guarida de Baium | Baium ✔ y Antharas ✔ |
| 6 | Lv 80 en adelante | Catacumbas, Necrópolis y zonas de Seven Signs | Jefes de mazmorra y raids avanzados (Valakas, etc.) |

## 3. Armas y armaduras por grado, hasta Infinity
Grados del original, con el nivel al que se puede equipar cada uno:
- **NG**: Lv 1 a 19 · **D**: Lv 20+ · **C**: Lv 40+ · **B**: Lv 52+ · **A**: Lv 61+ · **S**: Lv 76+.
- Incluí C porque está entre D y B en el original. Si no lo quieres, se quita.
- **Armaduras**: sets completos por grado y por tipo (pesada, ligera, túnica), con sus bonos de set. Los modelos ya están en los paquetes de clase (el Fighter trae varios sets por pieza: torso, piernas, guantes, botas).
- **Armas**: espada, dos manos, lanza, arco, puños, dagas, bastón, etc., con modelo en la mano. Los modelos están en `LineageWeapons.ukx` y sus texturas ya están extraídas.
- **Enchant** (+3 seguro, rotura, brillo del arma).
- **Infinity (armas de Héroe, grado S)**: Infinity Blade, Cleaver, Axe, Rod, Crusher, Scepter, Stinger, Bow, Spear y demás tipos (lista exacta según los datos del cliente). Solo se pueden usar mientras se es Héroe, igual que en el original, y vienen con skills propias y el brillo del Héroe.
- Los sets y armas con sus nombres, stats y requisitos salen de los datos del juego, no a mano.

## 4. Skills y pasivas: curación
- Por clase: unas 4 skills activas, 1 ultimate, 2 o 3 buffs y las 3 a 5 pasivas que definen la clase, elegidas por popularidad en la comunidad y por la identidad de la clase.
- Cada skill se asigna a un tipo de survivor: proyectil, golpe en arco, área, aura, invocación, curación o buff. Cada pasiva se convierte en mejora acumulable.
- Con subclases acumulativas (La Zona) se suman las pasivas, con tope o rendimientos decrecientes.
- Las skills se enseñan pagando SP y adena, como en el original.

## 5. Principios técnicos
- **Interlude como base**; de High Five solo lo que no exista en Interlude.
- **Escena 2.5D en Godot 4**: terreno, árboles, edificios y ruinas como modelos 3D reales del cliente (con iluminación, sombras y niebla); personajes y monstruos como sprites de 8 direcciones renderizados desde sus modelos. Las hordas se dibujan con MultiMesh para que 300 o más enemigos corran fluidos; el brillo de Héroe y los efectos usan shaders.
- **Cámara ajustable**: acercar y alejar (zoom), cambiar la altura o inclinación dentro de un rango (aprox. 25° a 60°, donde los sprites se ven bien), giro opcional y presets con botón (Centrada, Suave, Adelantada, Cerca, Lejos, Inclinada). Los sprites se renderizan al doble de tamaño para que el zoom no los pixele.
- **Formato de sprites**: atlas WebP + JSON por entidad, 8 direcciones (0 = Sur, sentido horario), modos `nu` (quieto), `rn` (correr), `a1` (ataque), `dt` (muerte). El convertidor `l2_to_stage.py` y el empaquetador del repo D2 ya lo producen; en Godot se lee con un cargador sencillo.
- **Render maestro en alta resolución**, de donde salen el paquete ligero (móvil) y el HD (PC).
- **Presupuesto de sprites**: clases × armaduras × armas × 8 direcciones × animaciones crece muy rápido. Decisión por defecto: cuerpo y arma en capas separadas, y armaduras renderizadas por set. Se mide la memoria en un móvil real.
- **Un solo esquema de datos (JSON)**: clases, skills, monstruos, ítems, zonas, misiones, raids y sets. Contenido nuevo = datos nuevos.
- Jefes escalados en pantalla (2 a 3 veces el personaje).
- Cámara con inclinación fija y misma luz en todos los renders.
- Interfaz con el estilo original (texturas L2UI), controles táctiles (joystick y botones de skill), con ataque automático y skills a mano o automáticas según opción.
- Inspirado en La Zona solo en mecánicas, con nombre e identidad propios.


## Fidelidad al Lineage 2 (transversal, todas las versiones)
Objetivo: que se sienta Lineage 2 en todo, no solo en los modelos. Se usan los datos y recursos del cliente de Interlude (y High Five solo donde falte algo).

**Sistema (datos reales del datapack)**
- Stats, fórmulas de daño, críticos, velocidades de ataque y lanzamiento, rangos, cooldowns y consumo de MP tal como en el juego, adaptados al ritmo survivor.
- Skills con nombre, icono, descripción, nivel y efecto originales; buffs, debuffs y pasivas con su duración y apilado.
- Monstruos, raids, drops, equipo, sets, grados y enchant desde los XML. Niveles, EXP y SP con la tabla original.
- Clases y árbol de profesiones como en Interlude; sistema de skills (maestro, SP, adena) y de enchant con sus reglas.

**Gráficos y audio**
- Modelos, animaciones, texturas, efectos de skills, iluminación y mapas del cliente.
- Música por zona, sonidos de golpe, de skills, de NPCs y de interfaz del cliente.

**Interfaz, HUD y menús (L2UI)**
- Texturas originales de `L2UI` / `L2UI_CH3` (marcos, botones, barras, ventanas, iconos de skills e ítems, cursores).
- HUD: barras HP/MP/CP y EXP estilo L2, barra de objetivo con nombre y nivel, barra de skills, buffs con iconos y temporizador, minimapa y ping de jefe.
- Ventanas: inventario con casillas e iconos, equipo (muñeco con ranuras por grado), skills, estado del personaje, mapa del mundo, tienda, herrero y enchant, maestro de clases, Olimpiada, misiones.
- Chat/registro de sistema con mensajes originales (EXP ganada, adena, drops, "Level up!").
- Estilo de Giran: NPCs con diálogo en ventana HTML clásica, nombres flotantes y títulos.
- Adaptación táctil: botones grandes, joystick, atajos de skills, opción de ocultar o mover elementos del HUD, escala de interfaz.
- Pantallas: selección de clase, creación de personaje, carga con arte del cliente, logos y créditos.

**Cómo se verifica**
- Cada versión incluye capturas comparadas con el juego original (HUD, ventanas, efectos).
- Lista de diferencias "intencionales" (por ser survivor) frente a "pendientes".

## Opciones de gráficos y sonido (portadas del D2 Survivor)
Se copia el esquema del D2 (`gfx.js`, `d2audio.js`, `d2music.js`, `haptics.js`, `d2camera.js`, `storage.js`) adaptado a Godot, con la interfaz en estilo L2UI. Se guardan en el móvil y no se pierden al actualizar.

**Gráficos** (menú en Giran y en pausa)
- Calidad: Baja / Media / Alta / Ultra / Personalizada (misma idea del D2: Alta = sprites originales, Ultra = sprites mejorados con IA, que llega con la 1.1).
- Resolución de render 50 / 75 / 100 % / Nativa; límite de FPS 30 / 60 / 90 / 120 / sin límite; mostrar FPS.
- Sombras, luz, radio de luz, árboles y vegetación, partículas, cadáveres, números de daño, temblor de pantalla, destello de crítico, filtro suave o nítido.
- **Ajuste automático**: si los FPS caen varios segundos, baja la calidad un escalón y lo avisa.
- Presets que se aplican de golpe y se pueden afinar a mano.

**Sonido**
- Volumen general, de efectos y de música, silenciar y música activada o no, persistentes.
- Efectos con variantes al azar y limitador por evento para que cientos de bajas no saturen el audio; precarga perezosa.
- Música por zona con fundido cruzado entre pistas (Giran, cada mapa, raid boss), como el D2.
- Música y sonidos originales del cliente de Interlude.

**Controles y accesibilidad**
- Escala de botones táctiles (0,8 / 1 / 1,2), joystick y botones movibles.
- Vibración con patrones (daño, jefe, subida de nivel, derrota); la opción se oculta si el móvil no la tiene.
- Modo daltónico, movimiento reducido, idioma (español primero) y dificultad.
- Cámara: zoom cerca / normal / lejos, adelantada o centrada, seguimiento suave o rígido.
- Reiniciar ajustes a los valores de fábrica.

**Orden de implementación**
- 0.4: volúmenes, FPS y mostrar FPS, calidad Baja/Media/Alta, ajuste automático, números de daño, cámara.
- 0.5: panel de opciones completo en L2UI, música por zona con fundido, escala del HUD.
- 0.6: efectos de sonido por evento con limitador, vibración, accesibilidad.
- 1.1: calidad Ultra (IA), resolución y límite de FPS de PC, remapeo de teclas y mando.
