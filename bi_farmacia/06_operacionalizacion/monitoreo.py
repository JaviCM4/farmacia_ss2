"""
monitoreo.py — Estado del sistema BI
Uso: python 06_operacionalizacion/monitoreo.py
"""

import sys
import os
sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..'))

import mysql.connector
from mysql.connector import Error
from config import DB_ODS, DB_DW


def get_conn(cfg):
    return mysql.connector.connect(**cfg)


def separador(titulo=''):
    linea = '=' * 60
    if titulo:
        print(f"\n{linea}")
        print(f"  {titulo}")
        print(linea)
    else:
        print(linea)


def main():
    separador('MONITOREO DEL SISTEMA BI — FARMACIA')

    # 1. Ultimo ETL
    separador('1. Estado del ultimo ETL')
    try:
        conn = get_conn(DB_ODS)
        cur = conn.cursor(dictionary=True)
        cur.execute(
            "SELECT proceso, fecha_ejecucion, estado, mensaje, filas_procesadas "
            "FROM log_etl ORDER BY fecha_ejecucion DESC LIMIT 10"
        )
        rows = cur.fetchall()
        if rows:
            print(f"  {'Proceso':<40} {'Estado':<12} {'Filas':<8} {'Fecha'}")
            print(f"  {'-'*39} {'-'*11} {'-'*7} {'-'*19}")
            for r in rows:
                filas = str(r['filas_procesadas']) if r['filas_procesadas'] is not None else '-'
                fecha = str(r['fecha_ejecucion'])[:19]
                print(f"  {r['proceso']:<40} {r['estado']:<12} {filas:<8} {fecha}")
        else:
            print("  Sin registros de ETL.")
        cur.close(); conn.close()
    except Error as e:
        print(f"  [ERROR] {e}")

    # 2. Alertas activas
    separador('2. Alertas activas no atendidas')
    try:
        conn = get_conn(DB_ODS)
        cur = conn.cursor(dictionary=True)
        cur.execute(
            "SELECT tipo_alerta, COUNT(*) AS cantidad, MAX(fecha_alerta) AS ultima "
            "FROM alertas_bi WHERE atendida = 0 GROUP BY tipo_alerta ORDER BY cantidad DESC"
        )
        rows = cur.fetchall()
        if rows:
            print(f"  {'Tipo':<25} {'Cantidad':<10} {'Ultima alerta'}")
            print(f"  {'-'*24} {'-'*9} {'-'*19}")
            for r in rows:
                print(f"  {r['tipo_alerta']:<25} {r['cantidad']:<10} {str(r['ultima'])[:19]}")
        else:
            print("  Sin alertas activas.")
        cur.close(); conn.close()
    except Error as e:
        print(f"  [ERROR] {e}")

    # 3. Conteo de filas en tablas de hechos
    separador('3. Filas en tablas de hechos del DW')
    tablas_hechos = [
        'Fact_Venta', 'Fact_Inventario_Snapshot',
        'Fact_Pedido_Sucursal', 'Fact_Produccion_Laboratorio',
        'Fact_Compra_Internacional'
    ]
    try:
        conn = get_conn(DB_DW)
        cur = conn.cursor()
        for tabla in tablas_hechos:
            try:
                cur.execute(f"SELECT COUNT(*) FROM {tabla}")
                cnt = cur.fetchone()[0]
                print(f"  {tabla:<35} {cnt:>10,} filas")
            except Error as e:
                print(f"  {tabla:<35} ERROR: {e}")
        cur.close(); conn.close()
    except Error as e:
        print(f"  [ERROR] {e}")

    # 4. Verificar vistas
    separador('4. Verificacion de vistas del Data Mart')
    vistas = [
        'v_ventas_diarias', 'v_estacionalidad',
        'v_rotacion_inventario', 'v_logistica_pedidos',
        'v_produccion_laboratorio', 'v_make_vs_buy'
    ]
    try:
        conn = get_conn(DB_DW)
        cur = conn.cursor()
        for vista in vistas:
            try:
                cur.execute(f"SELECT COUNT(*) FROM {vista}")
                cnt = cur.fetchone()[0]
                estado = f"OK ({cnt:,} filas)"
            except Error:
                estado = "NO EXISTE o ERROR"
            print(f"  {vista:<35} {estado}")
        cur.close(); conn.close()
    except Error as e:
        print(f"  [ERROR] {e}")

    separador()
    print()


if __name__ == '__main__':
    main()
