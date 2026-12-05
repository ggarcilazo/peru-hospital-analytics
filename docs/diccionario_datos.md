# Diccionario de datos (esquema `dw`)

Esquema estrella. Claves: `fecha_key` (aaaammdd) y `codigo` (código RENIPRESS del establecimiento).

## dw.dim_fecha
| Columna | Descripción |
|---|---|
| fecha_key | Clave aaaammdd |
| fecha | Fecha (tabla de fechas del modelo) |
| anio, mes, trimestre | Atributos de calendario |
| nombre_mes | Nombre del mes; se ordena por `mes` |
| dia_semana, nombre_dia | 1 = lunes |
| semana_iso | Semana ISO |

## dw.dim_establecimiento
| Columna | Descripción |
|---|---|
| codigo | Código del establecimiento (clave) |
| nombre | Nombre |
| institucion | Institución (MINSA, ESSALUD, Gobierno Regional, Privado, etc.) |
| region_disa | Región o DISA del histórico de camas |
| categoria, provincia, distrito | Solo disponibles si el establecimiento figura en UCI o ventiladores |

## dw.fact_capacidad_diaria (establecimiento × día)
| Columna | Descripción |
|---|---|
| hosp_tot | Camas de hospitalización (ocupadas + disponibles) |
| hosp_disp | Camas disponibles |
| hosp_ocup | `hosp_tot − hosp_disp` |
| uci_tot, uci_disp | Camas UCI totales y disponibles |
| emer_tot, emer_disp | Camillas de emergencia totales y disponibles |
| flag_sin_camas_hosp | `hosp_tot = 0`; excluir de ratios |
| flag_outlier_hosp / _emer / _uci | Medidas anuladas por valor atípico (el original está en `stg`) |

## dw.fact_uci_anual (establecimiento × año)
Cortes anuales del reporte de UCI (2024, 2025, 2026). Para cada servicio hay una columna de camas y otra `_ocup` con las ocupadas.

| Familia de columnas | Descripción |
|---|---|
| uci_adulto, uci_pediatrica, uci_neonatal (+ `_ocup`) | Camas UCI por grupo |
| ucin_adulto, ucin_pediatrica, ucin_neonatal (+ `_ocup`) | Unidades UCIN del reporte (verificar su definición con la fuente) |
| hosp_adulto, hosp_pediatrica, hosp_neonatal (+ `_ocup`) | Camas de hospitalización del reporte |
| shock_trauma (+ `_ocup`) | Camillas de shock trauma |
| emer_adulto, emer_pediatrica, emer_neonatal (+ `_ocup`) | Camillas de emergencia |
| total_camillas_emer | Total de camillas de emergencia |

Las celdas vacías de la fuente quedan en NULL.

## dw.fact_ventiladores (establecimiento × año)
| Columna | Descripción |
|---|---|
| anio | Año del corte (2026) |
| operativos | Ventiladores operativos |
| en_uso | Ventiladores en uso |

## Esquema `stg`
Copia fiel de cada archivo, con nombres de columna normalizados (minúsculas, sin tildes). Tablas: `camas_diario_raw`, `uci_raw`, `ventiladores_raw`.