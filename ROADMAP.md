# Hoja de ruta · L2 La Zona Survivor

**Cómo leerla:** cada versión es una actualización que llega a tu móvil desde el juego (botón de Giran). Una versión termina cuando cumple su **"Listo cuando"**, no antes.
Estados: ✅ hecho · 🔧 en curso · ⬜ pendiente · ⛔ bloqueado por algo que necesito de ti.
Las reglas del juego (misiones, equipo, skills, Héroe) están en `DISENO.md`.

## Vista rápida

| Versión | Meta | Lo que notas al jugar | Estado |
|---|---|---|---|
| 0.1 a 0.3 | Base técnica | Juego jugable en APK con actualizador | ✅ |
| **0.4** | Combate con buena sensación | Daño, sonido, tajo, opciones, cámara, rendimiento medido | 🔧 casi |
| 0.5 | Interfaz de Lineage 2 | HUD y menús con el aspecto original | 🔧 empezada (`L2UI` recibido) |
| 0.6 | Giran en 3D | La ciudad real como menú | ⬜ |
| 0.7 | Misiones de 30 minutos | Zonas 3D reales, jefes, salir con pergamino | ⬜ |
| 0.8 | Economía y equipo | Tienda, herrero, enchant, armas y armaduras NG a C | ⬜ |
| 0.9 | Clases | 1ª y 2ª profesión, skills y cambio de clase | ⬜ |
| 0.95 | Olimpiada | Lista semanal de raids, equipo B y A, misiones 3 y 4 | ⬜ |
| **1.0** | Juego completo | 3ª profesión, Héroe, grado S, modo La Zona | ⬜ |
| 1.1 | PC y gráficos HD | Windows, mejora de texturas con IA | ⬜ |

## Cómo llega cada actualización
1. Yo subo el cambio al repo y GitHub compila solo (unos 4 minutos).
2. En Giran, el juego avisa "Nueva versión", tú tocas **Actualizar ahora**, luego **Cerrar el juego para aplicar** y lo abres de nuevo.
3. Solo cuando cambia el motor o los permisos de Android hay que instalar una APK nueva. En ese caso el juego te lo dice. Tu progreso se conserva siempre.

---

## ✅ 0.1 a 0.3 · Base técnica (hechas)
- ✅ Modelos del cliente convertidos a sprites de 8 direcciones (Fighter, Queen Ant, hormigas).
- ✅ Datos del juego: 89 clases, 9.208 ítems, 6.519 monstruos, 2.694 skills y 225 raids pasados del datapack de Interlude a JSON.
- ✅ Giran extraído: 1.936 objetos colocados y modelos 3D con texturas.
- ✅ Juego en Godot: Fighter, hordas, jefe Queen Ant, subida de nivel con 3 mejoras, guardado, Salir con pergamino.
- ✅ APK compilada por GitHub y **actualizador funcionando** (probado en tu móvil).

## 🔧 0.4 · Combate con buena sensación
**Meta:** que pelear se sienta bien y sepamos cuántos enemigos aguanta tu móvil.
- ✅ Números de daño flotantes
- ✅ Efectos de sonido y música del cliente, con fundido entre pistas
- ✅ Panel de Opciones: volúmenes, calidad Baja/Media/Alta, límite de FPS, mostrar FPS
- ✅ Ajuste automático de calidad si los FPS caen
- ✅ Tajo en arco al atacar
- ✅ Cámara con 5 presets (Normal, Cerca, Lejos, Inclinada, Cenital)
- ✅ Misión de prueba más difícil (primer balance)
- ✅ HUD provisional con marco dorado y vida en número
- 🔧 **Prueba de rendimiento**: modo que genera 300 enemigos y mide FPS en tu móvil
- 🔧 Fase del jefe Queen Ant revisada de principio a fin
- ⬜ Arma en la mano del guerrero (se engancha a la mano pero se ve mal; falta resolver cómo se sujeta)
- **Listo cuando:** 30 FPS estables con 300 enemigos en tu móvil y el combate te gusta.
- **Necesito de ti:** los FPS que marca en la misión con calidad Alta, cómo se siente el joystick y si los sprites se ven del tamaño correcto.

## 🔧 0.5 · Interfaz de Lineage 2
**Meta:** que se vea como la interfaz del juego original.
- ✅ Barras de vida y experiencia con las texturas originales (`ps_hpbar`, `ps_expbar`)
- ⬜ HUD con texturas L2UI: resto (CP/MP,  barra de objetivo, barra de skills, buffs con temporizador, minimapa
- ✅ Botones con las texturas originales (menú, opciones y HUD) y barra de skills con los iconos reales y espera visible
- ⬜ Menús y ventanas con marcos originales: opciones, diálogo de NPC, selección de personaje, carga, créditos
- ⬜ Iconos reales de skills e ítems (ya extraídos)
- ⬜ Botones táctiles: escala, mover y ocultar elementos
- ⬜ Vibración, modo daltónico, movimiento reducido (opciones tomadas del D2)
- **Listo cuando:** una captura del juego junto a una del original tienen el mismo estilo.
- **Recibido:** `L2UI.utx` y `L2UI_CH3.utx` (unas 1.800 texturas de interfaz, ya extraídas).
- **Recibido también:** `Icon.utx` con 4.003 iconos (880 de skills y más de 1.700 de ítems), enlazados por nombre con los datos del datapack.

## ⬜ 0.6 · Giran en 3D
**Meta:** que el menú sea la ciudad, no una pantalla gris.
- ⬜ Terreno, edificios (los 1.936 objetos), luces y agua de Giran
- ⬜ Carga por partes para que corra en móvil; paquete propio `giran.pck` para no engordar la APK
- ⬜ NPCs que se tocan: teletransportador, tienda, herrero, buffer, maestro de clases y skills, almacén, Olimpiada (algunos bloqueados al inicio)
- ⬜ Mapa del mundo con misiones desbloqueables
- **Listo cuando:** Giran se ve bien y se mueve fluida en tu móvil.

## ⬜ 0.7 · Misiones de 30 minutos
**Meta:** la estructura final de una misión, definida por datos.
- ⬜ Estructura: oleadas de 0 a 10 min, minijefe a los 10 y 20, raid boss a los 25, furia de 25 a 30
- ⬜ Terreno 3D real por zona en lugar del suelo verde
- ⬜ Misión 1: Isla Parlante / Ruins of Agony. Misión 2: Ant Nest con Queen Ant completa
- ⬜ Salir con Scroll of Escape (conserva EXP, botín y adena; sin recompensa del raid)
- ⬜ Dificultades Normal / Difícil / Épico
- **Listo cuando:** una misión completa de 30 minutos, jugable y repetible.

## ⬜ 0.8 · Economía y equipo
**Meta:** que tenga sentido recoger botín y mejorar el equipo.
- ⬜ Botín real del datapack, adena, inventario
- ⬜ Tienda, herrero y enchant (+3 seguro, rotura, brillo)
- ⬜ Armas y armaduras por grado NG, D y C con sus modelos y bonos de set
- ⬜ Ventanas de inventario y equipo con iconos reales
- ⬜ **Arma en la mano** de todas las clases (se resuelve aquí si no antes)
- **Listo cuando:** progresión de equipo funcional del nivel 1 al 40.
- **Decisión pendiente tuya:** si se queda el grado C (lo añadí yo; no estaba en tu idea original).

## ⬜ 0.9 · Clases
**Meta:** varias clases con identidad propia.
- ⬜ Líneas Human Fighter y Human Mystic: 1ª profesión (nivel 20) y 2ª (nivel 40)
- ⬜ Skills curadas por clase: 4 activas, 1 ultimate, 2 o 3 buffs y 3 a 5 pasivas
- ⬜ Maestro de skills (SP y adena) y cambio de clase
- ⬜ Sprites de cada clase con el mismo proceso
- **Listo cuando:** se pueden jugar de 4 a 6 clases distintas.

## ⬜ 0.95 · Olimpiada y mundo ampliado
**Meta:** el ciclo semanal.
- ⬜ Lista semanal de 20 raids que rota y se adapta al nivel (mini-misiones de 3 a 5 minutos)
- ⬜ Equipo B y A
- ⬜ Misión 3 (Cruma Tower: Core y Orfen) y misión 4 (Devil's Isle: Zaken)
- **Listo cuando:** el ciclo semanal funciona con la fecha del móvil.

## ⬜ 1.0 · Juego completo
**Meta:** de principio a fin, con Héroe y el modo La Zona.
- ⬜ 3ª profesión (nivel 76) y equipo grado S
- ⬜ **Héroe**: superar 17 de las 20 raids semanales da el estado durante la semana (brillo, skills de Héroe, diadema y armas Infinity)
- ⬜ Misiones 5 y 6: Baium, Antharas, Valakas y jefes de catacumbas
- ⬜ **Modo La Zona**: clase principal más 3 subclases acumulativas y zonas de caza por nivel (solo mecánicas, con nombre propio)
- ⬜ Pase final de fidelidad y balance general
- **Listo cuando:** se puede jugar todo sin huecos y con buen rendimiento.
- **Necesito de ti:** la carpeta `system` del cliente de La Zona, al empezar esta versión.

## ⬜ 1.1 · PC y gráficos HD
- ⬜ Exportar a Windows desde el mismo proyecto, con actualizador
- ⬜ Mejora de texturas con IA y selector de calidad Ultra
- ⬜ Teclado, ratón y mando; pantalla completa; remapeo de teclas

---

## Lo que necesito de ti, por orden de urgencia
| Qué | Para | Cuándo |
|---|---|---|
| FPS y sensaciones en tu móvil (calidad Alta) | 0.4 | Ahora |
| Decidir si hay grado C | 0.8 | Antes de la 0.8 |
| Alcance del permiso de la versión móvil y cómo conseguir esos archivos | Opcional | Cuando quieras |
| Carpeta `system` del cliente de La Zona | 1.0 | Al llegar a la 1.0 |

## Problemas técnicos conocidos
- ✅ Los `.dat` del cliente ya se descifran (herramienta `tools/l2dat.py`, clave del proyecto abierto acmi/L2crypt). Ya enlazados los modelos y texturas de los 6.519 NPCs y de 543 armas (`data/gen/models_link.json`); iconos de skills por número y de ítems por nombre. Falta: orientación del arma en la mano.
- 163 modelos de Giran de otros paquetes aún sin extraer (0.6).
- El arma en la mano necesita encontrar cómo el cliente orienta y sujeta cada arma (0.4 a 0.8).

## Reglas
- Proyecto de fans, gratuito, sin donativos y sin ánimo de lucro, con la autorización de NCSoft. Créditos en el juego y en el repo.
- El repo es público; los recursos en bruto del cliente no se suben (solo los sprites ya procesados).
