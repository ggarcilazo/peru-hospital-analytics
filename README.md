# Peru Hospital Analytics

Monitor de capacidad hospitalaria del Perú: camas de hospitalización, UCI y ventiladores, construido con **SQL Server, Python y Power BI** a partir de datos públicos del MINSA (REUNIS).

> Proyecto independiente de análisis de datos. No está afiliado al Ministerio de Salud. Los datos pertenecen a sus fuentes originales.

## Vista previa

| Capacidad y ocupación | UCI y ventiladores |
|---|---|
| ![Capacidad y ocupación](docs/img/01_capacidad_ocupacion.png) | ![UCI y ventiladores](docs/img/02_uci_ventiladores.png) |

Versión en PDF: [`docs/peru_hospital_analytics.pdf`](docs/peru_hospital_analytics.pdf) · Informe: [`powerbi/peru_hospital_analytics.pbix`](powerbi/peru_hospital_analytics.pbix)

## Qué responde el tablero

- ¿Qué porcentaje de las camas de hospitalización está ocupado, mes a mes, por región (DISA) e institución?
- ¿Cuántos establecimientos reportan y cuántos ventiladores hay operativos y en uso?
- ¿Qué establecimientos con UCI tienen mayor ocupación? (semáforo: verde < 60 %, ámbar 60–74 %, rojo ≥ 75 %; **umbrales propuestos, no normativos**)

Cifras de referencia (corte 30/11/2026): ocupación hospitalaria ponderada de **72,2 %** (de 70,7 % en enero a 74,3 % en noviembre), 334 establecimientos registrados, 1 670 ventiladores operativos y 836 en uso.

## Arquitectura

```
data/raw (CSV/Excel de REUNIS)
   └─► Python (pandas) ─► SQL Server: stg (crudo) ─► dw (esquema estrella) ─► Power BI
```

- **`stg`**: copia fiel de los archivos originales.
- **`dw`**: capa real limpia (dimensiones y hechos). Ver [diccionario de datos](docs/diccionario_datos.md).
- **`syn`**: capa sintética de egresos (**planificada, aún no implementada**). Ver [metodología](docs/metodologia_sintetica.md).

Modelo de datos: ![Modelo](docs/modelo_datos.png)

## Calidad de datos (resumen)

El histórico de camas tiene 87 916 filas diarias de 335 códigos. Reglas aplicadas: se excluye un código provisional (2 filas), se anulan y marcan 10 valores atípicos, se marcan 3 642 filas sin camas de hospitalización y se completan nombres e instituciones faltantes por código. El detalle está en [fuentes y limitaciones](docs/fuentes_y_limitaciones.md).

## Cómo reproducirlo

Requisitos: SQL Server (2019 o superior), ODBC Driver 17/18, Python 3.11+, Power BI Desktop (Windows).

1. Descarga los archivos de REUNIS y guárdalos en `data/raw/` con estos nombres: `DATA_CAMAS_HIST.csv`, `REPORTE_UCI.xlsx`, `VENTILADORES.xlsx` (ver [data/README.md](data/README.md)).
2. Copia `.env.example` a `.env` y ajusta `SQL_SERVER`, `SQL_DATABASE` y `SQL_DRIVER` (autenticación de Windows).
3. Entorno de Python:
   ```powershell
   python -m venv .venv
   .venv\Scripts\Activate.ps1
   pip install -r requirements.txt
   ```
4. En SSMS ejecuta en orden `sql/00` a `sql/03` (y luego `05` y `06`).
5. Carga los datos: `python -m src.etl.load`
6. Valida con `sql/06_checks.sql` y abre `powerbi/peru_hospital_analytics.pbix` (apunta a `localhost` / `PeruHospitalAnalytics`; actualiza la conexión si usas otra instancia).
7. Opcional: importa `powerbi/theme.json` desde *Ver → Temas*.

## Estructura del repositorio

```
data/       raw (no se sube), interim, processed, sample
docs/       diccionario, fuentes y limitaciones, metodología, imágenes
notebooks/  exploración
powerbi/    informe .pbix, tema, medidas DAX
sql/        scripts numerados (base, esquemas, tablas, vistas, validaciones)
src/        ETL en Python (extract, clean, load) y configuración
tests/      pruebas
```

## Limitaciones

- No hay egresos, estancia ni mortalidad: los tableros de REUNIS que los contienen no permiten descarga.
- La ocupación de UCI sale de los cortes anuales del reporte de UCI, no del histórico diario.
- Los datos reflejan lo que cada establecimiento reporta; hay cobertura diaria incompleta.

## Próximos pasos

- Página de calidad de datos en el tablero.
- Capa sintética de egresos calibrada con los días-cama reales y etiquetada como simulada.
- Mapa por región.

## Licencia

Ver [`LICENSE`](LICENSE).