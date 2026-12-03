# EchoFragment — Clean Architecture Fase 01 · Desacoplar balance del arco
Fecha de intervención: 2026-12-03. Rama base: refactor/clean-architecture-phase-00-bow-rules.

## Alcance
**Separación de reglas puras y orquestación en escena**, sin modificar el balance de la 0.5.4.

### Cambios implementados
- Nuevo `BowAttackRules.gd` (RefCounted): parámetros de puñetazos, patada, costes de stamina y fórmulas de disparo, independiente de Player, SceneTree, UI y Sprite2D.
- `Player._attack_bow()` conserva selección del movimiento mediante `BowCombo.next_step()`; consulta los parámetros de ataque en `BowAttackRules.melee_data()` y `stamina_cost()` antes de ejecutar eventos y hitbox.
- `Player._queue_bow_shot()` pide daño, velocidad, retroceso, recuperación y demora de disparo a `BowAttackRules.shot_data()`, y mantiene efectos, proyectiles y eventos dentro de Player.
- La carga sigue calculándose por `BowCharge` y la penetración por `WeaponActionRules`.
- Test nuevo `tests/bow_attack_rules_test.gd` cubre valores de daño, costes, patada, disparo básico y disparo con todas las mejoras.
- Workflow GitHub CI ajustado para ejecutar los tests de Fase 01 en esta rama.

### Contrato de no regresión
- Puñetazos cercanos → patada con empuje → flechazo usando un solo botón.
- Sin enemigos cercanos: flecha inmediata; pulsación larga: flecha cargada.
- Stamina: puñetazo 5, patada 7, flecha 12, extra por carga 6 × charge.
- Contacto melee 0.13s; lock puñetazo 0.31s; patada 0.36s.
- Recuperación/disparo, daño, hitboxes, perks y penetración equivalentes a v0.5.4.
- Espada, báculo y dagas quedan intactos.

### Próximas fases
1. Verificar suite Godot 4.3 en commit final de esta rama y revisar fallos antes de merge.
2. Refactorizar `Player` por componentes, previa caracterización de armas adicionales.
3. Unificar un solo renderizador y modelo canónico del Portador bajo el equipo de animación, conservando el arte hasta nuevo piloto visual.
4. Perfil de memoria/FPS Android e inspección de animaciones en un dispositivo físico.

**Nota:** Es una migración modular real y pequeña, no una reescritura integral. No declara resueltos los problemas artísticos de la auditoría.
