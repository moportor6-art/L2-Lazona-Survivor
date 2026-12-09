# Ruta de versiones · Lineage II Survivors

Survivor para un jugador, gratuito y sin donativos. Recursos de Lineage 2 (Interlude como base) usados con autorización de NCSoft. Motor: Godot 4 en escena 3D (estilo 2.5D): mundo en 3D real y personajes y monstruos como sprites de 8 direcciones, con cámara ajustable. Android primero, PC en la 1.1. Diseño basado en el Lineage 2 original, con algunas comodidades típicas de servidores custom (buffer, maestro de clases, teletransportador).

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

## ✔ Terminado
### 0.1 · Prueba gráfica
- Pipeline: UE Viewer (PSK/PSA/TGA) → escena 3D → render en 8 direcciones. Human Fighter y Queen Ant con texturas y animaciones reales.
- **Formato de sprites validado**: el Fighter y la Queen Ant, convertidos con `l2_to_stage.py` y empaquetados con `pack.py` del repo D2, cargan y se animan en las 8 direcciones (probado en un motor Canvas). Pesan 0,7 MB (Fighter) y 3,4 MB (Queen Ant) en atlas WebP. En Godot se leerá el mismo atlas.
- Pendiente de afinar: encuadre del Fighter, arma en mano, cierre de la muerte de jefes.


---

# Hoja de ruta por versiones

## Cómo se trabaja (reglas fijas)
1. Cada versión tiene un **objetivo**, **entregables** y un **criterio de aceptación**: no se pasa a la siguiente sin cumplirlo.
2. Cada cambio que se sube a `main` **compila solo un APK** (Releases → "ultima"). Tú pruebas en el móvil y me dices qué falla.
3. Después de instalar el APK la primera vez, **el juego se actualiza solo** desde el menú de Giran (ver "Actualizador").
4. Todo el contenido son **datos** (JSON del datapack de Interlude + sprites generados): clase, monstruo o misión nueva = datos nuevos, no código nuevo.
5. Antes de cada versión se lista **qué falta** (recursos o decisiones) para que no haya sorpresas.

## Actualizador integrado (hecho en la 0.3)
Mismo esquema que el del D2 Survivor, adaptado a Godot:
- Cada compilación publica en Releases → "ultima": `lazona.apk`, `codigo.pck` (scripts, escenas, shaders, misiones), `sprites.pck` (atlas) y `manifest.json` (versión, notas, huella SHA-256 de cada paquete).
- En Giran el juego consulta el manifiesto, enseña las notas y el tamaño, pide permiso y **descarga solo los paquetes que cambiaron**, verificando su huella. Se aplican al volver a abrir el juego.
- Si una versión cambia la parte nativa (motor, permisos, ajustes de Android), el manifiesto sube `native` y el juego avisa de que hay que descargar la APK nueva.
- Reglas para que funcione: no añadir `class_name` nuevos en una actualización (usar `preload`), y subir `NATIVE` en `scripts/Boot.gd` solo cuando haga falta una APK nueva.
- Los datos del personaje (nivel, EXP, adena, misiones) viven en el móvil y no se tocan al actualizar.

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

## Estado
| Versión | Contenido | Estado |
|---|---|---|
| 0.1 | Prueba gráfica: modelos del cliente a sprites de 8 direcciones | Hecha |
| 0.2 | Extracción y datos: datapack de Interlude a JSON, mapas, modelos de Giran en glTF, texturas | Hecha en lo esencial (faltan terreno y arma en mano) |
| 0.3 | Primer corte jugable en Godot + APK automática + actualizador | **Hecha** |
| 0.4 a 1.1 | Ver abajo | Pendiente |

## 0.4 · Combate y sensaciones (siguiente)
Objetivo: que pelear se sienta bien y que el rendimiento en móvil sea medible.
- Arma en la mano del Fighter y sets de armadura NG a D (capas de sprite: cuerpo, arma, armadura).
- Tajo en arco y efectos de golpe con las texturas de efectos del cliente (sustituye los círculos provisionales).
- Números de daño, golpe crítico, sonidos de golpe y música de la zona (`music` y `sounds` del cliente).
- **HUD L2 v1**: barras HP/MP/EXP, barra de objetivo, barra de skills y números de daño con las texturas L2UI.
- Cámara con presets (Centrada, Suave, Adelantada, Cerca, Lejos, Inclinada).
- Opciones de gráficos y sonido del D2 (ver la sección correspondiente): volúmenes, calidad, ajuste automático.
- Medidor de FPS y de memoria; ajuste de la horda para mantener 300 o más enemigos fluidos.
- Balance de la demo (ahora es demasiado fácil).
- Criterio: 30 FPS estables con 300 enemigos en tu móvil y combate que te guste.
- Pruebas tuyas: FPS, joystick, tamaño de sprites, sonido.

## 0.5 · Giran en 3D y hub
Objetivo: que el menú sea la ciudad real, no una pantalla gris.
- Terreno de Giran (TerrainInfo del mapa 22_22), edificios ya ensamblados (los 1.936 objetos), luces y agua; carga por partes para móvil.
- Menú de Giran sobre la ciudad: NPCs tocables (teletransportador, tienda, herrero, buffer, maestro de skills y clases, almacén, Olympiad Manager), aunque algunos estén bloqueados.
- Mapa del mundo con misiones desbloqueables.
- **Menús L2UI**: ventana de diálogo de NPC, selección de personaje, pantalla de carga y marcos/botones originales en todos los menús.
- Paquete de Giran como paquete de actualización aparte (`giran.pck`), para no engordar la APK.
- Criterio: Giran se ve bien y fluida en el móvil.

## 0.6 · Misiones de 30 minutos
Objetivo: la estructura real de misión, definida por datos.
- Estructura: oleadas de 0 a 10 min, minijefe a los 10 y 20, raid boss a los 25, furia de 25 a 30.
- Terreno 3D real de cada zona (mapas 17_25, 18_21, 19_23) en lugar del suelo verde.
- Misión 1: Isla Parlante / Ruins of Agony con raids básicos. Misión 2: Ant Nest con Queen Ant (completa, con sus fases).
- Salir con Scroll of Escape, conservar EXP/loot/adena sin recompensa del raid, y repetir en Normal/Difícil/Épico.
- Criterio: una misión completa de 30 minutos, jugable y repetible.

## 0.7 · Economía y equipo NG, D y C
- Drops reales del datapack, adena, tienda, herrero, enchant (+3 seguro, rotura, brillo), inventario.
- Armas y armaduras por grado con modelos y sets con sus bonos.
- **Ventanas L2**: inventario, equipo (muñeco), tienda, herrero y enchant con iconos reales de ítems.
- Criterio: progresión de equipo funcional de nivel 1 a 40.

## 0.8 · Clases: 1ª y 2ª profesión
- Líneas Human Fighter y Human Mystic (de Lv 20 y Lv 40), con las skills curadas (4 activas, 1 ultimate, buffs, pasivas) asignadas a tipos de survivor.
- Maestro de skills (SP y adena) y cambio de clase.
- **Ventana de skills** con iconos y descripciones originales, buffs con temporizador, chat/registro de sistema.
- Sprites de cada clase por el mismo pipeline.
- Criterio: poder jugar 4 a 6 clases distintas con identidad propia.

## 0.9 · Olimpiada semanal, equipo B y A, misiones 3 y 4
- Lista semanal de raids que rota y se adapta al nivel (por defecto 20 jefes, mini-runs de 3 a 5 minutos).
- Misión 3 (Cruma Tower: Core y Orfen) y misión 4 (Devil's Isle: Zaken).
- Equipo B y A.
- Criterio: el ciclo semanal funciona con la fecha del dispositivo.

## 1.0 · Héroe, S y La Zona
- 3ª profesión (Lv 76) y equipo grado S.
- **Héroe**: superar el 85% de la lista semanal (17 de 20) da el estado durante la semana: brillo, skills de Héroe, diadema y las 11 armas Infinity.
- Misiones 5 y 6: Baium, Antharas, Valakas y jefes de catacumbas.
- **Modo clásico La Zona**: clase principal + 3 subclases acumulativas, pasivas con tope, 6 a 8 skills activas, zonas de caza por nivel. Solo mecánicas, con nombre e identidad propios; aquí se usan las reglas que tú conoces de ese servidor.
- Pase final de fidelidad: revisión de HUD, ventanas, textos, sonidos y efectos frente al original.
- Balance general y pruebas de rendimiento.
- Criterio: juego completo de principio a fin.

## 1.1 · PC y mejora de texturas
- Exportación a Windows desde el mismo proyecto.
- Upscaler de IA (Real-ESRGAN, `upscale.py` del repo D2) y selector de calidad SD/HD; paquete HD de sprites.
- Opciones de calidad, pantalla completa, teclado, ratón y mando. El actualizador también funciona en PC.

## Después de la 1.1
- Más razas y crónicas, mascotas, transformaciones, asedios y jefes épicos.
- Posible uso selectivo de recursos de la versión móvil, según el alcance del permiso.

## Recursos (estado)
- Cliente de Interlude recibido por completo (modelos, animaciones, texturas, mapas, meshes estáticos, `system`, música y sonidos). El cliente de La Zona se pedirá al final, solo la carpeta `system`.
- Datos: datapack de L2J Mobius Interlude, ya convertido a JSON en `data/gen`.
- Pendiente: los `.dat` del cliente están cifrados con otra clave; no bloquean nada (se enlazan monstruos e ítems con modelos por nombre).
- Pendiente: alcance del permiso de la versión móvil y cómo se entregarían esos archivos.
- Decisión: repo **público**; los sprites procesados van en el repo; los recursos en bruto del cliente no se suben.

## Siempre
- Créditos y aviso de uso con la autorización de NCSoft, en el juego y en el repo. Proyecto gratuito, sin donativos y sin ánimo de lucro.
- Lista de lo que falta tras cada versión.
