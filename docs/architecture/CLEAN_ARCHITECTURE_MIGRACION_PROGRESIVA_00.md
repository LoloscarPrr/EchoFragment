# EchoFragment — Auditoría de arquitectura y migración progresiva · Fase 00
Fecha: 2026-11-30. Baseline: 0.5.4, `6704e54c21251a394e2aa1599ed4d6b58687675d`.
Área: diseño de software + animaciones + QA. Estado: primera extracción aplicada en rama experimental.

## Decisión arquitectónica (ADR-001)
**Usar Clean Architecture pragmática, centrada en reglas de juego puras**, junto con componentes, escenas, recursos y señales de Godot; **no** crear una capa de repositorios o interfaces por cada clase. La dependencia fundamental será:
- Dominio / reglas (`RefCounted` o `Resource` sin `SceneTree`): decisión de combo, fórmulas de daño, progresión.
- Aplicación / coordinación (controladores de personaje y arma): aplicación de entradas a decisiones y eventos de juego.
- Adaptadores Godot (escenas, `CharacterBody2D`, `Hitbox`, UI, `Sprite2D`, efectos): efectos y representación.
- Plataforma (Android, recursos, persistencia y exportación): aislada cuando haya una necesidad real.

**Nunca** se permite que los spritesheets o la UI determinen el daño o la secuencia de ataques. El combate debe emitir estados/eventos que el animador consume, conservando una referencia única del Portador.

## Resultado de inspección
- `Player.gd` reúne ~793 líneas: locomoción, bloqueo, habilidades, selección de arma, ataques, animaciones, hurt/death. Prioridad P1.
- `BowCombo.gd` y `BowCharge.gd` ya eran **reglas puras**; pero `Player.gd` duplicaba `BowCombo.next_step` mediante condiciones propias. Riesgo de divergencia.
- `BowApprovedFrames.gd` asigna mismo sprite al movimiento, salto y esquiva; es una brecha de **calidad de animación**, no de reglas de combate.
- `PortadorPoseVisual.gd` mantiene visuales tradicionales y atlas nuevos con fallback, lo que dificulta asegurar identidad visual.
- `Enemy.gd` y jefe tienen IA/combate y visuales geométricos provisionales.
- Los tests actuales verifican estados y recursos, pero no identidad, consistencia de pixeles, frame-to-hit o experiencia real en dispositivos.
- La rama de trabajo anterior estaba 157 commits por delante de `main` al revisar la auditoría inicial: no mezclar ramas ni sustituir `main` directamente.
- La exportación Android y las pruebas Godot de baseline v0.5.4 fueron exitosas; **esto no certifica calidad artística ni FPS**.

## Cambio mínimo aplicado — EF-08.1
`Player._attack_bow()` ahora **obtiene una sola decisión** de `BowCombo.next_step(current_step, now, deadline, close_target)`; mantiene en `Player` los efectos de:
- coste de aguante;
- estado de animación (`bow_punch`, `bow_kick`, `bow_shot`);
- daño, hitbox y tiempo de golpe;
- proyectil y retroceso.

La tabla de decisión se conserva:

| Contexto | Decisión |
|---|---|
| No combo, enemigo cerca | PUNCH_COMBO |
| No combo, lejos | DIRECT_SHOT |
| Combo vigente después de puños | PUSH_KICK (aunque se aleje) |
| Combo vigente después de patada | FINISHER_SHOT |
| Combo vencido | Se vuelve a evaluar proximidad |

No se alteraron sprites, escenas, hitboxes, tiempos, stamina, inputs ni otras armas.

## Plan con puertas de calidad
### Fase 00 (actual): caracterización y reglas
- [x] Auditoría inicial y listado de riesgos EF-01 a EF-12.
- [x] Separar la **decisión** contextual de arco de los efectos en escena.
- [x] Agregar pruebas directas puras para frontera del deadline, distancias, y carga.
- [ ] CI de rama y regresiones completas verificadas sobre el último commit.
- [ ] Capturas base de estados de arco en Android, especialmente visuales no consistentes.

### Fase 01: reglas del combate
- Extraer `BowAttackRules` si aparecen más estados; evitar interfaz superflua.
- Extraer parámetros de daño, coste y duración por arma a datos `Resource` inmutables o estructuras simples, conservando balance.
- Contratos de eventos de impacto/cancelación; pruebas aisladas y por escena.

### Fase 02: controlador por arma
- Descomponer `Player.gd` paso a paso: `WeaponController` y módulos de espada, arco, dagas y báculo. Mantener `Player` como orquestador y punto de entrada estable.
- Pruebas de arma equipada, inventario, escudo, aguante y progresión antes/después.

### Fase 03: animaciones y arte — P0 visual
- Aprobar diseño maestro esbelto. Nada de producir frames independientes sin plantilla.
- `CharacterAnimationController` publica estado/progreso/eventos; adaptador de sprite unificado lo representa.
- Reducir fallback/proxy/rig histórico después de verificación de equivalencia; nunca eliminar recursos necesarios antes de pruebas.
- Tests de frames con pivote consistente, altura, escala y clips por animación; revisión de video por diseñador/animador.

### Fase 04: enemigos, escenas, Android
- Separar IA/vida/ataques/render de enemigos y jefe; mejorar arte sin afectar colisión.
- Revisar parallax y repetición de la luna.
- Instrumentar FPS/memoria/latencia táctil en Android landscape y pruebas multitouch.

### Fase 05: release / vertical slice
- Pruebas integradas + QA visual + regresión móvil + APK debug para playtest + release firmado según política elegida.
- Mergear solo PRs pequeños y aprobados. `main` no cambia sin validación.

## Equipo responsable por revisión
- Arquitecto Godot: dependencias y modularización.
- Gameplay/Combat Designer: tabla de decisión y balance.
- Senior Animator/Technical Animator: frame data, eventos de golpes y pose única.
- QA Engineer: pruebas unitarias, de escena y capturas de regresión.
- Android Engineer: test en dispositivo y export.
- Director creativo: aprobación visual final.

Estos son roles de trabajo coordinados por el asistente, no contratación de profesionales humanos.

## Restricciones de aceptación de cambios
1. Mantener el comportamiento de v0.5.4, especialmente un botón (cerca/lejos/mantener), multitouch, patada grupal, cambio de armas y runas.
2. Scripts de dominio ejecutables headless, sin escenas ni nodos.
3. Compilación Godot 4.3 sin errores y suite existente verde.
4. Ninguna afirmación de animación terminada sin prueba visual real.
5. Progreso auditable por commit y PR independiente.

**Próxima decisión técnica:** si el CI del cambio mínimo pasa, avanzar a la extracción de tablas de ataques del arco. No pasar aún a una reescritura de `Player.gd`.
