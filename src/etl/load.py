"""Carga: crudo a stg y capa real a dw. Se puede ejecutar completo varias veces (recarga total)."""
import pandas as pd
from sqlalchemy import text

from src.config import INTERIM_DIR, get_engine
from src.etl.clean import (build_dim_establecimiento, build_dim_fecha, build_fact_capacidad,
                           build_fact_uci_anual, build_fact_ventiladores, clean_camas)
from src.etl.extract import read_camas, read_uci, read_ventiladores


def _cargar(eng, df: pd.DataFrame, tabla: str, esquema: str) -> None:
    df = df.copy()
    for c in df.select_dtypes("float").columns:             # contadores leídos como float por los vacíos
        if (df[c].dropna() % 1 == 0).all():
            df[c] = df[c].astype("Int64")
    limpio = df.astype(object).where(df.notna(), None)    # NaN / pd.NA -> NULL
    limpio.to_sql(tabla, eng, schema=esquema, if_exists="append", index=False, chunksize=5000)
    print(f"  {esquema}.{tabla}: {len(df):,} filas")


def main() -> None:
    eng = get_engine()
    print("Leyendo archivos de data/raw ...")
    camas_raw, uci, vent = read_camas(), read_uci(), read_ventiladores()

    print("Cargando stg (crudo) ...")
    with eng.begin() as c:
        for t in ("camas_diario_raw", "uci_raw", "ventiladores_raw"):
            c.execute(text(f"TRUNCATE TABLE stg.{t}"))
    _cargar(eng, camas_raw, "camas_diario_raw", "stg")
    _cargar(eng, uci, "uci_raw", "stg")
    _cargar(eng, vent, "ventiladores_raw", "stg")

    print("Limpiando y construyendo dw ...")
    camas, resumen = clean_camas(camas_raw)
    dim_fecha = build_dim_fecha(camas["fecha"].min(), camas["fecha"].max())
    dim_est = build_dim_establecimiento(camas, uci, vent)
    f_cap = build_fact_capacidad(camas)
    f_uci = build_fact_uci_anual(uci)
    f_vent = build_fact_ventiladores(vent)

    print("Cargando dw (capa real) ...")
    with eng.begin() as c:
        for t in ("fact_ventiladores", "fact_uci_anual", "fact_capacidad_diaria",
                  "dim_establecimiento", "dim_fecha"):
            c.execute(text(f"DELETE FROM dw.{t}"))
    _cargar(eng, dim_fecha, "dim_fecha", "dw")
    _cargar(eng, dim_est, "dim_establecimiento", "dw")
    _cargar(eng, f_cap, "fact_capacidad_diaria", "dw")
    _cargar(eng, f_uci, "fact_uci_anual", "dw")
    _cargar(eng, f_vent, "fact_ventiladores", "dw")

    # Resumen de calidad para documentar en docs/fuentes_y_limitaciones.md
    INTERIM_DIR.mkdir(parents=True, exist_ok=True)
    resumen.update({
        "filas_sin_camas_hosp": int(f_cap["flag_sin_camas_hosp"].sum()),
        "outliers_hosp": int(f_cap["flag_outlier_hosp"].sum()),
        "outliers_emer": int(f_cap["flag_outlier_emer"].sum()),
        "outliers_uci": int(f_cap["flag_outlier_uci"].sum()),
        "establecimientos": len(dim_est),
    })
    pd.Series(resumen).to_csv(INTERIM_DIR / "resumen_calidad.csv", header=["valor"])
    marcados = f_cap[f_cap[["flag_outlier_hosp", "flag_outlier_emer", "flag_outlier_uci"]].any(axis=1)]
    detalle = marcados[["fecha_key", "codigo", "flag_outlier_hosp", "flag_outlier_emer", "flag_outlier_uci"]].merge(
        camas.assign(fecha_key=camas["fecha"].dt.strftime("%Y%m%d").astype(int))[
            ["fecha_key", "codigo", "nombre", "camas_hosp_tot", "camas_emer_tot", "camas_uci_tot"]],
        on=["fecha_key", "codigo"])
    detalle.to_csv(INTERIM_DIR / "outliers_detalle.csv", index=False)
    print("Listo. Resumen en data/interim/resumen_calidad.csv")


if __name__ == "__main__":
    main()