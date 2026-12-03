/* 06 - Validaciones tras la carga. Valores esperados con los archivos de 2026 (01/01 al 30/11). */
USE PeruHospitalAnalytics;
GO

-- 1) Conteo de filas
SELECT 'stg.camas_diario_raw' AS tabla, COUNT(*) AS filas FROM stg.camas_diario_raw      -- 87,916 (el crudo conserva todo)
UNION ALL SELECT 'stg.uci_raw',          COUNT(*) FROM stg.uci_raw                       -- 395
UNION ALL SELECT 'stg.ventiladores_raw', COUNT(*) FROM stg.ventiladores_raw              -- 273
UNION ALL SELECT 'dw.dim_fecha',         COUNT(*) FROM dw.dim_fecha                      -- 365
UNION ALL SELECT 'dw.dim_establecimiento', COUNT(*) FROM dw.dim_establecimiento          -- 334
UNION ALL SELECT 'dw.fact_capacidad_diaria', COUNT(*) FROM dw.fact_capacidad_diaria      -- 87,914
UNION ALL SELECT 'dw.fact_uci_anual',    COUNT(*) FROM dw.fact_uci_anual                 -- 395
UNION ALL SELECT 'dw.fact_ventiladores', COUNT(*) FROM dw.fact_ventiladores;             -- 273

-- 2) Banderas de calidad
SELECT SUM(CAST(flag_sin_camas_hosp AS INT)) AS sin_camas_hosp,   -- 3,642
       SUM(CAST(flag_outlier_hosp  AS INT)) AS outliers_hosp,     -- 5
       SUM(CAST(flag_outlier_emer  AS INT)) AS outliers_emer,     -- 5
       SUM(CAST(flag_outlier_uci   AS INT)) AS outliers_uci       -- 0
FROM dw.fact_capacidad_diaria;

-- 3) Ocupación hospitalaria ponderada por mes (esperado: ~70.7 % en enero a ~74.3 % en noviembre)
SELECT d.anio, d.mes,
       CAST(SUM(f.hosp_ocup) AS FLOAT) / NULLIF(SUM(f.hosp_tot), 0) AS pct_ocupacion
FROM dw.fact_capacidad_diaria f
JOIN dw.dim_fecha d ON d.fecha_key = f.fecha_key
GROUP BY d.anio, d.mes
ORDER BY d.anio, d.mes;

-- 4) Establecimientos sin institución (esperado: 0 filas)
SELECT codigo, nombre FROM dw.dim_establecimiento WHERE institucion IS NULL;