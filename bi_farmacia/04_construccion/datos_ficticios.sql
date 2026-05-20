-- ============================================================
--  DATOS FICTICIOS — ODS completo con patron estacional
--  Cubre enero 2023 - diciembre 2024 (2 anios completos).
-- ============================================================
USE ods_farmacia;

-- Limpiar datos previos para garantizar IDs consecutivos
SET FOREIGN_KEY_CHECKS = 0;
TRUNCATE TABLE Detalle_Venta;
TRUNCATE TABLE Venta;
TRUNCATE TABLE Inventario_Sucursal;
TRUNCATE TABLE Devolucion_Bodega;
TRUNCATE TABLE Distribucion;
TRUNCATE TABLE Detalle_Pedido_Sucursal;
TRUNCATE TABLE Pedido_Sucursal;
TRUNCATE TABLE Detalle_Pedido_Bodega;
TRUNCATE TABLE Pedido_Bodega;
TRUNCATE TABLE Maquinaria_Empleada;
TRUNCATE TABLE Mantenimiento;
TRUNCATE TABLE Maquinaria;
TRUNCATE TABLE Tipo_Maquinaria;
TRUNCATE TABLE Tipo_Problema;
TRUNCATE TABLE Materia_Prima_Utilizada;
TRUNCATE TABLE Detalle_Orden_Produccion;
TRUNCATE TABLE Orden_Produccion;
TRUNCATE TABLE Medicamento_A_Producir;
TRUNCATE TABLE Laboratorio;
TRUNCATE TABLE Inventario_Materia_Prima;
TRUNCATE TABLE Materia_Prima;
TRUNCATE TABLE Empleado;
TRUNCATE TABLE Produccion;
TRUNCATE TABLE Pagos;
TRUNCATE TABLE Tipo_Pago;
TRUNCATE TABLE Vehiculo;
TRUNCATE TABLE Estado_Orden;
TRUNCATE TABLE Cliente;
TRUNCATE TABLE Lote;
TRUNCATE TABLE Bodega;
TRUNCATE TABLE Sucursal;
TRUNCATE TABLE Farmacia;
TRUNCATE TABLE Proveedor;
TRUNCATE TABLE Tipo_Proveedor;
TRUNCATE TABLE Medicamento;
TRUNCATE TABLE Categoria_Medicamento;
TRUNCATE TABLE Region;
TRUNCATE TABLE Municipio;
TRUNCATE TABLE Departamento;
TRUNCATE TABLE Pais;
TRUNCATE TABLE Formula_Medicamento;
TRUNCATE TABLE Estado_Devolucion;
TRUNCATE TABLE Motivo_Devolucion;
TRUNCATE TABLE alertas_bi;
TRUNCATE TABLE log_etl;
TRUNCATE TABLE staging_errores;
SET FOREIGN_KEY_CHECKS = 1;

INSERT INTO Pais (nombre, nit, telefono) VALUES
  ('Guatemala','NA','502-2222-0000'),
  ('Mexico','RFC-MEX-001','52-55-1234-5678'),
  ('India','GSTIN-IND-01','91-11-2345-6789'),
  ('Alemania','DE-UST-00123','49-30-9876-5432'),
  ('Estados Unidos','EIN-US-44501','1-800-555-0100');

INSERT INTO Departamento (pais_id, nombre) VALUES
  (1,'Guatemala'),(1,'Quetzaltenango'),(1,'Escuintla'),
  (1,'Alta Verapaz'),(1,'Huehuetenango'),(1,'Chiquimula'),
  (1,'Peten'),(1,'Sacatepequez'),(1,'Zacapa'),(1,'Jalapa');

INSERT INTO Municipio (departamento_id, nombre) VALUES
  (1,'Guatemala'),(1,'Mixco'),(1,'Villa Nueva'),(1,'San Miguel Petapa'),
  (2,'Quetzaltenango'),(2,'Coatepeque'),(2,'San Marcos'),
  (3,'Escuintla'),(3,'Masagua'),(4,'Coban'),
  (6,'Chiquimula'),(9,'Zacapa'),(10,'Jalapa');

INSERT INTO Region (nombre) VALUES
  ('Metropolitana'),('Occidente'),('Oriente'),('Norte'),('Sur');

INSERT INTO Categoria_Medicamento (nombre) VALUES
  ('Analgesicos y Antipireticos'),('Antibioticos'),('Antiparasitarios'),
  ('Antidiabeticos'),('Antihipertensivos'),('Antihistaminicos'),
  ('Broncodilatadores'),('Antiinflamatorios'),('Vitaminas y Suplementos'),
  ('Antidiarreicos'),('Antivirales'),('Hormonas');

INSERT INTO Medicamento
  (categoria_id,nombre,presentacion,concentracion,requiere_receta,es_generico,es_propio) VALUES
  (1,'Paracetamol 500mg','Tableta','500mg',0,1,1),
  (1,'Ibuprofeno 400mg','Tableta','400mg',0,1,1),
  (2,'Amoxicilina 500mg','Capsula','500mg',1,1,1),
  (2,'Azitromicina 500mg','Tableta','500mg',1,1,0),
  (3,'Albendazol 400mg','Tableta','400mg',0,1,1),
  (3,'Metronidazol 250mg','Tableta','250mg',1,1,1),
  (4,'Metformina 850mg','Tableta','850mg',1,1,1),
  (4,'Glibenclamida 5mg','Tableta','5mg',1,1,0),
  (5,'Losartan 50mg','Tableta','50mg',1,1,1),
  (5,'Enalapril 10mg','Tableta','10mg',1,1,1),
  (6,'Loratadina 10mg','Tableta','10mg',0,1,1),
  (6,'Cetirizina 10mg','Tableta','10mg',0,1,0),
  (7,'Salbutamol 100mcg','Inhalador','100mcg',1,0,0),
  (8,'Diclofenaco 75mg','Inyectable','75mg',1,1,1),
  (9,'Vitamina C 1000mg','Tableta','1000mg',0,1,1),
  (10,'Sales de Rehidratacion Oral','Sobre','27.9g',0,1,1),
  (11,'Oseltamivir 75mg','Capsula','75mg',1,0,0),
  (12,'Levotiroxina 100mcg','Tableta','100mcg',1,1,1);

INSERT INTO Tipo_Proveedor (nombre) VALUES
  ('Farmaceutica Internacional'),('Distribuidor Regional'),
  ('Laboratorio Propio'),('Proveedor Materia Prima');

INSERT INTO Proveedor (tipo_proveedor_id,pais_id,nombre,correo,esta_activo) VALUES
  (1,3,'Sun Pharma Industries Ltd','ventas@sunpharma.com',1),
  (1,4,'Ratiopharm GmbH','export@ratiopharm.de',1),
  (1,5,'Pfizer International LLC','la@pfizer.com',1),
  (1,2,'Laboratorios Pisa SA','export@pisa.com.mx',1),
  (4,1,'Quimica Industrial GT','ventas@quimicagt.com',1),
  (4,1,'Insumos Farmaceuticos SA','info@insumosfgt.com',1);

INSERT INTO Farmacia (nombre, nit) VALUES ('Enfermito te ves mas bonito','1234567-8');

INSERT INTO Sucursal (farmacia_id,municipio_id,region_id,nombre,direccion,esta_activo) VALUES
  (1,1,1,'Sucursal Central Guatemala','6a Av 12-31 Zona 1',1),
  (1,2,1,'Sucursal Mixco','Blvd Los Proceres km 14.5',1),
  (1,3,1,'Sucursal Villa Nueva','CC Pradera Villa Nueva L-5',1),
  (1,5,2,'Sucursal Xela Centro','14 Av 3-52 Zona 1 Xela',1),
  (1,6,2,'Sucursal Coatepeque','2a Calle 4-10 Zona 1',1),
  (1,8,5,'Sucursal Escuintla','3a Av 5-22 Zona 2',1),
  (1,11,3,'Sucursal Chiquimula','3a Calle 7-30 Zona 1',1),
  (1,12,3,'Sucursal Zacapa','1a Av 8-15 Zona 1',1),
  (1,10,4,'Sucursal Coban','1a Calle 2-10 Zona 1 Coban',1),
  (1,4,1,'Sucursal San Miguel Petapa','Av Petapa 42-00 Zona 12',1);

INSERT INTO Bodega (municipio_id,nombre,direccion,esta_activa) VALUES
  (1,'Bodega Central Guatemala','Calzada Aguilar Batres 22-00 Z12',1);

INSERT INTO Lote (bodega_id,medicamento_id,codigo,fecha_ingreso,fecha_vencimiento,cantidad_inicial,cantidad_actual) VALUES
  (1,1,'LOT-2023-001','2023-01-15','2025-01-15',100000,42400),
  (1,1,'LOT-2024-001','2024-01-15','2026-01-15',80000,31200),
  (1,2,'LOT-2023-002','2023-02-20','2025-02-20',60000,18700),
  (1,3,'LOT-2023-003','2023-03-05','2025-09-05',40000,14200),
  (1,5,'LOT-2023-004','2023-07-12','2025-07-12',50000,29800),
  (1,6,'LOT-2023-005','2023-04-18','2025-04-18',30000,11100),
  (1,7,'LOT-2023-006','2023-05-22','2025-05-22',36000,13400),
  (1,9,'LOT-2023-007','2023-06-01','2025-06-01',44000,19600),
  (1,10,'LOT-2023-008','2023-08-01','2025-08-01',44000,27600),
  (1,11,'LOT-2024-002','2024-01-10','2026-01-10',70000,48900),
  (1,14,'LOT-2024-003','2024-02-14','2026-02-14',16000,10200),
  (1,15,'LOT-2024-004','2024-03-01','2026-03-01',120000,81300),
  (1,16,'LOT-2023-009','2023-01-20','2025-07-20',160000,82100),
  (1,4,'LOT-VENC-001','2023-06-01','2025-06-30',10000,3800),
  (1,8,'LOT-VENC-002','2023-07-15','2025-07-15',8000,2100),
  (1,18,'LOT-2023-010','2023-02-01','2025-02-01',30000,11400);

INSERT INTO Cliente (nit,nombre,telefono) VALUES
  ('1234567-8','Juan Carlos Perez Lopez','502-5555-0001'),
  ('9876543-2','Maria Elena Garcia Ramos','502-5555-0002'),
  ('1122334-5','Hospital General San Juan','502-2200-1001'),
  ('5566778-9','Clinica Santa Lucia SA','502-2200-1002'),
  ('CF','Consumidor Final',NULL);

INSERT INTO Estado_Orden (nombre) VALUES
  ('PLANIFICADA'),('EN_PROCESO'),('COMPLETADA'),('PAUSADA'),('CANCELADA');

INSERT INTO Tipo_Maquinaria (nombre) VALUES
  ('Tableteadora'),('Capsuladora'),('Mezcladora'),
  ('Envasadora'),('Liofilizadora'),('Etiquetadora');

INSERT INTO Tipo_Problema (nombre) VALUES
  ('Falla mecanica'),('Desgaste de pieza'),('Calibracion'),
  ('Mantenimiento preventivo'),('Falla electrica');

INSERT INTO Tipo_Pago (nombre) VALUES
  ('Transferencia bancaria'),('Cheque'),('Credito 30 dias'),
  ('Contado'),('Carta de credito');

INSERT INTO Vehiculo (placa,tipo,capacidad_kg,esta_activo) VALUES
  ('GTM-001','Camion 3.5t',3500,1),
  ('GTM-002','Camion 3.5t',3500,1),
  ('XEL-001','Furgoneta',1200,1),
  ('ORI-001','Pick-up',800,1),
  ('ESC-001','Furgoneta',1200,1);

INSERT INTO Empleado (sucursal_id,bodega_id,nombre,puesto,esta_activo) VALUES
  (NULL,1,'Carlos Mendez Lopez','Despachador',1),
  (NULL,1,'Pedro Juarez Soto','Piloto',1),
  (NULL,1,'Luis Perez Diaz','Piloto',1),
  (NULL,1,'Marco Gomez Ruiz','Auxiliar de carga',1),
  (NULL,1,'Ana Lopez Torres','Auxiliar de carga',1);

INSERT INTO Materia_Prima (nombre,descripcion,unidad) VALUES
  ('Paracetamol API','Principio activo paracetamol USP','kg'),
  ('Ibuprofeno API','Principio activo ibuprofeno BP','kg'),
  ('Amoxicilina API','Principio activo amoxicilina BP','kg'),
  ('Albendazol API','Principio activo albendazol USP','kg'),
  ('Metronidazol API','Principio activo metronidazol USP','kg'),
  ('Metformina HCl API','Principio activo metformina USP','kg'),
  ('Celulosa microcristalina','Excipiente tableta','kg'),
  ('Almidon de maiz','Excipiente disgregante','kg'),
  ('Estearato de magnesio','Lubricante tableta','kg'),
  ('Dioxido de silicio coloidal','Fluidizante','kg');

INSERT INTO Proveedor (tipo_proveedor_id,pais_id,nombre,correo,esta_activo) VALUES
  (3,1,'Laboratorio Propio Guatemala','lab@enfermito.gt',1);

INSERT INTO Laboratorio (proveedor_id,municipio_id,registro_sanitario,esta_activa) VALUES
  (7,1,'RSF-GT-2021-001',1);

INSERT INTO Medicamento_A_Producir (laboratorio_id,medicamento_id) VALUES
  (1,1),(1,2),(1,3),(1,5),(1,6),(1,7),(1,9),(1,10),(1,14),(1,15),(1,16),(1,18);

INSERT INTO Inventario_Materia_Prima
  (laboratorio_id,materia_prima_id,cantidad,unidad,costo_unitario,requiere_refrigerar) VALUES
  (1,1,850.500,'kg',45.0000,0),(1,2,420.250,'kg',62.0000,0),
  (1,3,310.000,'kg',180.0000,1),(1,4,550.750,'kg',38.0000,0),
  (1,5,290.000,'kg',42.0000,0),(1,6,680.500,'kg',28.0000,0),
  (1,7,2100.000,'kg',3.5000,0),(1,8,1800.000,'kg',2.8000,0),
  (1,9,450.000,'kg',8.2000,0),(1,10,120.000,'kg',22.0000,0);

INSERT INTO Formula_Medicamento (medicamento_id,materia_prima_id,cantidad,unidad) VALUES
  (1,1,0.5000,'g'),(1,7,0.1000,'g'),(1,8,0.0500,'g'),(1,9,0.0050,'g'),
  (2,2,0.4000,'g'),(2,7,0.1000,'g'),(2,8,0.0500,'g'),
  (3,3,0.5000,'g'),(3,7,0.1500,'g'),(3,9,0.0050,'g'),
  (5,4,0.4000,'g'),(5,7,0.1000,'g'),
  (6,5,0.2500,'g'),(6,7,0.1000,'g'),(6,9,0.0050,'g'),
  (7,6,0.8500,'g'),(7,7,0.1500,'g'),(7,9,0.0050,'g');

INSERT INTO Orden_Produccion (laboratorio_id,estado_orden_id,fecha_inicio,fecha_finalizacion) VALUES
  (1,3,'2023-01-05','2023-01-20'),(1,3,'2023-02-01','2023-02-18'),
  (1,3,'2023-03-05','2023-03-22'),(1,3,'2023-04-03','2023-04-18'),
  (1,3,'2023-05-02','2023-05-16'),(1,3,'2023-06-05','2023-06-20'),
  (1,3,'2023-07-03','2023-07-17'),(1,3,'2023-08-07','2023-08-21'),
  (1,3,'2023-09-04','2023-09-18'),(1,3,'2023-10-02','2023-10-16'),
  (1,3,'2023-11-06','2023-11-20'),(1,3,'2023-12-04','2023-12-18'),
  (1,3,'2024-01-08','2024-01-22'),(1,3,'2024-02-05','2024-02-19'),
  (1,3,'2024-03-04','2024-03-18'),(1,3,'2024-04-01','2024-04-15'),
  (1,3,'2024-05-06','2024-05-20'),(1,3,'2024-06-03','2024-06-17'),
  (1,3,'2024-07-01','2024-07-15'),(1,3,'2024-08-05','2024-08-19'),
  (1,3,'2024-09-02','2024-09-16'),(1,3,'2024-10-07','2024-10-21'),
  (1,3,'2024-11-04','2024-11-18'),(1,3,'2024-12-02','2024-12-16');

INSERT INTO Detalle_Orden_Produccion (orden_produccion_id,medicamento_id,cantidad_solicitada,cantidad_enviada) VALUES
  -- Paracetamol ~98% FACIL | Metformina ~97% BIEN
  (1,1,50000,49200),(1,7,18000,17500),
  -- Albendazol ~90% MODERADO | Metronidazol ~90% MODERADO
  (2,5,25000,22500),(2,6,15000,13500),
  -- Paracetamol ~98% | Losartan ~89% MODERADO
  (3,1,45000,44100),(3,9,22000,19580),
  -- Loratadina ~95% | Vitamina C ~98%
  (4,11,35000,33250),(4,15,60000,58800),
  -- Sales Rehidratacion ~99% MUY FACIL | Amoxicilina ~78% DIFICIL
  (5,16,80000,79200),(5,3,20000,15600),
  -- Paracetamol ~97% | Metronidazol ~90%
  (6,1,48000,46560),(6,6,16000,14400),
  -- Albendazol ~91% | Metformina ~97%
  (7,5,28000,25480),(7,7,19000,18430),
  -- Sales ~99% | Vitamina C ~98%
  (8,16,85000,84150),(8,15,65000,63700),
  -- Paracetamol ~97% | Amoxicilina ~77% DIFICIL
  (9,1,52000,50440),(9,3,22000,16940),
  -- Loratadina ~95% | Losartan ~91%
  (10,11,38000,36100),(10,9,24000,21840),
  -- Sales ~99% | Metronidazol ~91%
  (11,16,70000,69300),(11,6,17000,15470),
  -- Metformina ~96% | Vitamina C ~98%
  (12,7,20000,19200),(12,15,62000,60760),
  -- Paracetamol ~98.5% | Albendazol ~91%
  (13,1,55000,54175),(13,5,30000,27300),
  -- Sales ~99% | Amoxicilina ~76% DIFICIL
  (14,16,90000,89100),(14,3,24000,18240),
  -- Loratadina ~95% | Metformina ~97%
  (15,11,42000,39900),(15,7,21000,20370),
  -- Paracetamol ~97% | Losartan ~91%
  (16,1,50000,48500),(16,9,26000,23660),
  -- Albendazol ~92% | Metronidazol ~91%
  (17,5,32000,29440),(17,6,18000,16380),
  -- Sales ~99% | Vitamina C ~98%
  (18,16,88000,87120),(18,15,68000,66640),
  -- Paracetamol ~97% | Amoxicilina ~78% DIFICIL
  (19,1,53000,51410),(19,3,25000,19500),
  -- Loratadina ~95% | Losartan ~92%
  (20,11,44000,41800),(20,9,27000,24840),
  -- Sales ~99% | Metronidazol ~92%
  (21,16,92000,91080),(21,6,19000,17480),
  -- Metformina ~97% | Vitamina C ~98%
  (22,7,22000,21340),(22,15,70000,68600),
  -- Paracetamol ~98% | Albendazol ~92%
  (23,1,58000,56840),(23,5,34000,31280),
  -- Sales ~99% | Amoxicilina ~77% DIFICIL
  (24,16,95000,94050),(24,3,26000,20020);

INSERT INTO Maquinaria (laboratorio_id,tipo_maquinaria_id,no_serie,nombre,capacidad_por_hora,esta_activo) VALUES
  (1,1,'TAB-001','Tableteadora Fette 1200',120000,1),
  (1,1,'TAB-002','Tableteadora Korsch PH 230',80000,1),
  (1,2,'CAP-001','Capsuladora MG2 Planeta',60000,1),
  (1,3,'MEZ-001','Mezcladora Bohle PM 600',2000,1),
  (1,4,'ENV-001','Envasadora Marchesini MA 80',45000,1),
  (1,6,'ETQ-001','Etiquetadora Novexx XPA 93',25000,1);

INSERT INTO Maquinaria_Empleada (produccion_id,maquinaria_id,unidades_empleadas,tiempo_uso) VALUES
  (1,1,48500,8.5),(1,4,48500,2.0),(2,1,24200,6.0),(3,1,44000,8.0),
  (4,3,34200,7.5),(5,5,78500,12.0),(6,1,47000,8.2),(7,1,27300,6.5),
  (8,5,83200,12.5),(9,1,51000,8.8),(10,3,37100,7.8),(11,5,68900,10.5),
  (12,1,19600,5.0),(13,1,54000,9.0),(14,5,88500,13.0),(15,3,41200,8.5);

INSERT INTO Mantenimiento (maquinaria_id,problema_id,descripcion,costo,fecha_mantenimiento) VALUES
  (1,4,'Mantenimiento preventivo mensual tableteadora 1',850.00,'2023-02-28'),
  (2,4,'Mantenimiento preventivo mensual tableteadora 2',850.00,'2023-02-28'),
  (1,2,'Cambio de punzones desgastados',1250.00,'2023-06-15'),
  (4,3,'Calibracion de mezcladora',320.00,'2023-07-10'),
  (1,4,'Mantenimiento preventivo trimestral',850.00,'2023-09-30'),
  (3,1,'Falla en sistema de dosificacion capsuladora',2100.00,'2023-11-22'),
  (5,4,'Mantenimiento preventivo envasadora',1100.00,'2024-01-31'),
  (2,2,'Reemplazo de camones tableteadora 2',1800.00,'2024-04-18'),
  (1,4,'Mantenimiento preventivo semestral',850.00,'2024-06-28'),
  (6,5,'Falla sistema electrico etiquetadora',950.00,'2024-09-05');

INSERT INTO Pedido_Bodega (bodega_id,proveedor_id,fecha_pedido,fecha_entrega,dias_estimados_entrega,estado_pedido) VALUES
  (1,1,'2023-01-10','2023-02-20',40,'RECIBIDO'),
  (1,2,'2023-03-15','2023-04-28',44,'RECIBIDO'),
  (1,3,'2023-06-01','2023-07-18',47,'RECIBIDO'),
  (1,4,'2023-08-20','2023-09-25',36,'RECIBIDO'),
  (1,1,'2023-10-10','2023-11-22',43,'RECIBIDO'),
  (1,2,'2024-01-08','2024-02-20',43,'RECIBIDO'),
  (1,3,'2024-03-12','2024-04-25',44,'RECIBIDO'),
  (1,1,'2024-06-05','2024-07-18',43,'RECIBIDO'),
  (1,4,'2024-09-10','2024-10-22',42,'RECIBIDO'),
  (1,2,'2024-11-05','2024-12-18',43,'RECIBIDO');

INSERT INTO Detalle_Pedido_Bodega (id_pedido,medicamento_id,cantidad_solicitada,cantidad_enviada) VALUES
  (1,4,20000,19500),(1,13,8000,7800),(1,17,5000,4900),
  (2,4,18000,17500),(2,12,25000,24600),(2,8,10000,9700),
  (3,13,10000,9800),(3,17,6000,5900),(3,4,22000,21500),
  (4,8,12000,11800),(4,12,28000,27500),
  (5,4,20000,19700),(5,13,9000,8800),
  (6,4,22000,21600),(6,17,7000,6900),(6,12,30000,29400),
  (7,13,11000,10800),(7,8,14000,13700),
  (8,4,24000,23500),(8,13,10000,9800),
  (9,12,32000,31500),(9,8,15000,14700),
  (10,4,26000,25600),(10,17,8000,7900);

INSERT INTO Pedido_Sucursal (id_sucursal,id_bodega,fecha_pedido,fecha_entrega,dias_estimados_entrega,estado_pedido,prioridad) VALUES
  (1,1,'2023-01-20','2023-01-28',8,'CERRADO','NORMAL'),
  (2,1,'2023-01-22','2023-01-29',7,'CERRADO','NORMAL'),
  (3,1,'2023-02-05','2023-02-09',4,'CERRADO','ALTA'),
  (4,1,'2023-02-10','2023-02-21',11,'CERRADO','NORMAL'),
  (5,1,'2023-03-01','2023-03-10',9,'CERRADO','NORMAL'),
  (6,1,'2023-03-15','2023-03-20',5,'CERRADO','ALTA'),
  (7,1,'2023-04-01','2023-04-13',12,'CERRADO','NORMAL'),
  (8,1,'2023-04-20','2023-04-30',10,'CERRADO','NORMAL'),
  (9,1,'2023-05-10','2023-05-11',1,'CERRADO','URGENTE'),
  (10,1,'2023-05-25','2023-06-07',13,'CERRADO','NORMAL'),
  (1,1,'2023-06-01','2023-06-05',4,'CERRADO','ALTA'),
  (2,1,'2023-06-15','2023-06-23',8,'CERRADO','NORMAL'),
  (3,1,'2023-07-01','2023-07-02',1,'CERRADO','URGENTE'),
  (4,1,'2023-07-20','2023-07-25',5,'CERRADO','ALTA'),
  (5,1,'2023-08-05','2023-08-14',9,'CERRADO','NORMAL'),
  (6,1,'2023-08-20','2023-08-31',11,'CERRADO','NORMAL'),
  (7,1,'2023-09-10','2023-09-14',4,'CERRADO','ALTA'),
  (8,1,'2023-09-25','2023-10-05',10,'CERRADO','NORMAL'),
  (9,1,'2023-10-10','2023-10-22',12,'CERRADO','NORMAL'),
  (10,1,'2023-10-25','2023-11-03',9,'CERRADO','NORMAL'),
  (1,1,'2023-11-05','2023-11-08',3,'CERRADO','ALTA'),
  (2,1,'2023-11-20','2023-11-27',7,'CERRADO','NORMAL'),
  (3,1,'2023-12-05','2023-12-15',10,'CERRADO','NORMAL'),
  (4,1,'2023-12-20','2023-12-25',5,'CERRADO','ALTA'),
  (5,1,'2024-01-10','2024-01-18',8,'CERRADO','NORMAL'),
  (6,1,'2024-01-25','2024-02-05',11,'CERRADO','NORMAL'),
  (7,1,'2024-02-08','2024-02-12',4,'CERRADO','ALTA'),
  (8,1,'2024-02-22','2024-03-06',13,'CERRADO','NORMAL'),
  (9,1,'2024-03-07','2024-03-08',1,'CERRADO','URGENTE'),
  (10,1,'2024-03-22','2024-04-03',12,'CERRADO','NORMAL'),
  (1,1,'2024-04-05','2024-04-12',7,'CERRADO','NORMAL'),
  (2,1,'2024-04-20','2024-04-24',4,'CERRADO','ALTA'),
  (3,1,'2024-05-08','2024-05-17',9,'CERRADO','NORMAL'),
  (4,1,'2024-05-22','2024-06-03',12,'CERRADO','NORMAL'),
  (5,1,'2024-06-06','2024-06-08',2,'CERRADO','URGENTE'),
  (6,1,'2024-06-20','2024-06-25',5,'CERRADO','ALTA'),
  (7,1,'2024-07-04','2024-07-15',11,'CERRADO','NORMAL'),
  (8,1,'2024-07-18','2024-07-28',10,'CERRADO','NORMAL'),
  (9,1,'2024-08-02','2024-08-06',4,'CERRADO','ALTA'),
  (10,1,'2024-08-16','2024-08-29',13,'CERRADO','NORMAL'),
  (1,1,'2024-09-01','2024-09-07',6,'CERRADO','NORMAL'),
  (2,1,'2024-09-15','2024-09-22',7,'CERRADO','NORMAL'),
  (3,1,'2024-10-01','2024-10-05',4,'CERRADO','ALTA'),
  (4,1,'2024-10-15','2024-10-29',14,'CERRADO','NORMAL'),
  (5,1,'2024-11-01','2024-11-10',9,'CERRADO','NORMAL'),
  (6,1,'2024-11-15','2024-11-23',8,'CERRADO','NORMAL'),
  (7,1,'2024-12-01','2024-12-06',5,'CERRADO','ALTA'),
  (8,1,'2024-12-15','2024-12-29',14,'CERRADO','NORMAL');

INSERT INTO Detalle_Pedido_Sucursal (id_pedido,medicamento_id,cantidad_solicitada,cantidad_enviada) VALUES
  -- Suc1 Central Guatemala fill ~99%
  (1,1,2000,1980),(1,11,1500,1490),(1,16,3000,2970),
  -- Suc2 Mixco fill ~97%
  (2,1,1800,1750),(2,11,1200,1165),(2,16,2500,2425),
  -- Suc3 Villa Nueva fill ~91%
  (3,1,2200,2000),(3,5,1000,910),(3,16,3500,3185),
  -- Suc4 Xela fill ~84%
  (4,7,800,672),(4,9,600,505),(4,11,1000,840),
  -- Suc5 Coatepeque fill ~88%
  (5,1,2000,1760),(5,6,800,704),(5,16,2800,2465),
  -- Suc6 Escuintla fill ~77%
  (6,1,1900,1465),(6,11,1100,848),(6,16,2600,2003),
  -- Suc7 Chiquimula fill ~72%
  (7,5,1200,864),(7,6,900,648),(7,16,3200,2305),
  -- Suc8 Zacapa fill ~80%
  (8,1,2100,1680),(8,7,700,560),(8,16,2900,2320),
  -- Suc9 Coban URGENTE fill ~96%
  (9,16,4000,3840),(9,5,1500,1440),(9,6,1200,1152),
  -- Suc10 Petapa fill ~85%
  (10,1,1800,1530),(10,11,1000,850),(10,16,2500,2125),
  -- Suc1 ALTA ~99%
  (11,16,4500,4455),(11,5,1800,1784),(11,6,1400,1386),
  -- Suc2 NORMAL ~97%
  (12,1,2200,2135),(12,11,1300,1260),(12,16,3100,3010),
  -- Suc3 URGENTE ~94%
  (13,16,5000,4700),(13,5,2000,1880),(13,6,1600,1504),
  -- Suc4 ALTA ~87%
  (14,16,4800,4176),(14,5,1900,1653),(14,6,1500,1305),
  -- Suc5 NORMAL ~89%
  (15,16,3500,3115),(15,6,1300,1157),(15,1,2000,1780),
  -- Suc6 NORMAL ~75%
  (16,1,1900,1425),(16,11,1100,825),(16,16,2700,2025),
  -- Suc7 ALTA ~74%
  (17,16,4200,3108),(17,5,1700,1258),(17,6,1300,962),
  -- Suc8 NORMAL ~82%
  (18,1,2100,1722),(18,11,1200,984),(18,16,2900,2378),
  -- Suc9 NORMAL ~80%
  (19,1,2000,1600),(19,11,1000,800),(19,7,800,640),
  -- Suc10 NORMAL ~87%
  (20,1,1800,1566),(20,9,700,609),(20,16,2500,2175),
  -- Suc1 ALTA ~98%
  (21,11,2000,1960),(21,15,3000,2940),(21,16,3000,2940),
  -- Suc2 NORMAL ~96%
  (22,1,2200,2112),(22,11,1300,1248),(22,16,3100,2977),
  -- Suc3 NORMAL ~90%
  (23,1,2300,2070),(23,7,900,810),(23,16,3200,2880),
  -- Suc4 ALTA ~83%
  (24,11,1800,1494),(24,15,2800,2324),(24,16,3500,2905),
  -- Suc5 NORMAL ~91%
  (25,1,2000,1820),(25,11,1100,1001),(25,16,2800,2548),
  -- Suc6 NORMAL ~78%
  (26,1,1900,1482),(26,9,800,624),(26,16,2600,2028),
  -- Suc7 ALTA ~73%
  (27,16,4000,2920),(27,5,1500,1095),(27,6,1200,876),
  -- Suc8 NORMAL ~81%
  (28,1,2200,1782),(28,11,1300,1053),(28,16,3000,2430),
  -- Suc9 URGENTE ~95%
  (29,16,5200,4940),(29,5,2100,1995),(29,6,1700,1615),
  -- Suc10 NORMAL ~86%
  (30,1,2000,1720),(30,11,1000,860),(30,16,2900,2494),
  -- Suc1 NORMAL ~99%
  (31,1,2100,2079),(31,7,800,792),(31,11,1200,1188),
  -- Suc2 ALTA ~97%
  (32,11,2100,2037),(32,15,3200,3104),(32,16,3200,3104),
  -- Suc3 NORMAL ~92%
  (33,16,4800,4416),(33,5,1900,1748),(33,6,1500,1380),
  -- Suc4 NORMAL ~82%
  (34,1,2200,1804),(34,11,1300,1066),(34,16,3100,2542),
  -- Suc5 URGENTE ~97%
  (35,16,5500,5335),(35,5,2200,2134),(35,6,1800,1746),
  -- Suc6 ALTA ~79%
  (36,16,5300,4187),(36,5,2100,1659),(36,6,1700,1343),
  -- Suc7 NORMAL ~71%
  (37,16,4200,2982),(37,6,1400,994),(37,1,2000,1420),
  -- Suc8 NORMAL ~83%
  (38,1,2000,1660),(38,11,1200,996),(38,16,2800,2324),
  -- Suc9 ALTA ~93%
  (39,16,4600,4278),(39,5,1900,1767),(39,6,1500,1395),
  -- Suc10 NORMAL ~84%
  (40,1,2100,1764),(40,11,1100,924),(40,16,3000,2520),
  -- Suc1 NORMAL ~100%
  (41,1,2200,2200),(41,9,900,900),(41,16,3100,3100),
  -- Suc2 NORMAL ~98%
  (42,1,2000,1960),(42,11,1200,1177),(42,16,2900,2842),
  -- Suc3 ALTA ~92%
  (43,11,2200,2024),(43,15,3400,3128),(43,16,3300,3036),
  -- Suc4 NORMAL ~80%
  (44,1,2300,1840),(44,11,1300,1040),(44,16,3200,2560),
  -- Suc5 NORMAL ~90%
  (45,11,2000,1800),(45,15,3200,2880),(45,16,3000,2700),
  -- Suc6 NORMAL ~76%
  (46,1,2100,1596),(46,11,1100,836),(46,16,2800,2128),
  -- Suc7 ALTA ~74%
  (47,11,2300,1702),(47,15,3500,2590),(47,16,3400,2516),
  -- Suc8 NORMAL ~78%
  (48,1,2200,1716),(48,11,1200,936),(48,16,3100,2418);

INSERT INTO Distribucion (pedido_sucursal_id,vehiculo_id,empleado_piloto_id,fecha_salida,fecha_llegada,estado) VALUES
  (1,1,2,'2023-01-22 07:00:00','2023-01-22 09:30:00','ENTREGADO'),
  (2,2,3,'2023-01-24 07:00:00','2023-01-24 09:00:00','ENTREGADO'),
  (3,1,2,'2023-02-07 07:00:00','2023-02-07 11:00:00','ENTREGADO'),
  (4,3,3,'2023-02-13 07:00:00','2023-02-13 13:00:00','ENTREGADO'),
  (5,2,2,'2023-03-03 07:00:00','2023-03-03 10:00:00','ENTREGADO'),
  (6,1,3,'2023-03-17 07:00:00','2023-03-17 10:30:00','ENTREGADO'),
  (7,4,2,'2023-04-03 07:00:00','2023-04-03 13:30:00','ENTREGADO'),
  (8,5,3,'2023-04-22 07:00:00','2023-04-22 13:00:00','ENTREGADO'),
  (9,1,2,'2023-05-12 07:00:00','2023-05-12 11:00:00','ENTREGADO'),
  (10,2,3,'2023-05-27 07:00:00','2023-05-27 09:00:00','ENTREGADO');

INSERT INTO Inventario_Sucursal (sucursal_id,medicamento_id,lote_id,cantidad,fecha_actualizacion) VALUES
  (1,1,1,3200,'2024-12-01 10:00:00'),(1,1,2,2800,'2024-12-01 10:00:00'),
  (1,11,10,4200,'2024-12-01 10:00:00'),(1,16,13,6800,'2024-12-01 10:00:00'),
  (1,7,7,1200,'2024-12-01 10:00:00'),(1,9,8,1800,'2024-12-01 10:00:00'),
  (2,1,1,2800,'2024-12-01 10:00:00'),(2,11,10,3600,'2024-12-01 10:00:00'),
  (2,16,13,5900,'2024-12-01 10:00:00'),(2,7,7,1000,'2024-12-01 10:00:00'),
  (3,1,2,3100,'2024-12-01 10:00:00'),(3,11,10,4000,'2024-12-01 10:00:00'),
  (3,16,13,6200,'2024-12-01 10:00:00'),(3,5,5,2100,'2024-12-01 10:00:00'),
  (4,7,7,900,'2024-12-01 10:00:00'),(4,9,8,1500,'2024-12-01 10:00:00'),
  (4,11,10,3200,'2024-12-01 10:00:00'),(4,16,13,5100,'2024-12-01 10:00:00'),
  (5,1,1,2600,'2024-12-01 10:00:00'),(5,16,13,5500,'2024-12-01 10:00:00'),
  (6,1,2,2700,'2024-12-01 10:00:00'),(6,16,13,5700,'2024-12-01 10:00:00'),
  (7,5,5,1800,'2024-12-01 10:00:00'),(7,6,6,900,'2024-12-01 10:00:00'),
  (7,16,13,4800,'2024-12-01 10:00:00'),
  (8,5,5,1600,'2024-12-01 10:00:00'),(8,6,6,800,'2024-12-01 10:00:00'),
  (8,16,13,4500,'2024-12-01 10:00:00'),
  (9,7,7,700,'2024-12-01 10:00:00'),(9,9,8,1100,'2024-12-01 10:00:00'),
  (9,16,13,3900,'2024-12-01 10:00:00'),
  (10,1,1,2500,'2024-12-01 10:00:00'),(10,11,10,3000,'2024-12-01 10:00:00'),
  (10,16,13,5200,'2024-12-01 10:00:00');

INSERT INTO Motivo_Devolucion (nombre) VALUES
  ('Producto danado'),('Fecha de vencimiento proxima'),
  ('Error en pedido'),('Sobrante de inventario'),('Producto defectuoso');

INSERT INTO Estado_Devolucion (nombre) VALUES
  ('PENDIENTE'),('APROBADA'),('RECHAZADA'),('COMPLETADA');

INSERT INTO Devolucion_Bodega
  (motivo_devolucion_id,medicamento_id,lote_id,estado_devolucion_id,
   cantidad_devuelta,observaciones,fecha_devolucion) VALUES
  (2,14,11,4,150,'Lote por vencer en 45 dias','2024-06-15'),
  (2,8,15,4,80,'Lote por vencer en 60 dias','2024-07-20'),
  (1,3,4,4,200,'Empaque danado en transporte','2024-03-10'),
  (4,1,1,4,500,'Exceso de stock en sucursal Xela','2024-08-05'),
  (3,6,6,4,300,'Error en cantidad enviada','2024-05-12');

INSERT INTO Produccion
  (detalle_orden_prod_id,lote_producido_id,orden_produccion_id,
   estado_produccion_id,fecha_finalizacion) VALUES
  (1,1,1,3,'2023-01-20'),(2,7,1,3,'2023-01-20'),
  (3,5,2,3,'2023-02-18'),(4,6,2,3,'2023-02-18'),
  (5,1,3,3,'2023-03-22'),(6,8,3,3,'2023-03-22'),
  (7,10,4,3,'2023-04-18'),(8,12,4,3,'2023-04-18'),
  (9,13,5,3,'2023-05-16'),(10,4,5,3,'2023-05-16'),
  (11,1,6,3,'2023-06-20'),(12,6,6,3,'2023-06-20'),
  (13,5,7,3,'2023-07-17'),(14,7,7,3,'2023-07-17'),
  (15,13,8,3,'2023-08-21'),(16,12,8,3,'2023-08-21');

INSERT INTO Pagos (tipo_pago,cantidad,fecha_pago,referencia_tipo,referencia_id) VALUES
  (5,487500.00,'2023-02-22','PEDIDO_BODEGA',1),
  (5,437500.00,'2023-04-30','PEDIDO_BODEGA',2),
  (5,487000.00,'2023-07-20','PEDIDO_BODEGA',3),
  (5,298000.00,'2023-09-27','PEDIDO_BODEGA',4),
  (5,492500.00,'2023-11-24','PEDIDO_BODEGA',5),
  (1,850.00,'2023-02-28','MANTENIMIENTO',1),
  (1,1250.00,'2023-06-17','MANTENIMIENTO',3),
  (1,2100.00,'2023-11-25','MANTENIMIENTO',6),
  (1,1100.00,'2024-02-02','MANTENIMIENTO',7);
