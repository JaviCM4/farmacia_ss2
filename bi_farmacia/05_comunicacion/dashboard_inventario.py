import dash
import dash_bootstrap_components as dbc
from dash import dcc, html
import plotly.express as px
import pandas as pd
from sqlalchemy import create_engine
import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from config import DW_URL

app = dash.Dash(__name__, external_stylesheets=[dbc.themes.FLATLY])
app.title = "Dashboard Inventario - Farmacia"
engine = create_engine(DW_URL)

NAVBAR = dbc.NavbarSimple(
    children=[
        dbc.NavItem(dbc.NavLink("Ejecutivo", href="http://localhost:8050")),
        dbc.NavItem(dbc.NavLink("Ventas", href="http://localhost:8051")),
        dbc.NavItem(dbc.NavLink("Inventario", href="http://localhost:8052", active=True)),
        dbc.NavItem(dbc.NavLink("Logistica", href="http://localhost:8053")),
        dbc.NavItem(dbc.NavLink("Produccion", href="http://localhost:8054")),
    ],
    brand="Farmacia 'Enfermito te ves mas bonito'",
    color="warning",
    dark=True,
)


def query(sql):
    try:
        return pd.read_sql(sql, engine)
    except Exception:
        return pd.DataFrame()


def build_layout():
    df = query("SELECT * FROM v_rotacion_inventario")

    if df.empty:
        fig_slow = px.scatter(title="Sin datos. Ejecute main.py")
        fig_heat = px.scatter(title="Sin datos. Ejecute main.py")
        fig_pie = px.scatter(title="Sin datos. Ejecute main.py")
        df_vencer = pd.DataFrame(columns=['medicamento', 'nombre_sucursal', 'dias_hasta_vencimiento', 'stock_actual'])
    else:
        df_slow = df.nlargest(20, 'dias_sin_movimiento')
        fig_slow = px.bar(
            df_slow, x='dias_sin_movimiento', y='medicamento', orientation='h',
            color='clasificacion_rotacion',
            title='Top 20 Slow-Movers (mayor dias sin movimiento)',
            color_discrete_map={
                'RAPIDO': 'green', 'NORMAL': 'blue',
                'LENTO': 'orange', 'ESTANCADO': 'red'
            },
            labels={'dias_sin_movimiento': 'Dias sin movimiento', 'medicamento': 'Medicamento'}
        )
        fig_slow.update_layout(template='plotly_white', yaxis={'categoryorder': 'total ascending'})

        df_pivot = df.pivot_table(
            index='medicamento', columns='nombre_sucursal',
            values='dias_sin_movimiento', aggfunc='max', fill_value=0
        )
        fig_heat = px.imshow(
            df_pivot,
            title='Heatmap Dias sin Movimiento — Medicamento x Sucursal',
            color_continuous_scale='RdYlGn_r',
            labels={'x': 'Sucursal', 'y': 'Medicamento', 'color': 'Dias'},
            aspect='auto'
        )
        fig_heat.update_layout(template='plotly_white')

        df_clase = df.groupby('clasificacion_rotacion', as_index=False).size()
        df_clase.columns = ['clasificacion', 'cantidad']
        fig_pie = px.pie(
            df_clase, names='clasificacion', values='cantidad',
            title='Clasificacion de Rotacion de Inventario',
            color='clasificacion',
            color_discrete_map={
                'RAPIDO': 'green', 'NORMAL': 'steelblue',
                'LENTO': 'orange', 'ESTANCADO': 'red'
            }
        )

        df_vencer = df[
            df['dias_hasta_vencimiento'].notna() &
            (df['dias_hasta_vencimiento'] < 90) &
            (df['stock_actual'] > 0)
        ][['medicamento', 'nombre_sucursal', 'dias_hasta_vencimiento', 'stock_actual']].sort_values(
            'dias_hasta_vencimiento'
        ).head(15)

    tabla_vencer = dbc.Table.from_dataframe(
        df_vencer, striped=True, bordered=True, hover=True, responsive=True, size='sm'
    )

    return dbc.Container([
        NAVBAR,
        html.Br(),
        html.H3("Dashboard de Inventario", className="text-center"),
        html.Hr(),
        dbc.Row([
            dbc.Col([
                dcc.Graph(figure=fig_slow),
                html.P(
                    "Top 20 medicamentos con mayor cantidad de dias sin registrar movimiento de inventario, "
                    "coloreados por clasificacion de rotacion: RAPIDO (<7 dias), NORMAL (7-30 dias), "
                    "LENTO (30-60 dias), ESTANCADO (>60 dias). Barras rojas requieren atencion inmediata.",
                    className="text-muted small px-2"
                ),
            ], width=8),
            dbc.Col([
                dcc.Graph(figure=fig_pie),
                html.P(
                    "Distribucion porcentual del inventario segun su velocidad de rotacion. "
                    "Un alto porcentaje en LENTO o ESTANCADO indica capital inmovilizado "
                    "y riesgo de vencimiento.",
                    className="text-muted small px-2"
                ),
            ], width=4),
        ]),
        dbc.Row([dbc.Col([
            dcc.Graph(figure=fig_heat),
            html.P(
                "Mapa de calor que cruza cada medicamento (filas) con cada sucursal (columnas). "
                "Los colores rojos indican mayor inactividad. Identifica combinaciones criticas "
                "donde un producto especifico no se mueve en una sucursal determinada.",
                className="text-muted small px-2"
            ),
        ], width=12)]),
        html.H5("Lotes por Vencer en menos de 90 dias"),
        html.P(
            "Lotes con fecha de vencimiento proxima (menos de 90 dias) que aun tienen stock disponible. "
            "Priorizar la venta o devolucion de estos lotes para evitar perdidas por merma.",
            className="text-muted small"
        ),
        tabla_vencer,
    ], fluid=True)


app.layout = build_layout()

if __name__ == '__main__':
    app.run(debug=False, port=8052, host='0.0.0.0')
