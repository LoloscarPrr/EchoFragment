# EchoFragment — Clean Architecture Fase 02 · Primer módulo de arma

**Inicio:** 2026-12-03. **Rama:** `refactor/clean-architecture-phase-02-sword`. **Base:** `refactor/clean-architecture-phase-01-bow-balancing`.

## Diagnóstico
`Player.gd` implementaba directamente toda la progresión del combo de espada, daño, retroceso, alcance, duración de bloqueo y ángulos de animación, junto con el movimiento y otras armas. Eso acopla reglas de combate con un `CharacterBody2D` y dificulta pruebas aisladas.

## Trabajo aplicado
- **Dominio:** `SwordAttackRules.gd` contiene `next_combo_step()` y `attack_data()`. No requiere escena, nodo, renderizado ni entrada táctil.
- **Coordinación:** `Player._attack_sword()` consulta esa clase y conserva las acciones de `animation_controller`, `hitbox`, señales, visual y tween, con las mismas fórmulas y números anteriores.
- **QA:** `tests/sword_attack_rules_test.gd` cubre golpes 1–3, reinicio y modificaciones de habilidades. Se añadió al workflow GitHub Actions sin eliminar los tests existentes.
- **Otras armas:** arco, dagas y báculo sin cambios en este paso. Este es el **primer segmento** de Fase 02, no se considera terminada la separación completa de los cuatro controladores.

## Balance preservado
- Combo: 3 pasos, ventana 0.55 segundos; reinicia al salir de ella.
- Daño base: 18, 22, 34; golpe 3 con réplica 46.
- Knockback base: 215, 250, 285; mejorado por `sword_stagger` y réplica.
- Alcance: 58, 64, 72.
- Lock: 0.24, 0.28, 0.40 segundos.
- Sin alterar los ángulos de la espada, hitboxes, sonido, progreso ni arte.

## Puertas de salida
1. Godot 4.3 valida proyecto y tests sin errores.
2. Test aislado `SwordAttackRules` y tests anteriores verdes.
3. No modifica `main`, ni merge antes de revisión.
4. Próximo segmento: decisiones puras de dagas y báculo, seguido de separación de estados por componentes sin reescribir todo `Player.gd`.
5. **EF-01 y EF-02 (dos Portadores incompatibles) continúan abiertos**, pendientes de revisión del director de arte y del animador técnico.

Esta fase crea arquitectura progresiva orientada a reglas puras y adaptación en Godot, no una Clean Architecture rígida de empresa.
