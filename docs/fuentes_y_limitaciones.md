# Fuentes y limitaciones

## Fuentes

Datos públicos del MINSA publicados en **REUNIS** (https://www.minsa.gob.pe/reunis/). Descargados de los tableros que permiten exportar a Excel o CSV. Fecha de corte de los datos de camas: **30/11/2026**.

## Lo que se pudo y no se pudo obtener

- Obtenido: histórico diario de camas, reporte de UCI (2024–2026) y ventiladores (2026).
- No obtenido: egresos, días de estancia y mortalidad hospitalaria. Los tableros de REUNIS que los contienen están hechos en Tableau sin opción de descarga. Por eso el tablero actual es un **monitor de capacidad**, no un cuadro de indicadores de gestión.
- `RENIPRESS_SUSALUD.xlsx` resultó ser solo una tabla resumen, no el listado de establecimientos. La dimensión de establecimientos se construyó con el histórico de camas, el reporte de UCI y el de ventiladores.

## Hallazgos y reglas de calidad (histórico de camas)

| Hallazgo | Tratamiento |
|---|---|
| `ZNC_CAMAS_HOSP_TOT` es idéntica a `CAMAS_HOSP_TOT` en todas las filas | Se usa una sola columna |
| En hospitalización, `total = ocupadas (con y sin oxígeno) + disponibles` en el 100 % de las filas | `hosp_ocup = hosp_tot − hosp_disp` |
| En UCI y emergencia esa identidad no se cumple de forma consistente | No se calcula ocupación diaria de UCI ni emergencia; para UCI se usan las columnas «ocupadas» del reporte anual |
| Las columnas `DISP` por grupo (adultos, pediátrica, neonatal) no suman el total | Se usan solo los totales |
| Código provisional `11111111` («MINSA», 2 filas) | Se excluye de `dw`; sigue en `stg` |
| 3 642 filas con 0 camas de hospitalización | Se marcan con `flag_sin_camas_hosp` |
| Valores atípicos (5 en hospitalización, 5 en emergencia, 0 en UCI) | Regla: valor mayor a 5 veces la mediana del establecimiento y exceso mayor a 50 camas; se anulan en `dw` y se marcan; el original queda en `stg` |
| Nombres e instituciones vacíos en algunas filas | Se completan por código de establecimiento |
| Cobertura diaria incompleta (unos 300–320 establecimientos reportan por mes) | Se documenta; no se imputa |
| Unos 50 establecimientos sin categoría ni provincia y unos 180 sin distrito | Esos datos solo vienen en UCI/ventiladores; quedan vacíos |
| Hoja de UCI con filas «Total general» y fórmulas rotas | Se descartan |
| Establecimientos con UCI: 103 (2024), 142 (2025), 150 (2026) | Refleja cobertura de reporte, no necesariamente más camas |

## Limitaciones del análisis

- La ocupación es sobre las camas **reportadas**; no equivale a la ocupación real del sistema.
- Los umbrales del semáforo (60 % y 75 %) son una propuesta del autor, no una norma técnica.
- Las medidas de UCI fijan el año 2026.
- Los establecimientos pequeños pueden mostrar porcentajes extremos con pocas camas.
- No hay datos a nivel de paciente.