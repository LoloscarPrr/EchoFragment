# EchoFragment — Revisión visual del Portador maestro · Concepto 01
Fecha: 2026-12-10. Rama base: `feature/portador-art-contract-v055`.

## Entregables visuales de esta ronda
Se produjeron **dos láminas conceptuales** en la conversación del proyecto:
1. **Estudio lateral de cinco poses:** reposo, acometida cercana con flecha en mano, patada, tensado y lanzamiento. Silueta negra/dorada, capa roja, casco cerrado. También muestra paleta y guía esquemática de proporciones.
2. **Tablero de producción ilustrado:** turnaround orientativo y tiras de reposo (6), carrera (10), combo de puñetazos (8), patada (8), flechazo (8), disparo directo (8), cargado (12), salto (10) y esquiva (10). **Los rótulos y recuentos describen objetivos de diseño; no son cuadros exportables ni validados como animación**.

Estos conceptos son **candidatos**, no reemplazos aprobados de `combo.png`, `charged.png` ni de las doce poses de la espada. El modelo definitivo requiere aprobación del director creativo.

## Auditoría inmediata de los conceptos
- Identidad candidata: Portador **esbelto**, armadura carbón con líneas de oro antiguo y capa roja; silueta más larga y menos cute.
- **Inconsistencia de la lámina 1:** el gesto cercano muestra una flecha extendida en mano, cuando el comportamiento aprobado de la v0.5.4 es **puñetazos → patada → flechazo**. Es una referencia de acción, no una pose de ataque final aceptada.
- La lámina 2 es un **panel de presentación** que contiene tipografía, fondo opaco, recuadros y figuras de distintas escalas de presentación. **No debe recortarse y colocarse directamente en un SpriteFrames/atlas**.
- Un examen visual preliminar de una lámina no comprueba continuidad cuadro a cuadro. La cara frontal, vista trasera, perfil y animaciones deben ser derivaciones verificables de **un mismo dibujo fuente**.
- El casco, proporciones de hombros, cintura, botas, tamaño de cabeza, capa y longitud del arco necesitan hojas editables separadas antes de renderizar animación.
- Los cuadros de carrera y ataques deben tener root/pivote comparable a la escala del juego, sin dobles brazos, desaparición del arco ni cambios de altura.

## Decisión técnica
**No integrar directamente estas imágenes en la APK.** Son material de revisión artística y referencias para producir una plantilla editable sin alterar el combate que ya pasa CI. De forma explícita, el manifest actual `ART_CONTRACT_V055.json` mantiene `status=legacy_reference_not_art_approved`, `source_model_id=UNASSIGNED` y `art_review_required=true`.

## Pipeline aprobado para producir sprites reales
1. Crear y aprobar la silueta **neutral de perfil** y su turnaround, con proporciones fijadas, misma armadura y casco.
2. Separar capas editables cuando corresponda: tronco, pelvis, brazos/manos por ambas caras, piernas/botas, cabeza/casco, capa, arco y flecha.
3. Fijar escala de personaje en coordenadas del juego y línea única de pies; un perfil no puede crecer o encogerse entre frames. Publicar ficha de pivotes y puntos de contacto.
4. Exportar **solo ocho cuadros del primer combo** con poses de anticipación, puñetazo, impacto, seguimiento, retorno; revisar la transición al inicio de patada. No fabricar por separado un personaje por frame.
5. QA de director de arte (identidad), animador (movimiento), programador Godot (eventos/timing), QA Android (video en teléfono).
6. Solo después ampliar a patada, flechazo, carrera, carga, salto y esquiva; finalmente reemplazar los assets heredados en un PR específico con un APK de prueba.

## Criterios de aprobación del primer piloto
- [ ] No se transforma entre “flaco” y “cute” por cambiar de arma/estado.
- [ ] No se altera casco, armadura, proporciones o longitud de piernas.
- [ ] Primer contacto de combo representa **puñetazo**, no flecha usada como arma de corto alcance.
- [ ] Los cuadros fuente tienen fondo transparente y dimensiones uniformes, no texto ni recuadros.
- [ ] Pivot del cuerpo y contacto de pies consistentes.
- [ ] Animación fluida a 1× y 0.25×; validación en escena con hitbox sincronizada.
- [ ] Aprobación visual del usuario documentada.

## Estado
Conceptos visuales: **creados**. Identidad oficial: **no aprobada**. Sprites exportables: **no preparados**. Integración Godot: **sin cambios**. EF-01/EF-02/EF-03 siguen abiertos.
