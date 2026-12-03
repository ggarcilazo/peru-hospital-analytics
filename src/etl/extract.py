"""Lectura de los archivos crudos de data/raw y normalización de nombres de columna."""
import re
import unicodedata

import pandas as pd

from src.config import RAW_DIR

UCI_COLS = [
    "region", "nombre_establecimiento", "categoria", "institucion", "codigo", "provincia", "distrito",
    "uci_adulto", "uci_adulto_ocup", "uci_pediatrica", "uci_pediatrica_ocup", "uci_neonatal", "uci_neonatal_ocup",
    "ucin_adulto", "ucin_adulto_ocup", "ucin_pediatrica", "ucin_pediatrica_ocup", "ucin_neonatal", "ucin_neonatal_ocup",
    "hosp_adulto", "hosp_adulto_ocup", "hosp_pediatrica", "hosp_pediatrica_ocup", "hosp_neonatal", "hosp_neonatal_ocup",
    "shock_trauma", "shock_trauma_ocup",
    "emer_adulto", "emer_adulto_ocup", "emer_pediatrica", "emer_pediatrica_ocup", "emer_neonatal", "emer_neonatal_ocup",
    "total_camillas_emer",
]
VENT_COLS = ["anio", "region", "provincia", "codigo", "institucion",
             "nombre_establecimiento", "categoria", "operativos", "en_uso"]


def norm(col: str) -> str:
    s = unicodedata.normalize("NFKD", str(col)).encode("ascii", "ignore").decode()
    return re.sub(r"[^0-9a-z]+", "_", s.lower()).strip("_")


def read_camas() -> pd.DataFrame:
    df = pd.read_csv(RAW_DIR / "DATA_CAMAS_HIST.csv", sep=";", encoding="utf-8",
                     encoding_errors="replace", low_memory=False)
    df.columns = [norm(c) for c in df.columns]
    return df


def read_uci() -> pd.DataFrame:
    frames = []
    for hoja in ("2024", "2025", "2026"):
        bruto = pd.read_excel(RAW_DIR / "REPORTE_UCI.xlsx", sheet_name=hoja, header=None)
        fila_enc = bruto.index[bruto[0].astype(str).str.startswith("Región")][0]
        d = bruto.iloc[fila_enc + 1:].copy()
        if d.shape[1] != len(UCI_COLS):
            raise ValueError(f"Hoja {hoja}: {d.shape[1]} columnas, se esperaban {len(UCI_COLS)}")
        d.columns = UCI_COLS
        d = d[d["region"].notna() & ~d["region"].astype(str).str.contains("total", case=False)]
        d.insert(0, "anio", int(hoja))
        frames.append(d)
    uci = pd.concat(frames, ignore_index=True)
    for c in UCI_COLS[7:] + ["codigo"]:
        uci[c] = pd.to_numeric(uci[c], errors="coerce")
    return uci


def read_ventiladores() -> pd.DataFrame:
    v = pd.read_excel(RAW_DIR / "VENTILADORES.xlsx")
    if v.shape[1] != len(VENT_COLS):
        raise ValueError(f"VENTILADORES: {v.shape[1]} columnas, se esperaban {len(VENT_COLS)}")
    v.columns = VENT_COLS
    v = v[v["codigo"].notna()].copy()
    for c in ("anio", "codigo", "operativos", "en_uso"):
        v[c] = pd.to_numeric(v[c], errors="coerce")
    return v