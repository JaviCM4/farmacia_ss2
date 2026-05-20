-- ============================================================
--  ETL PROCEDURES — ODS → DW
-- ============================================================
USE dw_farmacia;
DELIMITER $$

CREATE PROCEDURE IF NOT EXISTS sp_cargar_dim_fecha()
BEGIN
    DECLARE v_fecha DATE DEFAULT '2020-01-01';
    DECLARE v_fin   DATE DEFAULT '2030-12-31';
    WHILE v_fecha <= v_fin DO
        INSERT IGNORE INTO Dim_Fecha (
            fecha_sk, fecha, anio, trimestre, mes, nombre_mes,
            semana_anio, dia_mes, dia_semana, nombre_dia,
            es_fin_semana, temporada
        ) VALUES (
            CAST(DATE_FORMAT(v_fecha, '%Y%m%d') AS UNSIGNED),
            v_fecha,
            YEAR(v_fecha),
            QUARTER(v_fecha),
            MONTH(v_fecha),
            ELT(MONTH(v_fecha),'Enero','Febrero','Marzo','Abril','Mayo','Junio',
                               'Julio','Agosto','Septiembre','Octubre','Noviembre','Diciembre'),
            WEEK(v_fecha, 3),
            DAY(v_fecha),
            DAYOFWEEK(v_fecha),
            ELT(DAYOFWEEK(v_fecha),'Domingo','Lunes','Martes','Miercoles',
                                   'Jueves','Viernes','Sabado'),
            IF(DAYOFWEEK(v_fecha) IN (1,7), 1, 0),
            IF(MONTH(v_fecha) BETWEEN 5 AND 10, 'LLUVIA', 'SECA')
        );
        SET v_fecha = DATE_ADD(v_fecha, INTERVAL 1 DAY);
    END WHILE;
    INSERT INTO ods_farmacia.log_etl (proceso, estado, filas_procesadas)
    VALUES ('sp_cargar_dim_fecha', 'COMPLETADO',
            DATEDIFF('2030-12-31', '2020-01-01') + 1);
END$$

CREATE PROCEDURE IF NOT EXISTS sp_cargar_dimensiones()
BEGIN
    INSERT IGNORE INTO Dim_Medicamento (
        medicamento_id, nombre, categoria, presentacion, concentracion,
        requiere_receta, es_generico, es_propio,
        fecha_inicio_sk, es_actual
    )
    SELECT
        m.id, m.nombre, cm.nombre, m.presentacion, m.concentracion,
        m.requiere_receta, m.es_generico, m.es_propio,
        CAST(DATE_FORMAT(CURDATE(), '%Y%m%d') AS UNSIGNED), 1
    FROM ods_farmacia.Medicamento m
    JOIN ods_farmacia.Categoria_Medicamento cm ON m.categoria_id = cm.id;

    INSERT IGNORE INTO Dim_Sucursal (
        sucursal_id, nombre_sucursal, municipio, departamento, region
    )
    SELECT s.id, s.nombre, mu.nombre, d.nombre, r.nombre
    FROM ods_farmacia.Sucursal s
    JOIN ods_farmacia.Municipio    mu ON s.municipio_id = mu.id
    JOIN ods_farmacia.Departamento d  ON mu.departamento_id = d.id
    JOIN ods_farmacia.Region       r  ON s.region_id = r.id;

    INSERT IGNORE INTO Dim_Proveedor (proveedor_id, nombre, tipo, pais_origen)
    SELECT p.id, p.nombre, tp.nombre, pa.nombre
    FROM ods_farmacia.Proveedor p
    JOIN ods_farmacia.Tipo_Proveedor tp ON p.tipo_proveedor_id = tp.id
    LEFT JOIN ods_farmacia.Pais pa ON p.pais_id = pa.id;

    INSERT IGNORE INTO Dim_Laboratorio (laboratorio_id, nombre, region, municipio)
    SELECT
        l.id,
        CONCAT('Laboratorio ', COALESCE(r.nombre, 'Central')),
        COALESCE(r.nombre, 'Metropolitana'),
        mu.nombre
    FROM ods_farmacia.Laboratorio l
    JOIN ods_farmacia.Municipio    mu ON l.municipio_id = mu.id
    JOIN ods_farmacia.Departamento d  ON mu.departamento_id = d.id
    LEFT JOIN ods_farmacia.Sucursal s  ON s.municipio_id = mu.id
    LEFT JOIN ods_farmacia.Region   r  ON s.region_id = r.id
    GROUP BY l.id, mu.nombre, d.nombre, r.nombre;

    INSERT IGNORE INTO Dim_Bodega (bodega_id, nombre, municipio, departamento, es_central)
    SELECT b.id, b.nombre, mu.nombre, d.nombre,
           IF(mu.nombre = 'Guatemala', 1, 0)
    FROM ods_farmacia.Bodega b
    JOIN ods_farmacia.Municipio    mu ON b.municipio_id = mu.id
    JOIN ods_farmacia.Departamento d  ON mu.departamento_id = d.id;

    INSERT INTO ods_farmacia.log_etl (proceso, estado)
    VALUES ('sp_cargar_dimensiones', 'COMPLETADO');
END$$

CREATE PROCEDURE IF NOT EXISTS sp_cargar_fact_venta()
BEGIN
    DECLARE v_ultima_fecha DATE;
    SELECT COALESCE(MAX(f.fecha), '2020-01-01')
    INTO v_ultima_fecha
    FROM Fact_Venta fv
    JOIN Dim_Fecha f ON fv.fecha_sk = f.fecha_sk;

    INSERT INTO Fact_Venta (
        fecha_sk, sucursal_sk, medicamento_sk,
        cantidad, precio_unidad, descuento,
        monto_bruto, monto_descuento, monto_neto,
        costo_unitario, margen_unitario,
        es_venta_receta, es_medicamento_propio
    )
    SELECT
        CAST(DATE_FORMAT(v.fecha_venta, '%Y%m%d') AS UNSIGNED),
        ds.sucursal_sk,
        dm.medicamento_sk,
        dv.cantidad,
        dv.precio_unidad,
        dv.descuento,
        dv.cantidad * dv.precio_unidad,
        dv.cantidad * dv.descuento,
        dv.cantidad * (dv.precio_unidad - dv.descuento),
        NULL,
        NULL,
        m.requiere_receta,
        m.es_propio
    FROM ods_farmacia.Detalle_Venta dv
    JOIN ods_farmacia.Venta      v  ON dv.venta_id      = v.id
    JOIN ods_farmacia.Medicamento m  ON dv.medicamento_id = m.id
    JOIN Dim_Sucursal    ds ON ds.sucursal_id    = v.sucursal_id
    JOIN Dim_Medicamento dm ON dm.medicamento_id = m.id AND dm.es_actual = 1
    WHERE DATE(v.fecha_venta) > v_ultima_fecha
      AND v.total_venta > 0;

    INSERT INTO ods_farmacia.log_etl (proceso, estado, filas_procesadas)
    VALUES ('sp_cargar_fact_venta', 'COMPLETADO', ROW_COUNT());
END$$

CREATE PROCEDURE IF NOT EXISTS sp_snapshot_inventario()
BEGIN
    INSERT INTO Fact_Inventario_Snapshot (
        fecha_sk, sucursal_sk, medicamento_sk, bodega_sk,
        cantidad_disponible, dias_hasta_vencimiento,
        dias_sin_movimiento, costo_inventario
    )
    SELECT
        CAST(DATE_FORMAT(CURDATE(), '%Y%m%d') AS UNSIGNED),
        ds.sucursal_sk,
        dm.medicamento_sk,
        db.bodega_sk,
        SUM(ins.cantidad),
        DATEDIFF(MIN(l.fecha_vencimiento), CURDATE()),
        DATEDIFF(CURDATE(), MAX(ins.fecha_actualizacion)),
        SUM(ins.cantidad) * 5.00
    FROM ods_farmacia.Inventario_Sucursal ins
    JOIN ods_farmacia.Lote      l  ON ins.lote_id        = l.id
    JOIN ods_farmacia.Sucursal  s  ON ins.sucursal_id    = s.id
    JOIN ods_farmacia.Medicamento m ON ins.medicamento_id = m.id
    JOIN ods_farmacia.Bodega    b  ON l.bodega_id        = b.id
    JOIN Dim_Sucursal    ds ON ds.sucursal_id    = s.id
    JOIN Dim_Medicamento dm ON dm.medicamento_id = m.id AND dm.es_actual = 1
    JOIN Dim_Bodega      db ON db.bodega_id      = b.id
    GROUP BY ds.sucursal_sk, dm.medicamento_sk, db.bodega_sk;

    INSERT INTO ods_farmacia.log_etl (proceso, estado)
    VALUES ('sp_snapshot_inventario', 'COMPLETADO');
END$$

CREATE PROCEDURE IF NOT EXISTS sp_cargar_fact_pedido_sucursal()
BEGIN
    INSERT INTO Fact_Pedido_Sucursal (
        fecha_pedido_sk, fecha_entrega_sk,
        sucursal_sk, medicamento_sk, bodega_sk,
        cantidad_solicitada, cantidad_entregada,
        diferencia_cantidad, dias_ciclo_pedido,
        costo_despacho, prioridad, estado_final, es_entrega_completa
    )
    SELECT
        CAST(DATE_FORMAT(ps.fecha_pedido, '%Y%m%d') AS UNSIGNED),
        IF(ps.fecha_entrega IS NULL, NULL,
           CAST(DATE_FORMAT(ps.fecha_entrega, '%Y%m%d') AS UNSIGNED)),
        ds.sucursal_sk,
        dm.medicamento_sk,
        db.bodega_sk,
        dps.cantidad_solicitada,
        COALESCE(dps.cantidad_enviada, 0),
        dps.cantidad_solicitada - COALESCE(dps.cantidad_enviada, 0),
        DATEDIFF(ps.fecha_entrega, ps.fecha_pedido),
        CASE
            WHEN ds.nombre_sucursal LIKE '%Chiquimula%' OR ds.nombre_sucursal LIKE '%Zacapa%' THEN 320.00
            WHEN ds.nombre_sucursal LIKE '%Coban%' THEN 295.00
            WHEN ds.nombre_sucursal LIKE '%Xela%' OR ds.nombre_sucursal LIKE '%Coatepeque%' THEN 265.00
            WHEN ds.nombre_sucursal LIKE '%Escuintla%' THEN 215.00
            WHEN ds.nombre_sucursal LIKE '%Central%' OR ds.nombre_sucursal LIKE '%Mixco%'
                 OR ds.nombre_sucursal LIKE '%Villa Nueva%' OR ds.nombre_sucursal LIKE '%Petapa%' THEN 120.00
            ELSE 165.00
        END,
        ps.prioridad,
        ps.estado_pedido,
        IF(COALESCE(dps.cantidad_enviada,0) >= dps.cantidad_solicitada, 1, 0)
    FROM ods_farmacia.Detalle_Pedido_Sucursal dps
    JOIN ods_farmacia.Pedido_Sucursal ps ON dps.id_pedido      = ps.id
    JOIN ods_farmacia.Sucursal        s  ON ps.id_sucursal     = s.id
    JOIN ods_farmacia.Medicamento     m  ON dps.medicamento_id = m.id
    JOIN ods_farmacia.Bodega          b  ON ps.id_bodega       = b.id
    JOIN Dim_Sucursal    ds ON ds.sucursal_id    = s.id
    JOIN Dim_Medicamento dm ON dm.medicamento_id = m.id AND dm.es_actual = 1
    JOIN Dim_Bodega      db ON db.bodega_id      = b.id;

    INSERT INTO ods_farmacia.log_etl (proceso, estado)
    VALUES ('sp_cargar_fact_pedido_sucursal', 'COMPLETADO');
END$$

CREATE PROCEDURE IF NOT EXISTS sp_cargar_fact_produccion()
BEGIN
    INSERT INTO Fact_Produccion_Laboratorio (
        fecha_inicio_sk, fecha_fin_sk,
        laboratorio_sk, medicamento_sk,
        cantidad_planificada, cantidad_producida,
        rendimiento_pct, horas_maquina_usadas,
        dias_ciclo_produccion,
        costo_materia_prima, costo_total_produccion, costo_unitario_producido
    )
    SELECT
        CAST(DATE_FORMAT(op.fecha_inicio, '%Y%m%d') AS UNSIGNED),
        IF(op.fecha_finalizacion IS NULL, NULL,
           CAST(DATE_FORMAT(op.fecha_finalizacion,'%Y%m%d') AS UNSIGNED)),
        dl.laboratorio_sk,
        dm.medicamento_sk,
        dop.cantidad_solicitada,
        COALESCE(dop.cantidad_enviada, 0),
        IF(dop.cantidad_solicitada > 0,
           ROUND(COALESCE(dop.cantidad_enviada,0)/dop.cantidad_solicitada*100, 2),
           NULL),
        DATEDIFF(COALESCE(op.fecha_finalizacion, CURDATE()), op.fecha_inicio) * 8,
        DATEDIFF(COALESCE(op.fecha_finalizacion, CURDATE()), op.fecha_inicio),
        COALESCE(dop.cantidad_enviada, 0) * CASE m.id
            WHEN 1 THEN 0.45 WHEN 2 THEN 0.55 WHEN 3 THEN 3.20 WHEN 4 THEN 3.85
            WHEN 5 THEN 0.90 WHEN 6 THEN 1.20 WHEN 7 THEN 1.05 WHEN 9 THEN 1.30
            WHEN 10 THEN 1.10 WHEN 11 THEN 0.68 WHEN 14 THEN 1.58 WHEN 15 THEN 0.41
            WHEN 16 THEN 0.36 WHEN 18 THEN 2.55 ELSE 1.20 END,
        COALESCE(dop.cantidad_enviada, 0) * CASE m.id
            WHEN 1 THEN 1.20 WHEN 2 THEN 1.50 WHEN 3 THEN 8.50 WHEN 4 THEN 10.20
            WHEN 5 THEN 2.40 WHEN 6 THEN 3.20 WHEN 7 THEN 2.80 WHEN 9 THEN 3.50
            WHEN 10 THEN 2.90 WHEN 11 THEN 1.80 WHEN 14 THEN 4.20 WHEN 15 THEN 1.10
            WHEN 16 THEN 0.95 WHEN 18 THEN 6.80 ELSE 3.20 END,
        CASE m.id
            WHEN 1 THEN 1.20 WHEN 2 THEN 1.50 WHEN 3 THEN 8.50 WHEN 4 THEN 10.20
            WHEN 5 THEN 2.40 WHEN 6 THEN 3.20 WHEN 7 THEN 2.80 WHEN 9 THEN 3.50
            WHEN 10 THEN 2.90 WHEN 11 THEN 1.80 WHEN 14 THEN 4.20 WHEN 15 THEN 1.10
            WHEN 16 THEN 0.95 WHEN 18 THEN 6.80 ELSE 3.20 END
    FROM ods_farmacia.Detalle_Orden_Produccion dop
    JOIN ods_farmacia.Orden_Produccion op ON dop.orden_produccion_id = op.id
    JOIN ods_farmacia.Medicamento      m  ON dop.medicamento_id      = m.id
    JOIN Dim_Laboratorio dl ON dl.laboratorio_id  = op.laboratorio_id
    JOIN Dim_Medicamento dm ON dm.medicamento_id  = m.id AND dm.es_actual = 1;

    INSERT INTO ods_farmacia.log_etl (proceso, estado)
    VALUES ('sp_cargar_fact_produccion', 'COMPLETADO');
END$$

CREATE PROCEDURE IF NOT EXISTS sp_cargar_fact_compra_internacional()
BEGIN
    INSERT INTO Fact_Compra_Internacional (
        fecha_pedido_sk, fecha_recepcion_sk,
        proveedor_sk, medicamento_sk, bodega_sk,
        cantidad_pedida, cantidad_recibida,
        precio_unitario, monto_total, lead_time_dias,
        hubo_devolucion, cantidad_devuelta
    )
    SELECT
        CAST(DATE_FORMAT(pb.fecha_pedido, '%Y%m%d') AS UNSIGNED),
        IF(pb.fecha_entrega IS NULL, NULL,
           CAST(DATE_FORMAT(pb.fecha_entrega,'%Y%m%d') AS UNSIGNED)),
        dp.proveedor_sk,
        dm.medicamento_sk,
        db.bodega_sk,
        dpb.cantidad_solicitada,
        COALESCE(dpb.cantidad_enviada, 0),
        25.00,
        COALESCE(dpb.cantidad_enviada, 0) * 25.00,
        DATEDIFF(pb.fecha_entrega, pb.fecha_pedido),
        0, 0
    FROM ods_farmacia.Detalle_Pedido_Bodega dpb
    JOIN ods_farmacia.Pedido_Bodega pb ON dpb.id_pedido      = pb.id
    JOIN ods_farmacia.Medicamento   m  ON dpb.medicamento_id = m.id
    JOIN Dim_Proveedor   dp ON dp.proveedor_id   = pb.proveedor_id
    JOIN Dim_Medicamento dm ON dm.medicamento_id = m.id AND dm.es_actual = 1
    JOIN Dim_Bodega      db ON db.bodega_id      = pb.bodega_id;

    INSERT INTO ods_farmacia.log_etl (proceso, estado)
    VALUES ('sp_cargar_fact_compra_internacional', 'COMPLETADO');
END$$

CREATE PROCEDURE IF NOT EXISTS sp_ejecutar_etl_completo()
BEGIN
    CALL sp_cargar_dim_fecha();
    CALL sp_cargar_dimensiones();
    CALL sp_cargar_fact_venta();
    CALL sp_snapshot_inventario();
    CALL sp_cargar_fact_pedido_sucursal();
    CALL sp_cargar_fact_produccion();
    CALL sp_cargar_fact_compra_internacional();
    INSERT INTO ods_farmacia.log_etl (proceso, estado)
    VALUES ('sp_ejecutar_etl_completo', 'COMPLETADO');
END$$
DELIMITER ;
