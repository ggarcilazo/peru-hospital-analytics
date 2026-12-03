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