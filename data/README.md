# Datos

Los archivos de datos **no se suben** a este repositorio (ver `.gitignore`). Se obtienen de los tableros de REUNIS–MINSA (https://www.minsa.gob.pe/reunis/) y se colocan en `data/raw/` con estos nombres:

| Archivo | Contenido | Uso |
|---|---|---|
| `DATA_CAMAS_HIST.csv` | Corte diario de camas (hospitalización, UCI, emergencia), 01/01/2026 a 30/11/2026. Separador `;`, fechas `dd/mm/aaaa` | Hecho diario de capacidad |
| `REPORTE_UCI.xlsx` | Camas UCI y ocupadas, hojas 2024, 2025 y 2026 | Hecho anual de UCI |
| `VENTILADORES.xlsx` | Ventiladores operativos y en uso, corte 2026 | Hecho de ventiladores |
| `CIE10_MINSA_OFICIAL.xlsx` | Catálogo CIE-10 | No usado todavía (capa sintética) |
| `RENIPRESS_SUSALUD.xlsx` | Tabla resumen de establecimientos por categoría | No usado (no es un listado) |
| `Reporte_camas_IPRESS.xlsx` | Foto de camas por IPRESS | No usado (redundante) |

Muchos tableros de REUNIS están hechos en Tableau y no permiten descarga; por eso solo estos archivos estaban disponibles. Las fechas y cifras corresponden al corte indicado y pueden cambiar si la fuente se actualiza.

`data/sample/` puede contener una muestra pequeña (1 o 2 días) para probar el pipeline.