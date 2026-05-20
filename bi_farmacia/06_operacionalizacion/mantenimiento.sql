-- ============================================================
--  MANTENIMIENTO — Events MySQL para ETL automatico
--  Crear en dw_farmacia despues de los procedimientos.
-- ============================================================
USE dw_farmacia;

SET GLOBAL event_scheduler = ON;

DROP EVENT IF EXISTS evt_etl_diario;
CREATE EVENT evt_etl_diario
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP + INTERVAL 1 DAY
DO CALL sp_ejecutar_etl_completo();

DROP EVENT IF EXISTS evt_snapshot_diario;
CREATE EVENT evt_snapshot_diario
ON SCHEDULE EVERY 1 DAY
STARTS CURRENT_TIMESTAMP + INTERVAL 23 HOUR
DO CALL sp_snapshot_inventario();
