-- ============================================================
--  TRIGGERS Y ALERTAS
-- ============================================================
USE dw_farmacia;
DELIMITER $$

DROP TRIGGER IF EXISTS trg_alerta_stockout$$
CREATE TRIGGER trg_alerta_stockout
AFTER INSERT ON Fact_Inventario_Snapshot
FOR EACH ROW
BEGIN
    DECLARE v_ventas_diarias DECIMAL(10,2) DEFAULT 0;
    DECLARE v_dio            DECIMAL(10,2) DEFAULT 9999;

    SELECT COALESCE(SUM(fv.cantidad) / 30.0, 0)
    INTO v_ventas_diarias
    FROM Fact_Venta fv
    JOIN Dim_Fecha  f ON fv.fecha_sk = f.fecha_sk
    WHERE fv.sucursal_sk    = NEW.sucursal_sk
      AND fv.medicamento_sk = NEW.medicamento_sk
      AND f.fecha >= CURDATE() - INTERVAL 30 DAY;

    IF v_ventas_diarias > 0 THEN
        SET v_dio = NEW.cantidad_disponible / v_ventas_diarias;
    END IF;

    IF v_dio < 3 THEN
        INSERT INTO ods_farmacia.alertas_bi
            (tipo_alerta, sucursal_sk, medicamento_sk, valor_actual, umbral, mensaje)
        VALUES (
            'STOCKOUT_CRITICO', NEW.sucursal_sk, NEW.medicamento_sk,
            v_dio, 3.0,
            CONCAT('CRITICO: Stockout en ', ROUND(v_dio,1),
                   ' dias. Stock: ', NEW.cantidad_disponible, ' unidades.')
        );
    ELSEIF v_dio < 7 THEN
        INSERT INTO ods_farmacia.alertas_bi
            (tipo_alerta, sucursal_sk, medicamento_sk, valor_actual, umbral, mensaje)
        VALUES (
            'STOCKOUT_INMINENTE', NEW.sucursal_sk, NEW.medicamento_sk,
            v_dio, 7.0,
            CONCAT('ALERTA: Stockout en ', ROUND(v_dio,1),
                   ' dias. Stock: ', NEW.cantidad_disponible, ' unidades.')
        );
    END IF;
END$$

DROP TRIGGER IF EXISTS trg_alerta_vencimiento$$
CREATE TRIGGER trg_alerta_vencimiento
AFTER INSERT ON Fact_Inventario_Snapshot
FOR EACH ROW
BEGIN
    IF NEW.dias_hasta_vencimiento IS NOT NULL
       AND NEW.dias_hasta_vencimiento < 90
       AND NEW.cantidad_disponible > 0 THEN
        INSERT INTO ods_farmacia.alertas_bi
            (tipo_alerta, sucursal_sk, medicamento_sk, valor_actual, umbral, mensaje)
        VALUES (
            'VENCIMIENTO_PROXIMO', NEW.sucursal_sk, NEW.medicamento_sk,
            NEW.dias_hasta_vencimiento, 90.0,
            CONCAT('Lote vence en ', NEW.dias_hasta_vencimiento,
                   ' dias. Stock en riesgo: ', NEW.cantidad_disponible, ' unidades.')
        );
    END IF;
END$$
DELIMITER ;
