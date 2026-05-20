-- ============================================================
--  DATA MARTS — Vistas sobre dw_farmacia
-- ============================================================
USE dw_farmacia;

-- ------------------------------------------------------------
--  DM_VENTAS
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_ventas_diarias AS
SELECT
    f.anio, f.trimestre, f.mes, f.nombre_mes, f.fecha, f.temporada,
    s.region, s.departamento, s.nombre_sucursal,
    m.categoria, m.nombre AS medicamento,
    m.es_generico, m.es_propio,
    SUM(fv.cantidad)            AS unidades_vendidas,
    SUM(fv.monto_neto)          AS ingresos_netos,
    SUM(fv.monto_descuento)     AS descuentos_otorgados,
    AVG(fv.precio_unidad)       AS precio_promedio,
    SUM(fv.margen_unitario * fv.cantidad) AS margen_total
FROM Fact_Venta fv
JOIN Dim_Fecha       f  ON fv.fecha_sk       = f.fecha_sk
JOIN Dim_Sucursal    s  ON fv.sucursal_sk    = s.sucursal_sk
JOIN Dim_Medicamento m  ON fv.medicamento_sk = m.medicamento_sk
WHERE m.es_actual = 1
GROUP BY f.anio, f.trimestre, f.mes, f.nombre_mes, f.fecha, f.temporada,
         s.region, s.departamento, s.nombre_sucursal,
         m.categoria, m.nombre, m.es_generico, m.es_propio;

CREATE OR REPLACE VIEW v_estacionalidad AS
SELECT
    m.nombre AS medicamento, m.categoria,
    s.region, f.mes, f.nombre_mes,
    SUM(fv.cantidad) AS ventas_mes,
    ROUND(
        SUM(fv.cantidad) / NULLIF(
            AVG(SUM(fv.cantidad)) OVER (PARTITION BY m.medicamento_sk, s.region, f.mes)
        , 0)
    , 4) AS indice_estacionalidad
FROM Fact_Venta fv
JOIN Dim_Fecha       f  ON fv.fecha_sk       = f.fecha_sk
JOIN Dim_Medicamento m  ON fv.medicamento_sk = m.medicamento_sk
JOIN Dim_Sucursal    s  ON fv.sucursal_sk    = s.sucursal_sk
WHERE m.es_actual = 1
GROUP BY m.medicamento_sk, m.nombre, m.categoria, s.region, f.mes, f.nombre_mes;

-- ------------------------------------------------------------
--  DM_INVENTARIO
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_rotacion_inventario AS
SELECT
    s.region, s.departamento, s.nombre_sucursal,
    m.categoria, m.nombre AS medicamento,
    MAX(fi.cantidad_disponible)    AS stock_actual,
    MAX(fi.dias_sin_movimiento)    AS dias_sin_movimiento,
    MAX(fi.dias_hasta_vencimiento) AS dias_hasta_vencimiento,
    MAX(fi.costo_inventario)       AS costo_inventario_actual,
    CASE
        WHEN MAX(fi.dias_sin_movimiento) <= 30 THEN 'RAPIDO'
        WHEN MAX(fi.dias_sin_movimiento) <= 60 THEN 'NORMAL'
        WHEN MAX(fi.dias_sin_movimiento) <= 90 THEN 'LENTO'
        ELSE 'ESTANCADO'
    END AS clasificacion_rotacion
FROM Fact_Inventario_Snapshot fi
JOIN Dim_Fecha       f  ON fi.fecha_sk       = f.fecha_sk
JOIN Dim_Sucursal    s  ON fi.sucursal_sk    = s.sucursal_sk
JOIN Dim_Medicamento m  ON fi.medicamento_sk = m.medicamento_sk
WHERE f.fecha = (SELECT MAX(fecha) FROM Dim_Fecha WHERE fecha <= CURDATE())
  AND m.es_actual = 1
GROUP BY s.region, s.departamento, s.nombre_sucursal, m.categoria, m.nombre;

-- ------------------------------------------------------------
--  DM_LOGISTICA
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_logistica_pedidos AS
SELECT
    f.anio, f.trimestre, f.nombre_mes,
    s.region, s.nombre_sucursal,
    m.categoria, fps.prioridad,
    COUNT(*)                                                   AS total_lineas,
    SUM(fps.cantidad_solicitada)                               AS unidades_solicitadas,
    SUM(fps.cantidad_entregada)                                AS unidades_entregadas,
    ROUND(100.0 * SUM(fps.cantidad_entregada) / NULLIF(SUM(fps.cantidad_solicitada), 0), 2) AS fill_rate_pct,
    ROUND(AVG(fps.dias_ciclo_pedido), 1)                       AS oct_promedio_dias,
    MAX(fps.dias_ciclo_pedido)                                 AS oct_maximo_dias,
    SUM(fps.costo_despacho)                                    AS costo_total_despacho,
    ROUND(SUM(fps.costo_despacho) /
          NULLIF(SUM(fps.cantidad_entregada), 0), 4)           AS costo_por_unidad
FROM Fact_Pedido_Sucursal fps
JOIN Dim_Fecha       f  ON fps.fecha_pedido_sk = f.fecha_sk
JOIN Dim_Sucursal    s  ON fps.sucursal_sk     = s.sucursal_sk
JOIN Dim_Medicamento m  ON fps.medicamento_sk  = m.medicamento_sk
GROUP BY f.anio, f.trimestre, f.nombre_mes, s.region, s.nombre_sucursal,
         m.categoria, fps.prioridad;

-- ------------------------------------------------------------
--  DM_PRODUCCION
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW v_produccion_laboratorio AS
SELECT
    f.anio, f.trimestre,
    l.region AS region_laboratorio, l.nombre AS laboratorio,
    m.categoria, m.nombre AS medicamento,
    COUNT(*)                                    AS ordenes_totales,
    SUM(fpl.cantidad_planificada)               AS unidades_planificadas,
    SUM(fpl.cantidad_producida)                 AS unidades_producidas,
    ROUND(AVG(fpl.rendimiento_pct), 2)          AS rendimiento_promedio_pct,
    SUM(fpl.horas_maquina_usadas)               AS horas_maquina_total,
    SUM(fpl.costo_total_produccion)             AS costo_total,
    ROUND(AVG(fpl.costo_unitario_producido), 4) AS costo_unitario_promedio,
    ROUND(AVG(fpl.dias_ciclo_produccion), 1)    AS dias_ciclo_promedio
FROM Fact_Produccion_Laboratorio fpl
JOIN Dim_Fecha       f  ON fpl.fecha_inicio_sk = f.fecha_sk
JOIN Dim_Laboratorio l  ON fpl.laboratorio_sk  = l.laboratorio_sk
JOIN Dim_Medicamento m  ON fpl.medicamento_sk  = m.medicamento_sk
GROUP BY f.anio, f.trimestre, l.region, l.nombre, m.categoria, m.nombre;

CREATE OR REPLACE VIEW v_make_vs_buy AS
SELECT
    m.nombre AS medicamento, m.categoria,
    ROUND(AVG(fpl.costo_unitario_producido), 4)  AS costo_produccion_unitario,
    ROUND(AVG(fci.precio_unitario), 4)            AS precio_adquisicion_internacional,
    ROUND(
        (AVG(fci.precio_unitario) - AVG(fpl.costo_unitario_producido))
        / NULLIF(AVG(fci.precio_unitario), 0) * 100
    , 2) AS ahorro_pct,
    CASE
        WHEN ROUND((AVG(fci.precio_unitario) - AVG(fpl.costo_unitario_producido))
             / NULLIF(AVG(fci.precio_unitario),0)*100, 2) >= 30
             THEN 'PRODUCIR INTERNAMENTE'
        WHEN ROUND((AVG(fci.precio_unitario) - AVG(fpl.costo_unitario_producido))
             / NULLIF(AVG(fci.precio_unitario),0)*100, 2) >= 15
             THEN 'EVALUAR PRODUCCION'
        ELSE 'MANTENER IMPORTACION'
    END AS recomendacion
FROM Fact_Produccion_Laboratorio fpl
JOIN Dim_Medicamento m  ON fpl.medicamento_sk = m.medicamento_sk
LEFT JOIN Fact_Compra_Internacional fci ON fci.medicamento_sk = fpl.medicamento_sk
WHERE m.es_actual = 1
GROUP BY m.medicamento_sk, m.nombre, m.categoria
HAVING costo_produccion_unitario IS NOT NULL
ORDER BY ahorro_pct DESC;
