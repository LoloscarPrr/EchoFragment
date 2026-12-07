# EchoFragment — Auditoría progresiva Clean Architecture: Fase 02, dagas y báculo

**Referencia:** rama `refactor/clean-architecture-phase-02-sword`, Godot 4.3.  
**Objetivo:** separar reglas de daño, aguante, ventana de combo y tiempos sin cambiar comportamiento ni arte.

## Hallazgos
- Las dagas combinaban dentro de `Player.gd` ventana de cuatro golpes (0.38 s), modificadores por habilidades, desplazamiento, hitboxes y temporizadores de dos dagas arrojadizas.
- El báculo mezclaba fórmulas de proyectiles, coste, tiempo de recuperación, barrera de tres impactos y cooldown con efectos de la escena.
- Mezclar cálculo de balance con nodos Godot hace que cada modificación requiera conocer `Player` completo. La separación evita ese acoplamiento, no implica reemplazar `Node` por abstracciones artificiales.

## Cambios aplicados
- `DaggerAttackRules.gd` (`RefCounted`): `next_combo_step`, `melee_data`, `thrown_data` sin dependencias de escenas.
- `StaffAttackRules.gd` (`RefCounted`): `spell_data`, `barrier_data`.
- `Player.gd` sigue encargado de entradas, `_spend_stamina`, `AnimationController`, proyectiles, `hitbox`, `velocity`, tiempos de juego, señales y dibujo. Consume las reglas puras.
- `tests/daggers_staff_attack_rules_test.gd` comprueba valores originales y habilidades, con workflow Godot ampliado.

## Contrato de no regresión
| Área | Balance idéntico |
|---|---|
| Dagas combo | 4 golpes, 0.38 s, base 9 + (paso × 2) |
| Dagas precisión/ejecución | +4; remate cuarto +8 |
| Dagas aguante | 8 normal; 5 con ráfaga |
| Dagas velocidad/cuerpo a cuerpo | lock 0.14/0.10 s, alcance 46, retroceso 90 |
| Impulso | 35 o 68 con habilidad |
| Arrojadizas | 2 ranuras independientes; coste 8; recarga 3.60/3.05; daño 22/27; velocidad 760; retroceso 180 |
| Báculo hechizo | coste 20/14, daño 28/40, recuperación 0.62/0.50, retroceso 230/320 y eco adicional +10/+90/+80 |
| Báculo barrera | tres golpes, duración 2.8 s, coste 25/19, enfriamiento 9/7 s |

## QA y criterio de cierre
- Ejecutar editor headless + toda la suite previa + nuevo test.
- Sin cambios a `main`, firma, versión, inputs móviles, efectos ni hojas del Portador.
- El diseño de los dos Portadores (EF-01/EF-02), animaciones inconsistentes y enemigos geométricos siguen pendientes; CI verde no los resuelve.
- Próximo paso: controlador por componentes y eventos de animación en un PR separado y acompañado de captura en dispositivo.

**Resultado esperado:** cuatro armas con reglas de combate principales aisladas (arco, espada, dagas, báculo). Los controladores `Player` aún contienen efectos y coordinación, a separar gradualmente.
