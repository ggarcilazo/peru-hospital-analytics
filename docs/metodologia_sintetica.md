# Metodología de la capa sintética (planificada)

**Estado: aún no implementada.** Este documento describe el plan.

## Objetivo

Los datos públicos descargados no incluyen egresos, estancia ni mortalidad. La capa `syn` simularía esos datos para poder construir indicadores de gestión (estancia promedio, giro de cama, mortalidad), siempre **etiquetados como simulados** (`es_sintetico = 1`).

## Idea de calibración

Los días-cama ocupados reales de cada establecimiento equivalen a los días de estancia de sus pacientes. Los egresos simulados se generarían de modo que:

`egresos ≈ días-cama ocupados ÷ estancia promedio`

Así los indicadores simulados heredan la forma de los datos reales (qué establecimientos están llenos y en qué meses).

## Reglas

- Se simula a nivel agregado (establecimiento × mes × servicio × capítulo CIE-10), no por paciente.
- Semilla fija para que sea reproducible.
- Los parámetros (estancia por servicio, distribución por capítulo CIE-10, mortalidad) se calibran con fuentes públicas citadas; no se fijan de memoria.
- Esquema separado (`syn`) y página del tablero con aviso visible de datos simulados.