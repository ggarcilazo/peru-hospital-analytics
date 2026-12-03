/* 05 - Vistas de consumo para Power BI (capa real). La capa sintética se une después. */
USE PeruHospitalAnalytics;
GO

CREATE OR ALTER VIEW dw.vw_capacidad_diaria AS
SELECT  d.fecha, d.anio, d.mes, d.nombre_mes,
        e.codigo, e.nombre, e.institucion, e.region_disa, e.categoria, e.provincia, e.distrito,
        f.hosp_tot, f.hosp_disp, f.hosp_ocup,
        CAST(f.hosp_ocup AS FLOAT) / NULLIF(f.hosp_tot, 0) AS pct_ocupacion_hosp,
        f.uci_tot, f.uci_disp, f.emer_tot, f.emer_disp,
        f.flag_sin_camas_hosp, f.flag_outlier_hosp, f.flag_outlier_emer, f.flag_outlier_uci,
        CAST(0 AS BIT) AS es_sintetico
FROM    dw.fact_capacidad_diaria f
JOIN    dw.dim_fecha d           ON d.fecha_key = f.fecha_key
JOIN    dw.dim_establecimiento e ON e.codigo    = f.codigo;
GO