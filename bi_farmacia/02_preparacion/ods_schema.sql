-- =============================================================
--  ODS - FARMACIA "ENFERMITO TE VES MÁS BONITO"
--  Operational Data Store - Script completo MySQL
--  Versión integradora: incluye tablas del diagrama + adiciones BI
-- =============================================================
CREATE DATABASE IF NOT EXISTS ods_farmacia
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE ods_farmacia;

SET FOREIGN_KEY_CHECKS = 0;
SET SQL_MODE = 'STRICT_TRANS_TABLES,NO_ZERO_IN_DATE,NO_ZERO_DATE,ERROR_FOR_DIVISION_BY_ZERO,NO_ENGINE_SUBSTITUTION';

-- =============================================================
--  BLOQUE 1: GEOGRAFÍA
-- =============================================================

CREATE TABLE IF NOT EXISTS Pais (
    id            INT           NOT NULL AUTO_INCREMENT,
    nombre        VARCHAR(100)  NOT NULL,
    nit           VARCHAR(30)   NULL,
    telefono      VARCHAR(20)   NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Departamento (
    id            INT           NOT NULL AUTO_INCREMENT,
    pais_id       INT           NOT NULL,
    nombre        VARCHAR(100)  NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_dep_pais FOREIGN KEY (pais_id) REFERENCES Pais (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Municipio (
    id                INT           NOT NULL AUTO_INCREMENT,
    departamento_id   INT           NOT NULL,
    nombre            VARCHAR(100)  NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_mun_dep FOREIGN KEY (departamento_id) REFERENCES Departamento (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 2: MEDICAMENTOS Y CATEGORÍAS
-- =============================================================

CREATE TABLE IF NOT EXISTS Categoria_Medicamento (
    id      INT          NOT NULL AUTO_INCREMENT,
    nombre  VARCHAR(100) NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Medicamento (
    id               INT           NOT NULL AUTO_INCREMENT,
    categoria_id     INT           NOT NULL,
    nombre           VARCHAR(150)  NOT NULL,
    presentacion     VARCHAR(100)  NULL,
    concentracion    VARCHAR(50)   NULL,
    requiere_receta  TINYINT(1)    NOT NULL DEFAULT 0,
    es_generico      TINYINT(1)    NOT NULL DEFAULT 0,
    es_propio        TINYINT(1)    NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_med_cat FOREIGN KEY (categoria_id) REFERENCES Categoria_Medicamento (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 3: PROVEEDORES
-- =============================================================

CREATE TABLE IF NOT EXISTS Tipo_Proveedor (
    id      INT          NOT NULL AUTO_INCREMENT,
    nombre  VARCHAR(80)  NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Proveedor (
    id                    INT           NOT NULL AUTO_INCREMENT,
    tipo_proveedor_id     INT           NOT NULL,
    pais_id               INT           NULL,
    nombre                VARCHAR(150)  NOT NULL,
    direccion             VARCHAR(250)  NULL,
    telefono              VARCHAR(30)   NULL,
    correo                VARCHAR(120)  NULL,
    esta_activo           TINYINT(1)    NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    CONSTRAINT fk_prov_tipo  FOREIGN KEY (tipo_proveedor_id) REFERENCES Tipo_Proveedor (id),
    CONSTRAINT fk_prov_pais  FOREIGN KEY (pais_id)           REFERENCES Pais (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 4: BODEGAS
-- =============================================================

CREATE TABLE IF NOT EXISTS Bodega (
    id            INT           NOT NULL AUTO_INCREMENT,
    municipio_id  INT           NOT NULL,
    nombre        VARCHAR(100)  NOT NULL,
    direccion     VARCHAR(250)  NULL,
    telefono      VARCHAR(30)   NULL,
    correo        VARCHAR(120)  NULL,
    esta_activa   TINYINT(1)    NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    CONSTRAINT fk_bod_mun FOREIGN KEY (municipio_id) REFERENCES Municipio (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 5: LOTES
-- =============================================================

CREATE TABLE IF NOT EXISTS Lote (
    id               INT           NOT NULL AUTO_INCREMENT,
    bodega_id        INT           NOT NULL,
    medicamento_id   INT           NOT NULL,
    codigo           VARCHAR(60)   NOT NULL,
    fecha_ingreso    DATE          NOT NULL,
    fecha_vencimiento DATE         NOT NULL,
    cantidad_inicial INT           NOT NULL DEFAULT 0,
    cantidad_actual  INT           NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_lote_bod FOREIGN KEY (bodega_id)      REFERENCES Bodega (id),
    CONSTRAINT fk_lote_med FOREIGN KEY (medicamento_id) REFERENCES Medicamento (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 6: PEDIDOS A BODEGA
-- =============================================================

CREATE TABLE IF NOT EXISTS Pedido_Bodega (
    id                       INT           NOT NULL AUTO_INCREMENT,
    bodega_id                INT           NOT NULL,
    proveedor_id             INT           NOT NULL,
    fecha_pedido             DATE          NOT NULL,
    fecha_entrega            DATE          NULL,
    dias_estimados_entrega   INT           NULL,
    estado_pedido            VARCHAR(40)   NOT NULL DEFAULT 'PENDIENTE',
    PRIMARY KEY (id),
    CONSTRAINT fk_pedbod_bod  FOREIGN KEY (bodega_id)    REFERENCES Bodega (id),
    CONSTRAINT fk_pedbod_prov FOREIGN KEY (proveedor_id) REFERENCES Proveedor (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Detalle_Pedido_Bodega (
    id                 INT  NOT NULL AUTO_INCREMENT,
    id_pedido          INT  NOT NULL,
    medicamento_id     INT  NOT NULL,
    cantidad_solicitada INT NOT NULL DEFAULT 0,
    cantidad_enviada    INT NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_detpedbod_ped FOREIGN KEY (id_pedido)      REFERENCES Pedido_Bodega (id),
    CONSTRAINT fk_detpedbod_med FOREIGN KEY (medicamento_id) REFERENCES Medicamento (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 7: DEVOLUCIONES A BODEGA
-- =============================================================

CREATE TABLE IF NOT EXISTS Motivo_Devolucion (
    id      INT          NOT NULL AUTO_INCREMENT,
    nombre  VARCHAR(120) NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Estado_Devolucion (
    id      INT          NOT NULL AUTO_INCREMENT,
    nombre  VARCHAR(80)  NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Devolucion_Bodega (
    id                    INT           NOT NULL AUTO_INCREMENT,
    pedido_sucursal_id    INT           NULL,
    motivo_devolucion_id  INT           NOT NULL,
    medicamento_id        INT           NOT NULL,
    lote_id               INT           NOT NULL,
    estado_devolucion_id  INT           NOT NULL,
    cantidad_devuelta     INT           NOT NULL DEFAULT 0,
    observaciones         TEXT          NULL,
    fecha_devolucion      DATE          NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_devbod_mot FOREIGN KEY (motivo_devolucion_id) REFERENCES Motivo_Devolucion (id),
    CONSTRAINT fk_devbod_med FOREIGN KEY (medicamento_id)       REFERENCES Medicamento (id),
    CONSTRAINT fk_devbod_lot FOREIGN KEY (lote_id)              REFERENCES Lote (id),
    CONSTRAINT fk_devbod_est FOREIGN KEY (estado_devolucion_id) REFERENCES Estado_Devolucion (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 8: FARMACIAS Y SUCURSALES
-- =============================================================

CREATE TABLE IF NOT EXISTS Farmacia (
    id      INT          NOT NULL AUTO_INCREMENT,
    nombre  VARCHAR(150) NOT NULL,
    nit     VARCHAR(30)  NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Region (
    id      INT          NOT NULL AUTO_INCREMENT,
    nombre  VARCHAR(80)  NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Sucursal (
    id            INT           NOT NULL AUTO_INCREMENT,
    farmacia_id   INT           NOT NULL,
    municipio_id  INT           NOT NULL,
    region_id     INT           NULL,
    nombre        VARCHAR(150)  NOT NULL,
    direccion     VARCHAR(250)  NULL,
    telefono      VARCHAR(30)   NULL,
    esta_activo   TINYINT(1)    NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    CONSTRAINT fk_suc_farm FOREIGN KEY (farmacia_id)  REFERENCES Farmacia (id),
    CONSTRAINT fk_suc_mun  FOREIGN KEY (municipio_id) REFERENCES Municipio (id),
    CONSTRAINT fk_suc_reg  FOREIGN KEY (region_id)    REFERENCES Region (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 9: INVENTARIO EN SUCURSAL
-- =============================================================

CREATE TABLE IF NOT EXISTS Inventario_Sucursal (
    id                   INT  NOT NULL AUTO_INCREMENT,
    sucursal_id          INT  NOT NULL,
    medicamento_id       INT  NOT NULL,
    lote_id              INT  NOT NULL,
    cantidad             INT  NOT NULL DEFAULT 0,
    fecha_actualizacion  DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_invsuc_suc FOREIGN KEY (sucursal_id)    REFERENCES Sucursal (id),
    CONSTRAINT fk_invsuc_med FOREIGN KEY (medicamento_id) REFERENCES Medicamento (id),
    CONSTRAINT fk_invsuc_lot FOREIGN KEY (lote_id)        REFERENCES Lote (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 10: CLIENTES
-- =============================================================

CREATE TABLE IF NOT EXISTS Cliente (
    id        INT          NOT NULL AUTO_INCREMENT,
    nit       VARCHAR(20)  NOT NULL,
    nombre    VARCHAR(150) NULL,
    telefono  VARCHAR(20)  NULL,
    correo    VARCHAR(120) NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uq_cliente_nit (nit)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 11: VENTAS
-- =============================================================

CREATE TABLE IF NOT EXISTS Venta (
    id           INT          NOT NULL AUTO_INCREMENT,
    sucursal_id  INT          NOT NULL,
    cliente_id   INT          NULL,
    nit_cliente  VARCHAR(20)  NULL,
    fecha_venta  DATETIME     NOT NULL,
    total_venta  DECIMAL(12,2) NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_vta_suc FOREIGN KEY (sucursal_id) REFERENCES Sucursal (id),
    CONSTRAINT fk_vta_cli FOREIGN KEY (cliente_id)  REFERENCES Cliente (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Detalle_Venta (
    id              INT            NOT NULL AUTO_INCREMENT,
    venta_id        INT            NOT NULL,
    medicamento_id  INT            NOT NULL,
    lote_id         INT            NOT NULL,
    cantidad        INT            NOT NULL DEFAULT 1,
    precio_unidad   DECIMAL(10,2)  NOT NULL,
    descuento       DECIMAL(5,2)   NOT NULL DEFAULT 0.00,
    PRIMARY KEY (id),
    CONSTRAINT fk_detvta_vta FOREIGN KEY (venta_id)       REFERENCES Venta (id),
    CONSTRAINT fk_detvta_med FOREIGN KEY (medicamento_id) REFERENCES Medicamento (id),
    CONSTRAINT fk_detvta_lot FOREIGN KEY (lote_id)        REFERENCES Lote (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 12: PEDIDOS DE SUCURSAL A BODEGA
-- =============================================================

CREATE TABLE IF NOT EXISTS Pedido_Sucursal (
    id                     INT          NOT NULL AUTO_INCREMENT,
    id_sucursal            INT          NOT NULL,
    id_bodega              INT          NOT NULL,
    fecha_pedido           DATE         NOT NULL,
    fecha_entrega          DATE         NULL,
    dias_estimados_entrega INT          NULL,
    estado_pedido          VARCHAR(40)  NOT NULL DEFAULT 'PENDIENTE',
    prioridad              VARCHAR(20)  NOT NULL DEFAULT 'NORMAL',
    PRIMARY KEY (id),
    CONSTRAINT fk_pedsuc_suc FOREIGN KEY (id_sucursal) REFERENCES Sucursal (id),
    CONSTRAINT fk_pedsuc_bod FOREIGN KEY (id_bodega)   REFERENCES Bodega (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Detalle_Pedido_Sucursal (
    id                   INT  NOT NULL AUTO_INCREMENT,
    id_pedido            INT  NOT NULL,
    medicamento_id       INT  NOT NULL,
    cantidad_solicitada  INT  NOT NULL DEFAULT 0,
    cantidad_enviada     INT  NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_detpedsuc_ped FOREIGN KEY (id_pedido)      REFERENCES Pedido_Sucursal (id),
    CONSTRAINT fk_detpedsuc_med FOREIGN KEY (medicamento_id) REFERENCES Medicamento (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 13: DISTRIBUCIÓN / LOGÍSTICA
-- =============================================================

CREATE TABLE IF NOT EXISTS Empleado (
    id            INT          NOT NULL AUTO_INCREMENT,
    sucursal_id   INT          NULL,
    bodega_id     INT          NULL,
    nombre        VARCHAR(150) NOT NULL,
    puesto        VARCHAR(80)  NULL,
    esta_activo   TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    CONSTRAINT fk_emp_suc FOREIGN KEY (sucursal_id) REFERENCES Sucursal (id),
    CONSTRAINT fk_emp_bod FOREIGN KEY (bodega_id)   REFERENCES Bodega (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Vehiculo (
    id             INT          NOT NULL AUTO_INCREMENT,
    placa          VARCHAR(15)  NOT NULL,
    tipo           VARCHAR(50)  NULL,
    capacidad_kg   DECIMAL(8,2) NULL,
    esta_activo    TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    UNIQUE KEY uq_vehiculo_placa (placa)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Distribucion (
    id                  INT          NOT NULL AUTO_INCREMENT,
    pedido_sucursal_id  INT          NOT NULL,
    vehiculo_id         INT          NOT NULL,
    empleado_piloto_id  INT          NOT NULL,
    fecha_salida        DATETIME     NULL,
    fecha_llegada       DATETIME     NULL,
    estado              VARCHAR(40)  NOT NULL DEFAULT 'PROGRAMADO',
    observaciones       TEXT         NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_dist_ped FOREIGN KEY (pedido_sucursal_id) REFERENCES Pedido_Sucursal (id),
    CONSTRAINT fk_dist_veh FOREIGN KEY (vehiculo_id)        REFERENCES Vehiculo (id),
    CONSTRAINT fk_dist_emp FOREIGN KEY (empleado_piloto_id) REFERENCES Empleado (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 14: LABORATORIOS Y PRODUCCIÓN
-- =============================================================

CREATE TABLE IF NOT EXISTS Laboratorio (
    id                  INT          NOT NULL AUTO_INCREMENT,
    proveedor_id        INT          NOT NULL,
    municipio_id        INT          NOT NULL,
    registro_sanitario  VARCHAR(60)  NULL,
    esta_activa         TINYINT(1)   NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    CONSTRAINT fk_lab_prov FOREIGN KEY (proveedor_id) REFERENCES Proveedor (id),
    CONSTRAINT fk_lab_mun  FOREIGN KEY (municipio_id) REFERENCES Municipio (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Medicamento_A_Producir (
    id              INT NOT NULL AUTO_INCREMENT,
    laboratorio_id  INT NOT NULL,
    medicamento_id  INT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_map_lab FOREIGN KEY (laboratorio_id) REFERENCES Laboratorio (id),
    CONSTRAINT fk_map_med FOREIGN KEY (medicamento_id) REFERENCES Medicamento (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Estado_Orden (
    id      INT          NOT NULL AUTO_INCREMENT,
    nombre  VARCHAR(80)  NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Orden_Produccion (
    id                 INT      NOT NULL AUTO_INCREMENT,
    laboratorio_id     INT      NOT NULL,
    estado_orden_id    INT      NOT NULL,
    fecha_inicio       DATE     NOT NULL,
    fecha_finalizacion DATE     NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_op_lab FOREIGN KEY (laboratorio_id)  REFERENCES Laboratorio (id),
    CONSTRAINT fk_op_est FOREIGN KEY (estado_orden_id) REFERENCES Estado_Orden (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Detalle_Orden_Produccion (
    id                   INT  NOT NULL AUTO_INCREMENT,
    orden_produccion_id  INT  NOT NULL,
    medicamento_id       INT  NOT NULL,
    cantidad_solicitada  INT  NOT NULL DEFAULT 0,
    cantidad_enviada     INT  NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_dop_op  FOREIGN KEY (orden_produccion_id) REFERENCES Orden_Produccion (id),
    CONSTRAINT fk_dop_med FOREIGN KEY (medicamento_id)      REFERENCES Medicamento (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 15: MAQUINARIA
-- =============================================================

CREATE TABLE IF NOT EXISTS Tipo_Maquinaria (
    id      INT          NOT NULL AUTO_INCREMENT,
    nombre  VARCHAR(80)  NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Maquinaria (
    id                  INT            NOT NULL AUTO_INCREMENT,
    laboratorio_id      INT            NOT NULL,
    tipo_maquinaria_id  INT            NOT NULL,
    estado_maquinaria_id INT           NULL,
    no_serie            VARCHAR(80)    NULL,
    nombre              VARCHAR(120)   NOT NULL,
    capacidad_por_hora  DECIMAL(10,2)  NULL,
    esta_activo         TINYINT(1)     NOT NULL DEFAULT 1,
    PRIMARY KEY (id),
    CONSTRAINT fk_maq_lab  FOREIGN KEY (laboratorio_id)     REFERENCES Laboratorio (id),
    CONSTRAINT fk_maq_tipo FOREIGN KEY (tipo_maquinaria_id) REFERENCES Tipo_Maquinaria (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Maquinaria_Empleada (
    id                INT  NOT NULL AUTO_INCREMENT,
    produccion_id     INT  NOT NULL,
    maquinaria_id     INT  NOT NULL,
    unidades_empleadas INT NOT NULL DEFAULT 0,
    tiempo_uso        DECIMAL(8,2) NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_maqemp_prod FOREIGN KEY (produccion_id) REFERENCES Orden_Produccion (id),
    CONSTRAINT fk_maqemp_maq  FOREIGN KEY (maquinaria_id) REFERENCES Maquinaria (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 16: MANTENIMIENTO
-- =============================================================

CREATE TABLE IF NOT EXISTS Tipo_Problema (
    id      INT          NOT NULL AUTO_INCREMENT,
    nombre  VARCHAR(80)  NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Mantenimiento (
    id                 INT            NOT NULL AUTO_INCREMENT,
    maquinaria_id      INT            NOT NULL,
    problema_id        INT            NOT NULL,
    descripcion        TEXT           NULL,
    costo              DECIMAL(10,2)  NULL,
    fecha_mantenimiento DATE          NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_mant_maq  FOREIGN KEY (maquinaria_id) REFERENCES Maquinaria (id),
    CONSTRAINT fk_mant_prob FOREIGN KEY (problema_id)   REFERENCES Tipo_Problema (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 17: MATERIA PRIMA
-- =============================================================

CREATE TABLE IF NOT EXISTS Materia_Prima (
    id           INT           NOT NULL AUTO_INCREMENT,
    nombre       VARCHAR(150)  NOT NULL,
    descripcion  TEXT          NULL,
    unidad       VARCHAR(40)   NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Inventario_Materia_Prima (
    id                    INT            NOT NULL AUTO_INCREMENT,
    laboratorio_id        INT            NOT NULL,
    materia_prima_id      INT            NOT NULL,
    cantidad              DECIMAL(12,3)  NOT NULL DEFAULT 0,
    unidad                VARCHAR(40)    NULL,
    costo_unitario        DECIMAL(10,4)  NULL,
    requiere_refrigerar   TINYINT(1)     NOT NULL DEFAULT 0,
    fecha_actualizacion   DATETIME       NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (id),
    CONSTRAINT fk_inmp_lab FOREIGN KEY (laboratorio_id)   REFERENCES Laboratorio (id),
    CONSTRAINT fk_inmp_mp  FOREIGN KEY (materia_prima_id) REFERENCES Materia_Prima (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Formula_Medicamento (
    id                INT            NOT NULL AUTO_INCREMENT,
    medicamento_id    INT            NOT NULL,
    materia_prima_id  INT            NOT NULL,
    cantidad          DECIMAL(12,4)  NOT NULL,
    unidad            VARCHAR(40)    NULL,
    observaciones     TEXT           NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_form_med FOREIGN KEY (medicamento_id)   REFERENCES Medicamento (id),
    CONSTRAINT fk_form_mp  FOREIGN KEY (materia_prima_id) REFERENCES Materia_Prima (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Materia_Prima_Utilizada (
    id                 INT            NOT NULL AUTO_INCREMENT,
    produccion_id      INT            NOT NULL,
    materia_prima_id   INT            NOT NULL,
    cantidad_utilizada DECIMAL(12,3)  NOT NULL DEFAULT 0,
    PRIMARY KEY (id),
    CONSTRAINT fk_mpu_prod FOREIGN KEY (produccion_id)     REFERENCES Orden_Produccion (id),
    CONSTRAINT fk_mpu_mp   FOREIGN KEY (materia_prima_id)  REFERENCES Materia_Prima (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 18: PRODUCCIÓN
-- =============================================================

CREATE TABLE IF NOT EXISTS Produccion (
    id                       INT  NOT NULL AUTO_INCREMENT,
    detalle_orden_prod_id    INT  NOT NULL,
    lote_producido_id        INT  NOT NULL,
    orden_produccion_id      INT  NOT NULL,
    estado_produccion_id     INT  NULL,
    fecha_finalizacion       DATE NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_prod_dop  FOREIGN KEY (detalle_orden_prod_id) REFERENCES Detalle_Orden_Produccion (id),
    CONSTRAINT fk_prod_lot  FOREIGN KEY (lote_producido_id)     REFERENCES Lote (id),
    CONSTRAINT fk_prod_op   FOREIGN KEY (orden_produccion_id)   REFERENCES Orden_Produccion (id)
) ENGINE=InnoDB;

-- =============================================================
--  BLOQUE 19: PAGOS
-- =============================================================

CREATE TABLE IF NOT EXISTS Tipo_Pago (
    id      INT          NOT NULL AUTO_INCREMENT,
    nombre  VARCHAR(60)  NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS Pagos (
    id           INT            NOT NULL AUTO_INCREMENT,
    tipo_pago    INT            NOT NULL,
    cantidad     DECIMAL(12,2)  NOT NULL,
    fecha_pago   DATE           NOT NULL,
    referencia_tipo  VARCHAR(40) NULL,
    referencia_id    INT         NULL,
    PRIMARY KEY (id),
    CONSTRAINT fk_pago_tipo FOREIGN KEY (tipo_pago) REFERENCES Tipo_Pago (id)
) ENGINE=InnoDB;

SET FOREIGN_KEY_CHECKS = 1;

-- =============================================================
--  TABLAS DE SISTEMA BI
-- =============================================================

CREATE TABLE IF NOT EXISTS alertas_bi (
    id              INT           NOT NULL AUTO_INCREMENT,
    tipo_alerta     VARCHAR(50)   NOT NULL,
    sucursal_sk     INT           NULL,
    medicamento_sk  INT           NULL,
    valor_actual    DECIMAL(10,2) NULL,
    umbral          DECIMAL(10,2) NULL,
    mensaje         TEXT          NULL,
    fecha_alerta    DATETIME      NOT NULL DEFAULT CURRENT_TIMESTAMP,
    atendida        TINYINT(1)    NOT NULL DEFAULT 0,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS log_etl (
    id               INT          NOT NULL AUTO_INCREMENT,
    proceso          VARCHAR(100) NOT NULL,
    fecha_ejecucion  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    estado           VARCHAR(20)  NOT NULL,
    mensaje          TEXT         NULL,
    filas_procesadas INT          NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS staging_errores (
    id               INT          NOT NULL AUTO_INCREMENT,
    tabla            VARCHAR(60)  NOT NULL,
    registro_id      INT          NULL,
    campo            VARCHAR(60)  NOT NULL,
    error            VARCHAR(250) NOT NULL,
    fecha_deteccion  DATETIME     NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY (id)
) ENGINE=InnoDB;
