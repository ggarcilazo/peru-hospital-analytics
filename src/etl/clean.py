"""Reglas de limpieza y construcción de dimensiones y hechos (capa real, esquema dw)."""
import pandas as pd

MESES = ["enero", "febrero", "marzo", "abril", "mayo", "junio", "julio",
         "agosto", "septiembre", "octubre", "noviembre", "diciembre"]
DIAS = ["lunes", "martes", "miércoles", "jueves", "viernes", "sábado", "domingo"]

# Regla de outliers: valor > 5 veces la mediana del establecimiento y exceso > 50 camas
OUTLIER_FACTOR = 5
OUTLIER_EXCESO_MIN = 50

# Códigos que no son de un establecimiento real (registros de prueba o provisionales en la fuente)
CODIGOS_PROVISIONALES = {11111111}


def _mode(s: pd.Series):
    s = s.dropna()
    return s.mode().iat[0] if len(s) else pd.NA


def _texto(df: pd.DataFrame, cols) -> None:
    for c in cols:
        df[c] = df[c].astype("string").str.strip().str.upper()


def _outlier(df: pd.DataFrame, col: str) -> pd.Series:
    med = df.groupby("codigo")[col].transform(lambda s: s[s > 0].median())
    return (df[col] > OUTLIER_FACTOR * med) & (df[col] - med > OUTLIER_EXCESO_MIN)


def clean_camas(raw: pd.DataFrame):
    """Devuelve (camas_limpio, resumen_calidad)."""
    df = raw.copy()
    df["fecha"] = pd.to_datetime(df["fechacorte"], format="%d/%m/%Y", errors="coerce")
    _texto(df, ["cc_disa", "nombre", "institucion"])
    resumen = {"filas_origen": len(df), "fecha_invalida": int(df["fecha"].isna().sum())}
    df = df.dropna(subset=["fecha", "codigo"])
    antes = len(df)
    df = df.sort_values("fecha").drop_duplicates(["fecha", "codigo"], keep="last")
    resumen["duplicados_eliminados"] = antes - len(df)
    prov = df["codigo"].isin(CODIGOS_PROVISIONALES)
    resumen["filas_codigo_provisional"] = int(prov.sum())
    df = df[~prov]          # siguen disponibles en stg
    return df, resumen


def build_dim_fecha(fmin: pd.Timestamp, fmax: pd.Timestamp) -> pd.DataFrame:
    fechas = pd.date_range(fmin, pd.Timestamp(year=fmax.year, month=12, day=31))
    return pd.DataFrame({
        "fecha_key": fechas.strftime("%Y%m%d").astype(int),
        "fecha": fechas.date,
        "anio": fechas.year,
        "mes": fechas.month,
        "nombre_mes": [MESES[m - 1] for m in fechas.month],
        "trimestre": fechas.quarter,
        "dia_semana": fechas.dayofweek + 1,
        "nombre_dia": [DIAS[d] for d in fechas.dayofweek],
        "semana_iso": fechas.isocalendar().week.astype(int).values,
    })


def build_dim_establecimiento(camas: pd.DataFrame, uci: pd.DataFrame, vent: pd.DataFrame) -> pd.DataFrame:
    base = camas.sort_values("fecha").groupby("codigo").agg(
        nombre=("nombre", "last"), institucion=("institucion", _mode), region_disa=("cc_disa", _mode))
    cols = ["codigo", "nombre_establecimiento", "region", "institucion", "categoria", "provincia", "distrito"]
    extra = pd.concat([uci.sort_values("anio")[cols], vent.sort_values("anio").reindex(columns=cols)]).groupby("codigo").last()
    _texto(extra, ["nombre_establecimiento", "region", "institucion", "categoria", "provincia", "distrito"])
    extra = extra.rename(columns={"institucion": "institucion_alt"})
    dim = base.join(extra, how="outer")
    dim["nombre"] = dim["nombre"].fillna(dim["nombre_establecimiento"])
    dim["institucion"] = dim["institucion"].fillna(dim["institucion_alt"])
    dim["region_disa"] = dim["region_disa"].fillna(dim["region"])
    dim = dim[["nombre", "institucion", "region_disa", "categoria", "provincia", "distrito"]]
    return dim.reset_index().astype({"codigo": "int64"})


def build_fact_capacidad(camas: pd.DataFrame):
    f = pd.DataFrame({
        "fecha_key": camas["fecha"].dt.strftime("%Y%m%d").astype(int),
        "codigo": camas["codigo"].astype("int64"),
        "hosp_tot": camas["camas_hosp_tot"], "hosp_disp": camas["camas_hosp_disp"],
        "uci_tot": camas["camas_uci_tot"], "uci_disp": camas["camas_uci_disp"],
        "emer_tot": camas["camas_emer_tot"], "emer_disp": camas["camas_emer_disp"],
    })
    f["hosp_ocup"] = f["hosp_tot"] - f["hosp_disp"]   # verificado: TOT = ocupadas + DISP en el 100 % de filas
    f["flag_sin_camas_hosp"] = f["hosp_tot"] == 0
    tmp = f.assign(codigo=f["codigo"])
    f["flag_outlier_hosp"] = _outlier(tmp, "hosp_tot")
    f["flag_outlier_emer"] = _outlier(tmp, "emer_tot")
    f["flag_outlier_uci"] = _outlier(tmp, "uci_tot")
    for flag, cols in (("flag_outlier_hosp", ["hosp_tot", "hosp_disp", "hosp_ocup"]),
                       ("flag_outlier_emer", ["emer_tot", "emer_disp"]),
                       ("flag_outlier_uci", ["uci_tot", "uci_disp"])):
        f[cols] = f[cols].astype("Int64")
        f.loc[f[flag], cols] = pd.NA     # el valor original sigue disponible en stg
    return f


def build_fact_uci_anual(uci: pd.DataFrame) -> pd.DataFrame:
    f = uci.drop(columns=["nombre_establecimiento", "region", "categoria", "institucion", "provincia", "distrito"])
    f = f.dropna(subset=["codigo"]).copy()
    f["codigo"] = f["codigo"].astype("int64")
    return f.drop_duplicates(["anio", "codigo"], keep="last")


def build_fact_ventiladores(vent: pd.DataFrame) -> pd.DataFrame:
    f = vent[["anio", "codigo", "operativos", "en_uso"]].copy()
    f["codigo"] = f["codigo"].astype("int64")
    return f.drop_duplicates(["anio", "codigo"], keep="last")