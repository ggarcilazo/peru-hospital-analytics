# Medidas DAX (tabla `_Medidas`)

## Capacidad hospitalaria
```dax
Días-cama totales = SUM ( fact_capacidad_diaria[hosp_tot] )

Días-cama ocupados = SUM ( fact_capacidad_diaria[hosp_ocup] )

% Ocupación hospitalaria =
DIVIDE ( [Días-cama ocupados], [Días-cama totales] )

Camas hospitalarias (promedio diario) =
AVERAGEX ( VALUES ( dim_fecha[fecha] ), CALCULATE ( SUM ( fact_capacidad_diaria[hosp_tot] ) ) )

Fecha último dato =
CALCULATE ( MAX ( dim_fecha[fecha] ), fact_capacidad_diaria )

Camas disponibles (último día) =
VAR ultimo = [Fecha último dato]
RETURN
    CALCULATE ( SUM ( fact_capacidad_diaria[hosp_disp] ), dim_fecha[fecha] = ultimo )

Establecimientos reportando =
CALCULATE (
    DISTINCTCOUNT ( fact_capacidad_diaria[codigo] ),
    fact_capacidad_diaria[flag_sin_camas_hosp] = FALSE ()
)
```

## Ventiladores
```dax
Ventiladores operativos = SUM ( fact_ventiladores[operativos] )
Ventiladores en uso = SUM ( fact_ventiladores[en_uso] )
% Uso de ventiladores = DIVIDE ( [Ventiladores en uso], [Ventiladores operativos] )
```

## UCI
```dax
Establecimientos con UCI = DISTINCTCOUNT ( fact_uci_anual[codigo] )

Camas UCI adultos (2026) =
CALCULATE ( SUM ( fact_uci_anual[uci_adulto] ), fact_uci_anual[anio] = 2026 )

UCI adultos ocupadas (2026) =
CALCULATE ( SUM ( fact_uci_anual[uci_adulto_ocup] ), fact_uci_anual[anio] = 2026 )

% Ocupación UCI adultos =
DIVIDE ( [UCI adultos ocupadas (2026)], [Camas UCI adultos (2026)] )
```

## Semáforo (formato condicional por reglas)
Umbrales propuestos para `% Ocupación`: verde menos de 60 %, ámbar 60–74 %, rojo 75 % o más.