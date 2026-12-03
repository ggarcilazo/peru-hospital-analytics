USE master;
GO
IF DB_ID(N'PeruHospitalAnalytics') IS NULL
    CREATE DATABASE PeruHospitalAnalytics COLLATE Modern_Spanish_CI_AS;
GO
ALTER DATABASE PeruHospitalAnalytics SET RECOVERY SIMPLE;
GO