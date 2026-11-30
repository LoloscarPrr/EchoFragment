# EchoFragment — Auditoría integral 01 · Reorganización profesional
**Fecha:** 2026-11-30  
**Motor / plataforma:** Godot 4.3, GDScript, Android horizontal  
**Referencia revisada:** `feature/bow-single-button-approved-frames-v054` (commit `6704e54c21251a394e2aa1599ed4d6b58687675d`)  
**Naturaleza:** auditoría de código y recursos + revisión de resultados observados en video; no equivale a prueba visual ni rendimiento instrumentado en hardware.  
**Estado:** borrador de producción, sin cambios a lógica jugable ni `main`.

## 1. Resumen ejecutivo
**Diagnóstico:** prototipo jugable con mecánicas reales y comprobaciones automáticas, pero sin una fuente artística canónica ni flujo formal de animación, QA visual y versión estable. Se produce divergencia de silueta/tamaño entre hojas del Portador, animaciones inconexas y enemigos con calidad visual inferior al protagonista. Los tests actuales son especialmente útiles para scripts, escenas y reglas, no prueban la **continuidad artística**.

**Decisión:** congelar la incorporación de nuevas armas/mecánicas mientras se cierra un **piloto de animación único del arco** con estándares verificables de arte, movimiento e integración.

## 2. Hallazgos técnicos y evidencias

| ID | Severidad | Hallazgo | Evidencia verificable | Consecuencia / acción |
|---|---|---|---|---|
| EF-01 | P0 | El Portador usa múltiples representaciones | `Player.gd`: `proxy_visual`, `canonical_visual`, `articulated_visual`; `PortadorPoseVisual.gd`: atlas 12 poses, shader que oculta espada, `WeaponArtOverlay` y `BowApprovedFrames`. | Apariencia, tamaño y proporciones distintas entre armas. Definir y exportar **un solo modelo visual oficial** y reducir los otros a archivos de referencia / pruebas. |
| EF-02 | P0 | Dos atlas del arco no garantizan un solo cuerpo | `combo.png` y `charged.png`: 3×3, 448px/celda. Renderer fija ART_SCALE=0.62, pivote fijo (224,400) y cambia atlas por estado. | Un pivote estable **no** corrige diferencias dibujadas de anatomía, tamaño, casco o armadura. Rehacer cuadros desde modelo maestro con controles de proporción. |
| EF-03 | P0 | Incompletitud de locomoción del arco | `BowApprovedFrames.gd`: `run_forward`, saltos y esquiva muestran todos el índice 1. `idle_ready` solo muestra el 0. | Personaje rígido o congelado en movimiento y transición brusca. Agregar bucles específicos por acción. |
| EF-04 | P1 | La secuencia de golpes no tiene un contrato único de animación/impactos | `Player.gd`: `_attack_bow`, `_queue_bow_melee`, `_queue_bow_shot`; `CharacterAnimationController.gd` cuenta ticks; `BowApprovedFrames.gd` selecciona imágenes por progreso. | Eventos de contacto pueden no coincidir visualmente con puños, patada o liberación. Definir *startup/active/recovery* y frame de contacto por ataque con eventos explícitos. |
| EF-05 | P1 | Entrada del arco es contextual y depende de la duración | `Player.gd` BOW_HOLD_THRESHOLD = 0.25; distancias y combo se resuelven con `_bow_target_in_melee_range`. Test `bow_single_button_test.gd` invoca métodos y modifica estado directamente. | Riesgo de taps cortos vs largos y acumulación de entradas en Android; falta test end-to-end con eventos táctiles a 30/60 FPS. |
| EF-06 | P1 | Enemigos e incluso el jefe usan geometría provisional | `Enemy.gd` y `FragmentedKnight.gd` tienen `Polygon2D`; `EnemyVisualDetail.gd` dibuja polígonos, rectángulos y líneas. | Contraste visual extremo frente al personaje aprobado. Producir spritesheets y animaciones por arquetipo. |
| EF-07 | P1 | Repetición evidente del escenario | `RuinasDelEcoBackdrop.gd` repite 3 veces una sola ilustración y refleja horizontalmente el tile intermedio. | Se duplica la luna/silueta; separar en capas de parallax y módulos con geometría no simétrica. |
| EF-08 | P1 | Acoplamiento del controlador principal | `Player.gd` incluye movimiento, colisiones, armas, combate, tiempos, progresión, arte y daño; ~790 líneas. `VirtualControls.gd` >300 líneas. | Riesgo de regresiones al añadir armas, sprites y UX. Refactorizar por interfaces, progresivamente y sin reescribir todo. |
| EF-09 | P1 | QA visual automatizado insuficiente | `weapon_visual_integration_test.gd` comprueba clases, flags, iconos y visibilidad; no compara imágenes renderizadas, escala de huesos ni posición de pies. | Las pruebas pueden quedar verdes aunque se vean dos portadores distintos. Incorporar captura automática por estado, revisión visual y pruebas de continuidad. |
| EF-10 | P1 | Versionado e integración de ramas deficientes | Comparación `main...`rama v054: 157 commits adelante / 0 detrás; múltiples ramas de rigs/prototipos y workflows históricos. | Difícil saber qué build es referencia. Designar baseline/tag inmutable y merge selectivo con pruebas, nunca un reemplazo de arte sobre rama antigua. |
| EF-11 | P2 | Documentación de habilidades desactualizada | `SkillCatalog.gd`: habilidad `bow_sweep` todavía menciona golpe de flecha en mano, aunque ahora el combo empieza con puñetazos. | Incongruencia entre diseño aprobado y texto del juego. Actualizar vocabulario y requisitos. |
| EF-12 | P2 | El export actual es debug, no certificación de publicación | `android-playtest.yml` exporta `--export-debug`, versionCode 54; solo arm64. | Sirve como playtest, no certifica entrega final, rendimiento o instalación en otros dispositivos. |

**Hechos verificados:** existencia de recursos, métodos, estados, tests, rama y resultados CI.  
**Observaciones visuales reportadas:** dos siluetas del Portador (una esbelta, otra cute), enemigos geométricos, escenario repetido y combo poco legible. Requieren validación con capturas etiquetadas por momento.  
**No medido aún:** FPS, memoria, tiempos de carga, latencia táctil, consumo de batería, glitches concretos por dispositivo, accesibilidad. No asignar números ficticios.

## 3. Nuevo equipo profesional por roles (simulado, no personas contratadas)
El usuario conserva dirección creativa y aprobación final; los roles siguientes son funciones de revisión y producción especializadas que el asistente puede ayudar a coordinar.

| Cargo / área | Responsabilidad | Entregable y criterio de aprobación |
|---|---|---|
| Director creativo / Game Director | Traducir visión y documento maestro en objetivos jugables; arbitrar decisiones | *Game Vision*, pilares, alcance del vertical slice y aprobación del usuario |
| Productor / Technical Producer | Hitos, backlog, dependencias, calendario y cambios | Tablero de tareas P0/P1/P2; ningún asset entra sin revisión |
| Director de arte 2D | Consistencia estética, color, silueta, escala, proporción | Biblia visual canónica del Portador, enemigos y escenarios |
| Character Designer / Pixel Artist | Turnaround, anatomía, indumentaria, armadura y props | Modelo maestro único y hojas de referencia |
| Animador senior 2D | Key poses, breakdowns, arcos de movimiento, timing, *smears* | Loops específicos con frames únicos, sin cambio de anatomía |
| Technical Animator / Rigger Godot | Pivot, root, atlas, AnimationPlayer/AnimatedSprite2D, eventos de contacto | Contrato de animación reutilizable por arma y test de alineación |
| Combat Designer | Combos, telegraphs, cancel windows, alcance y recuperación | Frame data y prototipo completo del botón único |
| Gameplay Programmer Godot | Estados, entrada táctil, enemigos, proyectiles y colisiones | Código desacoplado y tests de regresión de ataques |
| Level / Environment Artist | Módulos, parallax, profundidad, iluminación y legibilidad | Ruinas sin repetición evidente ni errores de colisión |
| UI/UX Designer móvil | Ergonomía, minimapa/controles, contraste, tamaños táctiles | Prototipo en landscape, pruebas multitouch y capturas en hardware |
| Audio Director / Sound Designer | SFX coherentes de impactos, pasos y proyectiles; música original | Plan de audio y mezcla por escena, sin pistas de terceros sin licencia |
| Performance / Android Engineer | FPS, memoria GPU, tamaños de texturas, arranque, firmado | Perfil de dispositivo con presupuesto de render y APK instalable |
| QA Lead / Test Automation | Pruebas por sistema, visuales, screenshots, regresiones, crashes | Matriz PASS/FAIL, videos reproducibles, build candidate antes de publicar |
| Narrative Designer | Prólogo Espada Carmesí, pérdida de poderes, progresión | Beat sheet, escenas de onboarding, continuidad del personaje |

## 4. Reglas obligatorias de producción de animación
1. **Fuente única del modelo:** un turnaround en perfil (y contraperfil validado) con proporciones fijas de casco, cabeza, torso, brazos, piernas, arco y capa; no regenerar un protagonista nuevo por frame.
2. **Identidad por píxeles:** dimensiones y puntos anatómicos dentro de tolerancias aprobadas (ver guías de referencia); fijar altura corporal en píxeles y usar escala uniforme.
3. **Pivot estable:** punto de apoyo en los pies para todas las poses grounded; pivotes específicos cuando salta, preservando la raíz física.
4. **Registro por frame:** nombre, duración (ms/ticks), pose, pivote, hit event, hitstop, cancel y efectos. No confundir nueve ilustraciones con nueve *interpolaciones* correctas.
5. **Secuencias aprobadas:** idle → correr → punch1/punch2 → kick → shot → hold/draw/release → dodge → jump/land → hurt/death. Una secuencia aceptada antes de producir la siguiente.
6. **Inspección contextual:** se revisa cada frame solo, a 100 % y dentro del juego, comparando *onion-skin* y video a 0.25× / 1×.
7. **No provisional:** retirar overlays dibujados mediante `draw_line/draw_polygon` del protagonista cuando exista asset ilustrado aprobado; mantener fallback técnico solo detrás de flag de debug.

## 5. Orden de intervención (producción secuencial)

**Sprint 0 — Auditoría y baseline.**
- Congelar código/arte v0.5.4 actual con SHA y compilación de referencia.
- Capturar estados reales en Android: idle, run, punch, kick, shot, charge, jump, dodge; medir FPS.
- Establecer checklists de arte y QA con bloqueos P0/P1.

**Sprint 1 — Biblia del Portador.**
- Elegir cuerpo esbelto como **única** referencia visual, no versión cute.
- Aprobar una pose lateral y un *turnaround* (altura, proporción, casco, articulaciones, botas y capa); fijar plantilla técnica para sprites.

**Sprint 2 — Piloto de animación de arco.**
- Trabajar solo **idle 6 frames + puñetazos 8 + patada 8 + flechazo 8** (conteos objetivo, ajustables con animador).
- Crear *contact sheets* y pruebas de silueta/consistencia; solo después producir run, charge, jump y dodge.
- Empezar por una secuencia de 8 frames correcta, **no** 90 recortes sin continuidad.

**Sprint 3 — Integración y combate.**
- Migrar las poses con atlas canónico y eventos de animación; sincronizar hitboxes con frames de contacto.
- Verificar un botón cerca/lejos/hold en 30/60 FPS con multitouch y enemigos múltiples.
- Eliminar doble render y alternancia a cuerpo antiguo.

**Sprint 4 — Enemigos y ruinas.**
- Crear biblias visuales y animaciones del saqueador, centinela y jefe.
- Separar fondo en capas; evitar duplicaciones de luna y reflejos obvios; controlar cámara.

**Sprint 5 — Calidad / vertical slice.**
- Pruebas de regresión de escena, screenshot diffs revisados, Android real, colisiones, latencia y estabilidad.
- Preparar una versión candidata solo si pasa arte, animación, gameplay y técnica.

## 6. Condiciones de aceptación antes de otra APK
- [ ] Un solo Portador físicamente reconocible en **todos los frames**; proporciones y equipo invariables.
- [ ] Ninguna pose recortada; pies pegados al suelo y escala homogénea.
- [ ] Puñetazos, patada y flechazo son reconocibles a velocidad de juego y tienen contacto sincronizado.
- [ ] Una sola acción de arco, manteniendo carga y multitouch con movimiento/salto.
- [ ] Enemigos y escenario de prueba consistentes con estilo, o se marcan explícitamente como temporales.
- [ ] Pruebas automáticas y inspección visual humana aprobadas.
- [ ] APK contiene assets reales aprobados; versión y firma compatibles; FPS/ram medidos en móvil.

## 7. Decisiones solicitadas al director creativo
- Referencia elegida: **Portador estilizado/esbelto**, armadura negra con detalles dorados, capa carmesí, fantasía oscura y pixel art fino. El personaje *cute* queda rechazado.
- Orden de combate aceptado: **puñetazos → patada con alejamiento → flechazo** en un botón, disparo directo a distancia, pulsación larga cargada.
- Mantener congeladas otras armas y features hasta el piloto de arco estable.

## 8. Riesgos y mitigación
- **AI / generación de frames independientes:** deriva de identidad. Mitigar con modelo maestro editable, poses controladas y revisión por frame.
- **Hojas grandes:** desperdicio de memoria GPU y recortes inesperados. Mitigar con optimización de atlas y perfil Android.
- **Art/physics drift:** hitbox no coincide con contacto. Mitigar con eventos de animación y replays visuales.
- **Branch sprawl:** retrocesos de arte al mezclar ramas antiguas. Mitigar con baseline, PRs pequeños, CI y etiquetado.
- **Falsa aprobación por CI verde:** scripts ejecutan, pero el arte puede estar incorrecto. Mitigar con QA visual y pruebas en teléfono.

## 9. Resultado de auditoría 01
**La 0.5.4 es un prototipo funcional, no un vertical slice con arte final.** La siguiente versión debe centrarse en consistencia del Portador y piloto de animación del arco, no en cantidad de imágenes ni en nuevos sistemas.

**Seguimiento:** cualquier mejora se documentará con ID EF-xx, responsable, evidencia antes/después, pruebas y veredicto. No hay profesionales humanos convocados; esta es la estructura de responsabilidades para coordinar la producción.
