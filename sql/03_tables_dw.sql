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