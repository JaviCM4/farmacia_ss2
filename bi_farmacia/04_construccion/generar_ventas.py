"""
Script Python que genera 2 anios de ventas (2023-2024)
con patron estacional usando pandas y lo inserta en MySQL.
Ejecutar DESPUES de datos_ficticios.sql.
"""

import pandas as pd
import numpy as np
import mysql.connector
import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from config import DB_ODS

# Multiplicadores estacionales por medicamento_id y mes
ESTACIONALIDAD = {
    16: {1:0.8,2:0.8,3:1.0,4:1.0,5:1.5,6:2.5,7:3.0,8:3.0,9:2.5,10:1.5,11:0.9,12:0.8},  # SRO
    5:  {1:0.7,2:0.7,3:0.9,4:1.0,5:1.2,6:2.0,7:2.5,8:2.5,9:2.0,10:1.2,11:0.8,12:0.7},  # Albendazol
    6:  {1:0.8,2:0.8,3:1.0,4:1.0,5:1.3,6:2.0,7:2.5,8:2.5,9:2.0,10:1.2,11:0.9,12:0.8},  # Metronidazol
    11: {1:1.8,2:1.5,3:1.0,4:0.8,5:0.7,6:0.6,7:0.6,8:0.7,9:0.8,10:1.0,11:2.0,12:1.8},  # Loratadina
    13: {1:1.5,2:1.2,3:1.0,4:0.8,5:0.7,6:0.6,7:0.6,8:0.7,9:0.8,10:1.0,11:1.8,12:1.5},  # Salbutamol
    15: {1:1.5,2:1.3,3:1.0,4:1.0,5:0.9,6:0.8,7:0.8,8:0.9,9:1.0,10:1.0,11:1.5,12:1.6},  # VitC
    1:  {m:1.0 for m in range(1,13)},   # Paracetamol estable
    7:  {m:1.0 for m in range(1,13)},   # Metformina estable
    9:  {m:1.0 for m in range(1,13)},   # Losartan estable
    18: {m:1.0 for m in range(1,13)},   # Levotiroxina estable
    3:  {1:0.9,2:0.9,3:1.0,4:1.0,5:1.1,6:1.5,7:1.8,8:1.8,9:1.5,10:1.1,11:1.0,12:0.9},  # Amoxicilina
}

PRECIOS = {
    1: 5.50, 2: 8.75, 3: 32.50, 5: 12.75, 6: 18.00,
    7: 28.50, 9: 24.00, 11: 4.75, 13: 35.00,
    15: 6.25, 16: 4.50, 18: 22.00
}

LOTES = {
    1: [1, 2], 2: [3], 3: [4], 5: [5], 6: [6],
    7: [7], 9: [8], 11: [10], 13: [10],
    15: [12], 16: [13], 18: [16]
}

SUCURSALES = list(range(1, 11))
MEDICAMENTOS = list(ESTACIONALIDAD.keys())


def main():
    conn = mysql.connector.connect(**DB_ODS)
    cur = conn.cursor()
    np.random.seed(42)

    fechas = pd.date_range('2023-01-01', '2024-12-31', freq='W-MON')
    total_ventas = 0

    for fecha in fechas:
        mes = fecha.month
        for suc_id in SUCURSALES:
            cliente_id = int(np.random.choice([1, 2, 3, 4, 5], p=[0.1, 0.1, 0.05, 0.05, 0.7]))
            nit = 'CF' if cliente_id == 5 else str(cliente_id)

            meds_venta = np.random.choice(
                MEDICAMENTOS,
                size=np.random.randint(1, 4),
                replace=False
            )

            total = 0.0
            detalles = []
            for med_id in meds_venta:
                med_id = int(med_id)  # numpy int32 → Python int
                if med_id not in PRECIOS:
                    continue
                factor = ESTACIONALIDAD[med_id][mes]
                base = np.random.randint(2, 8)
                cant = max(1, int(base * factor))
                precio = PRECIOS[med_id]
                desc = round(float(np.random.choice([0, 0, 0, 0.5, 1.0])), 2)
                lote = int(np.random.choice(LOTES.get(med_id, [1])))
                total += cant * (precio - desc)
                detalles.append((med_id, lote, cant, precio, desc))

            if not detalles:
                continue

            fecha_venta = fecha + pd.Timedelta(hours=int(np.random.randint(8, 20)))
            cur.execute(
                "INSERT INTO Venta (sucursal_id, cliente_id, nit_cliente, fecha_venta, total_venta) "
                "VALUES (%s, %s, %s, %s, %s)",
                (suc_id, cliente_id, nit, fecha_venta.strftime('%Y-%m-%d %H:%M:%S'), round(total, 2))
            )
            venta_id = cur.lastrowid
            total_ventas += 1

            for med_id, lote, cant, precio, desc in detalles:
                cur.execute(
                    "INSERT INTO Detalle_Venta "
                    "(venta_id, medicamento_id, lote_id, cantidad, precio_unidad, descuento) "
                    "VALUES (%s, %s, %s, %s, %s, %s)",
                    (venta_id, med_id, lote, cant, precio, desc)
                )

        conn.commit()

    print(f"Ventas generadas: {total_ventas}")
    cur.close()
    conn.close()
    print("Datos estacionales insertados correctamente.")


if __name__ == '__main__':
    main()
