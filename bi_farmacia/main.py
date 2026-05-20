"""
main.py — Orquestador completo del sistema BI
Farmacia "Enfermito te ves mas bonito"

Orden de ejecucion:
  1. Verificar conexion MySQL
  2. Crear ods_farmacia y ejecutar schema
  3. Crear dw_farmacia y ejecutar schema
  4. Ejecutar vistas analiticas
  5. Insertar datos ficticios
  6. Generar ventas estacionales (Python)
  7. Crear procedimientos ETL
  8. Crear triggers de alerta
  9. Llamar sp_ejecutar_etl_completo()
 10. Lanzar los 5 dashboards
"""

import os
import sys
import time
import subprocess
import threading
import importlib.util
import mysql.connector
from mysql.connector import Error

BASE_DIR = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, BASE_DIR)
from config import DB_HOST, DB_PORT, DB_USER, DB_PASSWORD, DB_ODS, DB_DW

# ---------------------------------------------------------------------------
# Utilidades de conexion
# ---------------------------------------------------------------------------

def get_connection(database=None, retries=3, delay=2):
    cfg = dict(host=DB_HOST, port=DB_PORT, user=DB_USER, password=DB_PASSWORD)
    if database:
        cfg['database'] = database
    for attempt in range(1, retries + 1):
        try:
            conn = mysql.connector.connect(**cfg)
            return conn
        except Error as e:
            print(f"  [WARN] Intento {attempt}/{retries} fallido: {e}")
            if attempt < retries:
                time.sleep(delay)
    raise RuntimeError("No se pudo conectar a MySQL despues de 3 intentos.")


def mysql_cli(args_extra, stdin_file=None):
    """
    Ejecuta mysql CLI con las credenciales del config.
    args_extra: lista de argumentos adicionales (ej. ['-D', 'ods_farmacia'])
    stdin_file: path a archivo SQL a redirigir como stdin
    """
    cmd = [
        'mysql',
        f'-h{DB_HOST}',
        f'-P{DB_PORT}',
        f'-u{DB_USER}',
        f'-p{DB_PASSWORD}',
        '--default-character-set=utf8mb4',
    ] + args_extra

    kwargs = {}
    if stdin_file:
        kwargs['stdin'] = open(stdin_file, 'r', encoding='utf-8')

    result = subprocess.run(
        cmd,
        capture_output=True,
        text=True,
        **kwargs
    )

    if stdin_file and 'stdin' in kwargs:
        kwargs['stdin'].close()

    # Ignorar el warning de password en stderr
    stderr = '\n'.join(
        l for l in result.stderr.splitlines()
        if 'password' not in l.lower() and l.strip()
    )
    if stderr:
        print(f"  [WARN] {stderr[:300]}")
    return result.returncode


def ejecutar_archivo_sql(ruta, database=None, label=""):
    """Carga un archivo SQL via mysql CLI."""
    args = []
    if database:
        args = ['-D', database]
    rc = mysql_cli(args, stdin_file=ruta)
    estado = "OK" if rc == 0 else f"codigo={rc}"
    print(f"    {label}: {estado}")
    return rc


# ---------------------------------------------------------------------------
# Paso 1: verificar conexion
# ---------------------------------------------------------------------------
print("=" * 60)
print("  SISTEMA BI — FARMACIA ENFERMITO TE VES MAS BONITO")
print("=" * 60)
print("\n[1] Verificando conexion a MySQL...")
conn_root = get_connection()
print("    Conexion exitosa.")
conn_root.close()

# ---------------------------------------------------------------------------
# Paso 2: ODS
# ---------------------------------------------------------------------------
print("\n[2] Creando base de datos ods_farmacia...")
conn = get_connection()
cur = conn.cursor()
cur.execute("CREATE DATABASE IF NOT EXISTS ods_farmacia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
conn.commit()
cur.close(); conn.close()

print("    Ejecutando ods_schema.sql...")
ejecutar_archivo_sql(
    os.path.join(BASE_DIR, '02_preparacion', 'ods_schema.sql'),
    database='ods_farmacia', label='ods_schema'
)

# ---------------------------------------------------------------------------
# Paso 3: DW
# ---------------------------------------------------------------------------
print("\n[3] Creando base de datos dw_farmacia...")
conn = get_connection()
cur = conn.cursor()
cur.execute("CREATE DATABASE IF NOT EXISTS dw_farmacia CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci")
conn.commit()
cur.close(); conn.close()

print("    Ejecutando dw_schema.sql...")
ejecutar_archivo_sql(
    os.path.join(BASE_DIR, '02_preparacion', 'dw_schema.sql'),
    database='dw_farmacia', label='dw_schema'
)

# ---------------------------------------------------------------------------
# Paso 4: Vistas
# ---------------------------------------------------------------------------
print("\n[4] Creando vistas analiticas (dm_vistas.sql)...")
ejecutar_archivo_sql(
    os.path.join(BASE_DIR, '02_preparacion', 'dm_vistas.sql'),
    database='dw_farmacia', label='dm_vistas'
)

# ---------------------------------------------------------------------------
# Paso 5: Datos ficticios
# ---------------------------------------------------------------------------
print("\n[5] Insertando datos ficticios (datos_ficticios.sql)...")
ejecutar_archivo_sql(
    os.path.join(BASE_DIR, '04_construccion', 'datos_ficticios.sql'),
    database='ods_farmacia', label='datos_ficticios'
)

# ---------------------------------------------------------------------------
# Paso 6: Ventas estacionales
# ---------------------------------------------------------------------------
print("\n[6] Generando ventas estacionales (generar_ventas.py)...")
try:
    spec = importlib.util.spec_from_file_location(
        "generar_ventas",
        os.path.join(BASE_DIR, '04_construccion', 'generar_ventas.py')
    )
    mod = importlib.util.module_from_spec(spec)
    spec.loader.exec_module(mod)
    mod.main()
    print("    Ventas generadas correctamente.")
except Exception as e:
    print(f"  [WARN] generar_ventas: {e}")

# ---------------------------------------------------------------------------
# Paso 7: Procedimientos ETL
# ---------------------------------------------------------------------------
print("\n[7] Creando procedimientos ETL (etl_procedures.sql)...")
ejecutar_archivo_sql(
    os.path.join(BASE_DIR, '04_construccion', 'etl_procedures.sql'),
    database='dw_farmacia', label='etl_procedures'
)

# ---------------------------------------------------------------------------
# Paso 8: Triggers
# ---------------------------------------------------------------------------
print("\n[8] Creando triggers de alerta (triggers_alertas.sql)...")
ejecutar_archivo_sql(
    os.path.join(BASE_DIR, '04_construccion', 'triggers_alertas.sql'),
    database='dw_farmacia', label='triggers_alertas'
)

# ---------------------------------------------------------------------------
# Paso 9: ETL completo
# ---------------------------------------------------------------------------
print("\n[9] Ejecutando ETL completo (sp_ejecutar_etl_completo)...")
try:
    conn = get_connection(database='dw_farmacia')
    cur = conn.cursor()
    cur.callproc('sp_ejecutar_etl_completo')
    conn.commit()
    cur.close(); conn.close()
    print("    ETL completado.")
except Error as e:
    print(f"  [WARN] ETL: {e}")

# ---------------------------------------------------------------------------
# Paso 10: Lanzar dashboards
# ---------------------------------------------------------------------------
print("\n[10] Lanzando dashboards...")

DASHBOARDS = [
    ('dashboard_ejecutivo',  'dashboard_ejecutivo.py',  8050),
    ('dashboard_ventas',     'dashboard_ventas.py',     8051),
    ('dashboard_inventario', 'dashboard_inventario.py', 8052),
    ('dashboard_logistica',  'dashboard_logistica.py',  8053),
    ('dashboard_produccion', 'dashboard_produccion.py', 8054),
]

comm_dir = os.path.join(BASE_DIR, '05_comunicacion')


def lanzar_dashboard(modname, filename, puerto):
    filepath = os.path.join(comm_dir, filename)
    try:
        spec = importlib.util.spec_from_file_location(modname, filepath)
        mod = importlib.util.module_from_spec(spec)
        spec.loader.exec_module(mod)
        mod.app.run(debug=False, port=puerto, host='0.0.0.0')
    except Exception as e:
        print(f"  [ERROR] Dashboard {modname} puerto {puerto}: {e}")


hilos = []
for modname, filename, puerto in DASHBOARDS:
    t = threading.Thread(
        target=lanzar_dashboard,
        args=(modname, filename, puerto),
        daemon=True
    )
    t.start()
    hilos.append(t)
    time.sleep(0.5)

# ---------------------------------------------------------------------------
# Paso 11: Resumen
# ---------------------------------------------------------------------------
print("\n" + "=" * 60)
print("  SISTEMA BI LISTO")
print("=" * 60)
print(f"  {'Dashboard':<25} {'URL':<35}")
print(f"  {'-'*24} {'-'*34}")
for modname, _, puerto in DASHBOARDS:
    nombre = modname.replace('dashboard_', '').capitalize()
    print(f"  {nombre:<25} http://localhost:{puerto}")
print("=" * 60)
print("\nPresiona ENTER para detener el sistema...\n")

try:
    input()
except KeyboardInterrupt:
    pass
