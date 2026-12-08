# EchoFragment 0.5.5 — Modelo maestro del Portador (especificación de producción)
**Estado:** contrato técnico inicial / identidad artística PENDIENTE DE APROBACIÓN. No es un nuevo spritesheet ni corrige por sí solo el Portador “cute”.

## Identidad visual obligatoria
- **Silueta:** Portador esbelto, adulto y estilizado; NO proporciones chibi/cute.
- **Equipo:** armadura negra, bordes de oro antiguo, casco cerrado, capa carmesí. Armas y efectos son accesorios; no deben rediseñar el cuerpo.
- **Orientación:** perfil lateral de videojuego 2D, dirección contraria por reflejo/turnaround revisado, sin cambiar la identidad.
- **Consistencia:** mismos rasgos del casco, hombros, tronco, antebrazos, guantes, muslos, botas y longitud corporal en **reposo, desplazamiento, impactos y carga**.
- **Prohibido:** generar cada cuadro como un protagonista independiente y mezclar escalas o proporciones solo porque la paleta coincide.

## Fuentes actualmente existentes (no equivalencia anatómica certificada)
- `portador_pixel_v04/poses.webp`: 12 poses, celdas 362×362, escala 0.72 y pivotes específicos. Sirve como **referencia provisional** de pose y render del espadachín, no como modelo editable canónico.
- `portador_bow_v054/combo.png` y `charged.png`: 3×3 cuadros, 448×448/celda, renderer 0.62 con pivote aproximado (224, 400). Son atlas integrados de la 0.5.4, **NO aprobados como anatomía definitiva** tras observar las diferencias entre el Portador flaco y el cute.
- Las escalas 0.72 y 0.62 corresponden a **atlas con celdas distintas** y no representan una especificación única de altura corporal.
- `PortadorVisualPolicy` elige un renderer por vez, pero dentro del renderer de arco todavía alternan imágenes de dos hojas y poses diferentes. Las reglas de arquitectura no resuelven el dibujo.

## Entregables que deben aprobar Arte + Animación
1. **Turnaround maestro**: perfil derecho y espejo izquierdo, rostro/casco, torso, manos, brazos y piernas; capas/armas en elementos independientes si corresponde.
2. **Plantilla editable:** una misma anatomía y alturas medibles en píxeles, con articulaciones y máscaras coherentes; guardar fuente editable y exportación.
3. **Ficha por frame:** estado, tiempo de exposición, pivote de pies, huella de contacto, escala, evento de hit, notas de capa/arma.
4. **Piloto de arco:** primer impacto cercano (puñetazos), patada, flechazo; comprobar transiciones cuadro a cuadro antes de run, esquiva, salto y carga.
5. **Control dual:** prueba geométrica automatizada de atlas/metadata + revisión artística humana en video a 0.25× y 1×. Ningún algoritmo puede certificar por sí solo que se trata del mismo personaje.

## Guías iniciales para el export NUEVO (objetivo, no propiedades del arte actual)
- Cada hoja debe declarar `sheet_width`, `sheet_height`, `frame_width`, `frame_height`, `rows`, `columns`, `scale`, `foot_pivot`, `source_model_id` y cobertura de estados.
- Todos los cuadros grounded deben mantener una línea de suelo común y tamaño del cuerpo consistente; la posición del root físico jamás dependerá del arco dibujado.
- Separar **contacto del cuerpo** de estelas, flechas largas o brillo del arco cuando se calcule la silueta; exigir la misma proporción anatómica a 1× y en contexto.
- Un solo `source_model_id` aprobado para todas las armas. No cambiar atlas heredados hasta sustituirlos por exportaciones completas y validadas.

## Brechas detectadas del arco actual
- `run_forward`, salto y esquiva utilizan la misma pose `combo[1]`: falta un clip de locomoción real.
- `idle_ready` usa una imagen estática.
- `bow_punch` usa tres poses; `bow_kick` dos; `bow_shot` dos. Hay cuadros clave, no interpolación validada.
- `bow_draw` utiliza poses según porcentaje de tensión y cambia al atlas `charged`; no existe revisión de continuidad anatómica entre ambas hojas.
- **EF-01/EF-02/EF-03 permanecen abiertos** hasta aprobar nuevo modelo visual e inspección en un APK real.

## Criterio para dar la Fase 03B por cerrada
El contrato técnico y sus tests son solo el primer subpaso. La Fase 03B completa exige modelo editable aprobado, nuevas animaciones, captura en dispositivo, y comparativa contra el fallo visual reportado; registrar la aprobación del usuario antes de reemplazar sprites.
