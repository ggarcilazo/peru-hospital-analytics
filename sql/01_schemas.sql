USE PeruHospitalAnalytics;
GO
IF SCHEMA_ID(N'stg') IS NULL EXEC(N'CREATE SCHEMA stg');  -- crudo
IF SCHEMA_ID(N'dw')  IS NULL EXEC(N'CREATE SCHEMA dw');   -- capa real
IF SCHEMA_ID(N'syn') IS NULL EXEC(N'CREATE SCHEMA syn');  -- capa sintética
GO