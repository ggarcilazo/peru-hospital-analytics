USE master;
GO
IF DB_ID(N'PeruHospitalAnalytics') IS NULL
    CREATE DATABASE PeruHospitalAnalytics COLLATE Modern_Spanish_CI_AS;
GO
ALTER DATABASE PeruHospitalAnalytics SET RECOVERY SIMPLE;
GO



USE PeruHospitalAnalytics;
GO
IF SCHEMA_ID(N'stg') IS NULL EXEC(N'CREATE SCHEMA stg');  -- crudo
IF SCHEMA_ID(N'dw')  IS NULL EXEC(N'CREATE SCHEMA dw');   -- capa real
IF SCHEMA_ID(N'syn') IS NULL EXEC(N'CREATE SCHEMA syn');  -- capa sintética
GO


/* 02 - Tablas de aterrizaje (stg): copia fiel de los archivos de data/raw, sin limpiar.
   Los nombres de columna se normalizan (minúsculas, sin tildes). */
USE PeruHospitalAnalytics;
GO

DROP TABLE IF EXISTS stg.camas_diario_raw;
CREATE TABLE stg.camas_diario_raw (
    fechacorte NVARCHAR(20) NULL, cc_disa NVARCHAR(100) NULL, codigo INT NULL,
    nombre NVARCHAR(300) NULL, institucion NVARCHAR(100) NULL, znc_camas_hosp_tot INT NULL,
    camas_hosp_tot INT NULL, camas_hosp_disp INT NULL, camas_uci_tot INT NULL,
    camas_uci_disp INT NULL, camas_emer_tot INT NULL, camas_emer_disp INT NULL,
    uci_adultos_disp INT NULL, uci_pediatrica_disp INT NULL, uci_neonatal_disp INT NULL,
    uci_red_de_oxigeno NVARCHAR(100) NULL, ucin_adultos_sin_oxi INT NULL, ucin_adultos_con_oxi INT NULL,
    ucin_adultos_con_vm INT NULL, ucin_adultos_disp INT NULL, ucin_pediatrica_sin_oxi INT NULL,
    ucin_pediatrica_con_oxi INT NULL, ucin_pediatrica_con_vm INT NULL, ucin_pediatrica_disp INT NULL,
    ucin_neonatal_total INT NULL, ucin_neonatal_inop INT NULL, ucin_neonatal_oper INT NULL,
    ucin_neonatal_libr INT NULL, ucin_neonatal_sin_oxi INT NULL, ucin_neonatal_con_oxi INT NULL,
    ucin_neonatal_con_vm INT NULL, ucin_neonatal_disp INT NULL, ucin_red_de_oxigeno NVARCHAR(100) NULL,
    hosp_adultos_sin_oxi INT NULL, hosp_adultos_con_oxi INT NULL, hosp_adultos_disp INT NULL,
    hosp_pediatrica_sin_oxi INT NULL, hosp_pediatrica_con_oxi INT NULL, hosp_pediatrica_disp INT NULL,
    hosp_neonatal_sin_oxi INT NULL, hosp_neonatal_con_oxi INT NULL, hosp_neonatal_disp INT NULL,
    hosp_red_de_oxigeno NVARCHAR(100) NULL, emer_uts_sin_oxi INT NULL, emer_uts_con_oxi INT NULL,
    emer_uts_disp INT NULL, emer_adultos_total INT NULL, emer_adultos_inop INT NULL,
    emer_adultos_oper INT NULL, emer_adultos_libr INT NULL, emer_adultos_sin_oxi INT NULL,
    emer_adultos_con_oxi INT NULL, emer_adultos_con_vm INT NULL, emer_adultos_disp INT NULL,
    emer_pediatrica_total INT NULL, emer_pediatrica_inop INT NULL, emer_pediatrica_oper INT NULL,
    emer_pediatrica_libr INT NULL, emer_pediatrica_sin_oxi INT NULL, emer_pediatrica_con_oxi INT NULL,
    emer_pediatrica_con_vm INT NULL, emer_pediatrica_disp INT NULL, emer_neonatal_total INT NULL,
    emer_neonatal_inop INT NULL, emer_neonatal_oper INT NULL, emer_neonatal_libr INT NULL,
    emer_neonatal_sin_oxi INT NULL, emer_neonatal_con_oxi INT NULL, emer_neonatal_con_vm INT NULL,
    emer_neonatal_disp INT NULL, emer_red_de_oxigeno NVARCHAR(100) NULL, emergencia_ampliada_total INT NULL,
    emergencia_ampliada_sin_oxi INT NULL, emergencia_ampliada_con_oxi INT NULL, camas_ucin_disp INT NULL,
    znc_camas_ucin_tot INT NULL
);
GO

DROP TABLE IF EXISTS stg.uci_raw;
CREATE TABLE stg.uci_raw (
    anio SMALLINT NOT NULL, region NVARCHAR(300) NULL, nombre_establecimiento NVARCHAR(300) NULL,
    categoria NVARCHAR(300) NULL, institucion NVARCHAR(300) NULL, codigo INT NULL,
    provincia NVARCHAR(300) NULL, distrito NVARCHAR(300) NULL, uci_adulto INT NULL,
    uci_adulto_ocup INT NULL, uci_pediatrica INT NULL, uci_pediatrica_ocup INT NULL,
    uci_neonatal INT NULL, uci_neonatal_ocup INT NULL, ucin_adulto INT NULL,
    ucin_adulto_ocup INT NULL, ucin_pediatrica INT NULL, ucin_pediatrica_ocup INT NULL,
    ucin_neonatal INT NULL, ucin_neonatal_ocup INT NULL, hosp_adulto INT NULL,
    hosp_adulto_ocup INT NULL, hosp_pediatrica INT NULL, hosp_pediatrica_ocup INT NULL,
    hosp_neonatal INT NULL, hosp_neonatal_ocup INT NULL, shock_trauma INT NULL,
    shock_trauma_ocup INT NULL, emer_adulto INT NULL, emer_adulto_ocup INT NULL,
    emer_pediatrica INT NULL, emer_pediatrica_ocup INT NULL, emer_neonatal INT NULL,
    emer_neonatal_ocup INT NULL, total_camillas_emer INT NULL
);
GO

DROP TABLE IF EXISTS stg.ventiladores_raw;
CREATE TABLE stg.ventiladores_raw (
    anio SMALLINT NULL, region NVARCHAR(100) NULL, provincia NVARCHAR(100) NULL,
    codigo INT NULL, institucion NVARCHAR(100) NULL, nombre_establecimiento NVARCHAR(300) NULL,
    categoria NVARCHAR(20) NULL, operativos INT NULL, en_uso INT NULL
);
GO


/* 03 - Capa real (dw): esquema estrella.
   Granularidad: fact_capacidad_diaria = establecimiento x día. */
USE PeruHospitalAnalytics;
GO

DROP TABLE IF EXISTS dw.fact_ventiladores;
DROP TABLE IF EXISTS dw.fact_uci_anual;
DROP TABLE IF EXISTS dw.fact_capacidad_diaria;
DROP TABLE IF EXISTS dw.dim_establecimiento;
DROP TABLE IF EXISTS dw.dim_fecha;
GO

CREATE TABLE dw.dim_fecha (
    fecha_key   INT          NOT NULL PRIMARY KEY,   -- yyyymmdd
    fecha       DATE         NOT NULL,
    anio        SMALLINT     NOT NULL,
    mes         TINYINT      NOT NULL,
    nombre_mes  NVARCHAR(12) NOT NULL,
    trimestre   TINYINT      NOT NULL,
    dia_semana  TINYINT      NOT NULL,               -- 1 = lunes
    nombre_dia  NVARCHAR(12) NOT NULL,
    semana_iso  TINYINT      NOT NULL
);

CREATE TABLE dw.dim_establecimiento (
    codigo       INT           NOT NULL PRIMARY KEY, -- código RENIPRESS
    nombre       NVARCHAR(300) NOT NULL,
    institucion  NVARCHAR(100) NULL,
    region_disa  NVARCHAR(100) NULL,
    categoria    NVARCHAR(20)  NULL,                 -- solo si el establecimiento aparece en UCI/ventiladores
    provincia    NVARCHAR(100) NULL,
    distrito     NVARCHAR(100) NULL
);

CREATE TABLE dw.fact_capacidad_diaria (
    fecha_key            INT NOT NULL REFERENCES dw.dim_fecha(fecha_key),
    codigo               INT NOT NULL REFERENCES dw.dim_establecimiento(codigo),
    hosp_tot             INT NULL,   -- camas de hospitalización (ocupadas + disponibles)
    hosp_disp            INT NULL,   -- disponibles (libres)
    hosp_ocup            INT NULL,   -- hosp_tot - hosp_disp (verificado en el 100 % de las filas)
    uci_tot              INT NULL,
    uci_disp             INT NULL,
    emer_tot             INT NULL,
    emer_disp            INT NULL,
    flag_sin_camas_hosp  BIT NOT NULL,   -- hosp_tot = 0 (excluir de ratios)
    flag_outlier_hosp    BIT NOT NULL,   -- medidas de hospitalización anuladas (NULL); original en stg
    flag_outlier_emer    BIT NOT NULL,
    flag_outlier_uci     BIT NOT NULL,
    CONSTRAINT PK_fact_capacidad_diaria PRIMARY KEY (fecha_key, codigo)
);

CREATE TABLE dw.fact_uci_anual (
    anio SMALLINT NOT NULL, codigo INT NOT NULL, uci_adulto INT NULL,
    uci_adulto_ocup INT NULL, uci_pediatrica INT NULL, uci_pediatrica_ocup INT NULL,
    uci_neonatal INT NULL, uci_neonatal_ocup INT NULL, ucin_adulto INT NULL,
    ucin_adulto_ocup INT NULL, ucin_pediatrica INT NULL, ucin_pediatrica_ocup INT NULL,
    ucin_neonatal INT NULL, ucin_neonatal_ocup INT NULL, hosp_adulto INT NULL,
    hosp_adulto_ocup INT NULL, hosp_pediatrica INT NULL, hosp_pediatrica_ocup INT NULL,
    hosp_neonatal INT NULL, hosp_neonatal_ocup INT NULL, shock_trauma INT NULL,
    shock_trauma_ocup INT NULL, emer_adulto INT NULL, emer_adulto_ocup INT NULL,
    emer_pediatrica INT NULL, emer_pediatrica_ocup INT NULL, emer_neonatal INT NULL,
    emer_neonatal_ocup INT NULL, total_camillas_emer INT NULL,
    CONSTRAINT PK_fact_uci_anual PRIMARY KEY (anio, codigo),
    CONSTRAINT FK_fact_uci_anual_est FOREIGN KEY (codigo) REFERENCES dw.dim_establecimiento(codigo)
);

CREATE TABLE dw.fact_ventiladores (
    anio       SMALLINT NOT NULL,
    codigo     INT      NOT NULL REFERENCES dw.dim_establecimiento(codigo),
    operativos INT      NULL,
    en_uso     INT      NULL,
    CONSTRAINT PK_fact_ventiladores PRIMARY KEY (anio, codigo)
);
GO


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



/* 06 - Validaciones tras la carga. Valores esperados con los archivos de 2026 (01/01 al 30/11). */
USE PeruHospitalAnalytics;
GO

-- 1) Conteo de filas
SELECT 'stg.camas_diario_raw' AS tabla, COUNT(*) AS filas FROM stg.camas_diario_raw      -- 87,916
UNION ALL SELECT 'stg.uci_raw',          COUNT(*) FROM stg.uci_raw                       -- 395
UNION ALL SELECT 'stg.ventiladores_raw', COUNT(*) FROM stg.ventiladores_raw              -- 273
UNION ALL SELECT 'dw.dim_fecha',         COUNT(*) FROM dw.dim_fecha                      -- 365
UNION ALL SELECT 'dw.dim_establecimiento', COUNT(*) FROM dw.dim_establecimiento          -- 335
UNION ALL SELECT 'dw.fact_capacidad_diaria', COUNT(*) FROM dw.fact_capacidad_diaria      -- 87,916
UNION ALL SELECT 'dw.fact_uci_anual',    COUNT(*) FROM dw.fact_uci_anual                 -- 395
UNION ALL SELECT 'dw.fact_ventiladores', COUNT(*) FROM dw.fact_ventiladores;             -- 273

-- 2) Banderas de calidad
SELECT SUM(CAST(flag_sin_camas_hosp AS INT)) AS sin_camas_hosp,   -- 3,643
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

-- 4) Establecimientos sin institución (esperado: 1)
SELECT codigo, nombre FROM dw.dim_establecimiento WHERE institucion IS NULL;