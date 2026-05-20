-- ============================================================
--  DATA WAREHOUSE — dw_farmacia
--  Esquema estrella. 6 dimensiones + 5 tablas de hechos.
-- ============================================================

CREATE DATABASE IF NOT EXISTS dw_farmacia
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE dw_farmacia;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS Fact_Compra_Internacional;
DROP TABLE IF EXISTS Fact_Produccion_Laboratorio;
DROP TABLE IF EXISTS Fact_Pedido_Sucursal;
DROP TABLE IF EXISTS Fact_Inventario_Snapshot;
DROP TABLE IF EXISTS Fact_Venta;
DROP TABLE IF EXISTS Dim_Bodega;
DROP TABLE IF EXISTS Dim_Laboratorio;
DROP TABLE IF EXISTS Dim_Proveedor;
DROP TABLE IF EXISTS Dim_Sucursal;
DROP TABLE IF EXISTS Dim_Medicamento;
DROP TABLE IF EXISTS Dim_Fecha;

-- ------------------------------------------------------------
--  DIMENSION: Dim_Fecha
-- ------------------------------------------------------------
CREATE TABLE Dim_Fecha (
    fecha_sk        INT          NOT NULL,
    fecha           DATE         NOT NULL,
    anio            SMALLINT     NOT NULL,
    trimestre       TINYINT      NOT NULL,
    mes             TINYINT      NOT NULL,
    nombre_mes      VARCHAR(20)  NOT NULL,
    semana_anio     TINYINT      NOT NULL,
    dia_mes         TINYINT      NOT NULL,
    dia_semana      TINYINT      NOT NULL,
    nombre_dia      VARCHAR(15)  NOT NULL,
    es_fin_semana   TINYINT(1)   NOT NULL DEFAULT 0,
    es_feriado_gt   TINYINT(1)   NOT NULL DEFAULT 0,
    temporada       VARCHAR(20)  NULL,
    PRIMARY KEY (fecha_sk),
    INDEX idx_df_fecha (fecha),
    INDEX idx_df_anio_mes (anio, mes)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
--  DIMENSION: Dim_Medicamento  (SCD Tipo 2)
-- ------------------------------------------------------------
CREATE TABLE Dim_Medicamento (
    medicamento_sk      INT          NOT NULL AUTO_INCREMENT,
    medicamento_id      INT          NOT NULL,
    nombre              VARCHAR(150) NOT NULL,
    categoria           VARCHAR(100) NOT NULL,
    presentacion        VARCHAR(100) NULL,
    concentracion       VARCHAR(50)  NULL,
    requiere_receta     TINYINT(1)   NOT NULL DEFAULT 0,
    es_generico         TINYINT(1)   NOT NULL DEFAULT 0,
    es_propio           TINYINT(1)   NOT NULL DEFAULT 0,
    registro_sanitario  VARCHAR(60)  NULL,
    fecha_inicio_sk     INT          NOT NULL,
    fecha_fin_sk        INT          NULL,
    es_actual           TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (medicamento_sk),
    INDEX idx_dm_id     (medicamento_id),
    INDEX idx_dm_actual (es_actual)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
--  DIMENSION: Dim_Sucursal
-- ------------------------------------------------------------
CREATE TABLE Dim_Sucursal (
    sucursal_sk     INT          NOT NULL AUTO_INCREMENT,
    sucursal_id     INT          NOT NULL,
    nombre_sucursal VARCHAR(150) NOT NULL,
    municipio       VARCHAR(100) NOT NULL,
    departamento    VARCHAR(100) NOT NULL,
    region          VARCHAR(60)  NOT NULL,
    pais            VARCHAR(60)  NOT NULL DEFAULT 'Guatemala',
    latitud         DECIMAL(9,6) NULL,
    longitud        DECIMAL(9,6) NULL,
    esta_activa     TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (sucursal_sk),
    INDEX idx_ds_id     (sucursal_id),
    INDEX idx_ds_region (region)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
--  DIMENSION: Dim_Proveedor
-- ------------------------------------------------------------
CREATE TABLE Dim_Proveedor (
    proveedor_sk    INT          NOT NULL AUTO_INCREMENT,
    proveedor_id    INT          NOT NULL,
    nombre          VARCHAR(150) NOT NULL,
    tipo            VARCHAR(80)  NOT NULL,
    pais_origen     VARCHAR(100) NULL,
    esta_activo     TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (proveedor_sk),
    INDEX idx_dp_id (proveedor_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
--  DIMENSION: Dim_Laboratorio
-- ------------------------------------------------------------
CREATE TABLE Dim_Laboratorio (
    laboratorio_sk  INT          NOT NULL AUTO_INCREMENT,
    laboratorio_id  INT          NOT NULL,
    nombre          VARCHAR(150) NOT NULL,
    region          VARCHAR(60)  NOT NULL,
    municipio       VARCHAR(100) NOT NULL,
    esta_activa     TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (laboratorio_sk),
    INDEX idx_dl_id (laboratorio_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
--  DIMENSION: Dim_Bodega
-- ------------------------------------------------------------
CREATE TABLE Dim_Bodega (
    bodega_sk       INT          NOT NULL AUTO_INCREMENT,
    bodega_id       INT          NOT NULL,
    nombre          VARCHAR(100) NOT NULL,
    municipio       VARCHAR(100) NOT NULL,
    departamento    VARCHAR(100) NOT NULL,
    es_central      TINYINT(1)   NOT NULL DEFAULT 0,
    PRIMARY KEY (bodega_sk),
    INDEX idx_db_id (bodega_id)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
--  FACT: Fact_Venta
-- ------------------------------------------------------------
CREATE TABLE Fact_Venta (
    venta_sk              BIGINT        NOT NULL AUTO_INCREMENT,
    fecha_sk              INT           NOT NULL,
    sucursal_sk           INT           NOT NULL,
    medicamento_sk        INT           NOT NULL,
    cantidad              INT           NOT NULL DEFAULT 0,
    precio_unidad         DECIMAL(10,2) NOT NULL,
    descuento             DECIMAL(5,2)  NOT NULL DEFAULT 0.00,
    monto_bruto           DECIMAL(12,2) NOT NULL,
    monto_descuento       DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    monto_neto            DECIMAL(12,2) NOT NULL,
    costo_unitario        DECIMAL(10,4) NULL,
    margen_unitario       DECIMAL(10,4) NULL,
    es_venta_receta       TINYINT(1)    NOT NULL DEFAULT 0,
    es_medicamento_propio TINYINT(1)    NOT NULL DEFAULT 0,
    PRIMARY KEY (venta_sk),
    INDEX idx_fv_fecha      (fecha_sk),
    INDEX idx_fv_sucursal   (sucursal_sk),
    INDEX idx_fv_med        (medicamento_sk),
    INDEX idx_fv_fecha_suc  (fecha_sk, sucursal_sk),
    CONSTRAINT fk_fv_fecha  FOREIGN KEY (fecha_sk)       REFERENCES Dim_Fecha(fecha_sk),
    CONSTRAINT fk_fv_suc    FOREIGN KEY (sucursal_sk)    REFERENCES Dim_Sucursal(sucursal_sk),
    CONSTRAINT fk_fv_med    FOREIGN KEY (medicamento_sk) REFERENCES Dim_Medicamento(medicamento_sk)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
--  FACT: Fact_Inventario_Snapshot
-- ------------------------------------------------------------
CREATE TABLE Fact_Inventario_Snapshot (
    inventario_sk           BIGINT        NOT NULL AUTO_INCREMENT,
    fecha_sk                INT           NOT NULL,
    sucursal_sk             INT           NOT NULL,
    medicamento_sk          INT           NOT NULL,
    bodega_sk               INT           NOT NULL,
    cantidad_disponible     INT           NOT NULL DEFAULT 0,
    cantidad_reservada      INT           NOT NULL DEFAULT 0,
    cantidad_transito       INT           NOT NULL DEFAULT 0,
    dias_hasta_vencimiento  INT           NULL,
    dias_sin_movimiento     INT           NOT NULL DEFAULT 0,
    costo_inventario        DECIMAL(14,2) NULL,
    PRIMARY KEY (inventario_sk),
    INDEX idx_fi_fecha  (fecha_sk),
    INDEX idx_fi_suc    (sucursal_sk),
    INDEX idx_fi_med    (medicamento_sk),
    INDEX idx_fi_bodega (bodega_sk),
    CONSTRAINT fk_fi_fecha  FOREIGN KEY (fecha_sk)       REFERENCES Dim_Fecha(fecha_sk),
    CONSTRAINT fk_fi_suc    FOREIGN KEY (sucursal_sk)    REFERENCES Dim_Sucursal(sucursal_sk),
    CONSTRAINT fk_fi_med    FOREIGN KEY (medicamento_sk) REFERENCES Dim_Medicamento(medicamento_sk),
    CONSTRAINT fk_fi_bod    FOREIGN KEY (bodega_sk)      REFERENCES Dim_Bodega(bodega_sk)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
--  FACT: Fact_Pedido_Sucursal
-- ------------------------------------------------------------
CREATE TABLE Fact_Pedido_Sucursal (
    pedido_sk            BIGINT        NOT NULL AUTO_INCREMENT,
    fecha_pedido_sk      INT           NOT NULL,
    fecha_entrega_sk     INT           NULL,
    sucursal_sk          INT           NOT NULL,
    medicamento_sk       INT           NOT NULL,
    bodega_sk            INT           NOT NULL,
    cantidad_solicitada  INT           NOT NULL DEFAULT 0,
    cantidad_entregada   INT           NOT NULL DEFAULT 0,
    diferencia_cantidad  INT           NOT NULL DEFAULT 0,
    dias_ciclo_pedido    INT           NULL,
    costo_despacho       DECIMAL(10,2) NULL,
    prioridad            VARCHAR(20)   NOT NULL DEFAULT 'NORMAL',
    estado_final         VARCHAR(40)   NOT NULL DEFAULT 'PENDIENTE',
    es_entrega_completa  TINYINT(1)    NOT NULL DEFAULT 0,
    PRIMARY KEY (pedido_sk),
    INDEX idx_fps_fecha  (fecha_pedido_sk),
    INDEX idx_fps_suc    (sucursal_sk),
    INDEX idx_fps_med    (medicamento_sk),
    CONSTRAINT fk_fps_fecha FOREIGN KEY (fecha_pedido_sk) REFERENCES Dim_Fecha(fecha_sk),
    CONSTRAINT fk_fps_suc   FOREIGN KEY (sucursal_sk)     REFERENCES Dim_Sucursal(sucursal_sk),
    CONSTRAINT fk_fps_med   FOREIGN KEY (medicamento_sk)  REFERENCES Dim_Medicamento(medicamento_sk),
    CONSTRAINT fk_fps_bod   FOREIGN KEY (bodega_sk)       REFERENCES Dim_Bodega(bodega_sk)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
--  FACT: Fact_Produccion_Laboratorio
-- ------------------------------------------------------------
CREATE TABLE Fact_Produccion_Laboratorio (
    produccion_sk            BIGINT        NOT NULL AUTO_INCREMENT,
    fecha_inicio_sk          INT           NOT NULL,
    fecha_fin_sk             INT           NULL,
    laboratorio_sk           INT           NOT NULL,
    medicamento_sk           INT           NOT NULL,
    cantidad_planificada     INT           NOT NULL DEFAULT 0,
    cantidad_producida       INT           NOT NULL DEFAULT 0,
    rendimiento_pct          DECIMAL(5,2)  NULL,
    horas_maquina_usadas     DECIMAL(8,2)  NULL,
    dias_ciclo_produccion    INT           NULL,
    costo_materia_prima      DECIMAL(14,2) NULL,
    costo_total_produccion   DECIMAL(14,2) NULL,
    costo_unitario_producido DECIMAL(10,4) NULL,
    PRIMARY KEY (produccion_sk),
    INDEX idx_fpl_lab   (laboratorio_sk),
    INDEX idx_fpl_med   (medicamento_sk),
    INDEX idx_fpl_fecha (fecha_inicio_sk),
    CONSTRAINT fk_fpl_fecha FOREIGN KEY (fecha_inicio_sk) REFERENCES Dim_Fecha(fecha_sk),
    CONSTRAINT fk_fpl_lab   FOREIGN KEY (laboratorio_sk)  REFERENCES Dim_Laboratorio(laboratorio_sk),
    CONSTRAINT fk_fpl_med   FOREIGN KEY (medicamento_sk)  REFERENCES Dim_Medicamento(medicamento_sk)
) ENGINE=InnoDB;

-- ------------------------------------------------------------
--  FACT: Fact_Compra_Internacional
-- ------------------------------------------------------------
CREATE TABLE Fact_Compra_Internacional (
    compra_sk           BIGINT        NOT NULL AUTO_INCREMENT,
    fecha_pedido_sk     INT           NOT NULL,
    fecha_recepcion_sk  INT           NULL,
    proveedor_sk        INT           NOT NULL,
    medicamento_sk      INT           NOT NULL,
    bodega_sk           INT           NOT NULL,
    cantidad_pedida     INT           NOT NULL DEFAULT 0,
    cantidad_recibida   INT           NOT NULL DEFAULT 0,
    precio_unitario     DECIMAL(10,4) NOT NULL DEFAULT 0,
    monto_total         DECIMAL(14,2) NOT NULL DEFAULT 0,
    lead_time_dias      INT           NULL,
    hubo_devolucion     TINYINT(1)    NOT NULL DEFAULT 0,
    cantidad_devuelta   INT           NOT NULL DEFAULT 0,
    motivo_devolucion   VARCHAR(100)  NULL,
    PRIMARY KEY (compra_sk),
    INDEX idx_fci_prov  (proveedor_sk),
    INDEX idx_fci_med   (medicamento_sk),
    INDEX idx_fci_fecha (fecha_pedido_sk),
    CONSTRAINT fk_fci_fecha FOREIGN KEY (fecha_pedido_sk) REFERENCES Dim_Fecha(fecha_sk),
    CONSTRAINT fk_fci_prov  FOREIGN KEY (proveedor_sk)    REFERENCES Dim_Proveedor(proveedor_sk),
    CONSTRAINT fk_fci_med   FOREIGN KEY (medicamento_sk)  REFERENCES Dim_Medicamento(medicamento_sk),
    CONSTRAINT fk_fci_bod   FOREIGN KEY (bodega_sk)       REFERENCES Dim_Bodega(bodega_sk)
) ENGINE=InnoDB;

SET FOREIGN_KEY_CHECKS = 1;
