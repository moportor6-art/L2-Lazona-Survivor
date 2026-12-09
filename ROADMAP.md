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

## Principios de orden
1. Primero lo que puede salir mal: rendimiento en móvil, tamaño de sprites y el mundo 3D de Giran.
2. Todo por datos: JSON generado desde el datapack de Interlude (L2J Mobius). Clase, monstruo o misión nueva = datos nuevos.
3. Extracción automática: un script convierte cliente + datapack en el paquete del juego, repetible en cada versión.
4. Una clase, un mapa y un jefe completos antes de multiplicar contenido.

## Pendiente (en orden)
### 0.2 · Extracción, datos y piezas de arte (en curso)
- Convertidor del datapack de Interlude a JSON: clases, skills, ítems, NPCs, raids y drops (`tools/data`).
- Terreno de Giran (mapa 22_22) y meshes estáticos a glTF para Godot.
- Fighter con arma en mano y sets de armadura por grado, en 8 direcciones.
- Presupuesto de sprites medido (cuerpo y arma en capas).
- Criterio: Giran se ve en Godot y el Fighter sale con arma y armadura.

### 0.3 · Núcleo survivor (la prueba de fuego)
- Godot: hordas con MultiMesh, cámara ajustable (zoom, inclinación, presets), 1 clase, joystick, skills como armas, XP. Mapa de prueba con Queen Ant.
- Criterio: 300 o más enemigos fluidos en un móvil de gama media. Si no se logra, se ajusta el diseño antes de seguir.

### 0.4 · Hub de Giran, guardado y misiones
- Giran, mapa del mundo, misión de 30 minutos definida por datos, Scroll de salida, guardado y autoguardado.
- Criterio: ciclo completo Giran, misión, jefe, vuelta a Giran.

### 0.5 · Primeras misiones y primera APK
- Nivel 1 (Isla Parlante, Ruins of Agony) y Ant Nest con Queen Ant. APK por GitHub Actions, probada en móvil real.

### 0.6 · Economía y audio
- Drops, adena, tienda, herrero, enchant, equipo NG, D y C. Música y sonidos del cliente.

### 0.7 y 0.8 · Clases, 2ª profesión y misiones 3 y 4
- Líneas Fighter y Mystic (1ª y 2ª profesión), equipo B, Core, Orfen y Zaken. Cada clase nueva entra con la misma plantilla, solo datos y sprites.

### 0.9 · Olimpiada semanal y equipo A
- Lista rotativa de raids (por defecto 20, mini-runs de 3 a 5 minutos) adaptada al nivel; progreso semanal guardado.

### 1.0 · 3ª profesión, equipo S, Héroe con Infinity y modo La Zona
- 3ª profesión (Lv 76), equipo S, misiones 5 y 6. Héroe al superar el 85% de la lista semanal: brillo, skills, diadema y armas Infinity.
- Modo clásico offline La Zona: clase principal + 3 subclases, pasivas acumulables con tope, zonas de caza.
- Balance y pruebas de rendimiento.

### 1.1 · Versión PC y mejora de texturas
- Misma base exportada a Windows. Upscaler de IA (Real-ESRGAN, `upscale.py` del repo D2), selector SD/HD, paquete de sprites HD.
- Opciones de calidad, pantalla completa, interfaz escalable, teclado, ratón y mando.

## Después de la 1.1
- Más razas, más crónicas (personajes y skins) y más zonas.
- Mascotas, transformaciones, asedios y jefes épicos.
- Posible uso selectivo de recursos de la versión móvil de Lineage 2, según el alcance del permiso y cómo se obtengan los archivos.

## Recursos (estado)
- Cliente de Interlude recibido: `animations`, `textures`, `systextures`, `maps`, `staticmeshes`, `system`, `music` y `sounds`. No se versionan en el repo (carpeta `assets/`, ignorada).
- Datos: datapack de L2J Mobius Interlude (y High Five para lo que falte), extraído a JSON.
- Pendiente: los `.dat` del cliente están cifrados con una clave distinta a la de la herramienta anterior; solo se necesitan para enlazar NPCs e ítems con modelos e iconos (se resuelve por nombre mientras tanto).
- Pendiente: alcance del permiso sobre la versión móvil y cómo se obtendrían sus archivos.
- Pendiente: decidir si se mantiene el grado C.

## Siempre
- Créditos y aviso de uso con la autorización de NCSoft, en el juego y en el repo.
- Lista de lo que falta tras cada versión.
- Opción de agregarlo al launcher de ports.
