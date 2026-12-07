# EchoFragment — Fase 03A: auditoría y separación del enrutamiento visual

Fecha: 2026-12-07. Base: `refactor/clean-architecture-phase-02-daggers-staff`. Motor: Godot 4.3.

## Problema investigado
`Player._update_visual()` combinaba tres decisiones distintas: seleccionar el renderizador (atlas articulado/pose canónica/proxy), escoger el estado de la animación (priorizando esquiva) y efectuar cambios sobre nodos, escala o equipo. Esto hacía difícil probar la selección por separado y dejaba riesgo de que diversos sistemas de arte convivan sin un contrato explícito.

## Primer segmento implementado
- `PortadorVisualPolicy.gd` es una clase `RefCounted` pura y sin nodos. Retorna:
  - `visible_layers()`: una y solo una fuente de sprites visible según arma y disponibilidad del rig.
  - `animation_frame()`: estado y progreso visual con prioridad de esquiva, sin mutar el controlador de animación.
  - `effective_bow_charge()`: recupera la última carga durante `bow_shot`.
- `Player._update_visual()` delega la selección a la política, manteniendo la integración de `PortadorPoseVisual`, `CanonicalProtagonistVisual` y `ProtagonistProxyVisual`.
- Se mantienen bob del cuerpo, escalado visual, movimiento, controles, daño y atlas originales.
- `tests/portador_visual_policy_test.gd` prueba rutas exclusivas, esquiva y carga, y `rig_player_bridge_test.gd` comprueba el fallback en Main.

## Límite y riesgos de la fase
**Esto NO resuelve aún el fallo artístico de dos Portadores.** La selección entre fuentes antiguas se mantiene, deliberadamente, hasta poder aprobar un modelo único con el equipo de arte. El atlas `BowApprovedFrames.gd` continúa reutilizando cuadros de movimiento para salto y esquiva, así que falta producir animaciones válidas.

La siguiente extracción debe introducir un adaptador de animaciones/renderer más claro, con un solo modelo aprobado por arma y pruebas visuales reproducibles. No se deben borrar fallbacks antes de comparar cada transición y escenario (incluidos errores por ausencia de archivos).

## Puertas de calidad
- Compilación Godot 4.3 headless.
- Pruebas de gameplay, visuales, renderer y capa pura exitosas.
- Sin modificaciones en `main`.
- Revisión del Portador lateral estilizado y piloto de secuencia puño–patada–flechazo antes de dar por cerradas EF-01/EF-02.
