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
app.title = "Dashboard Ventas - Farmacia"
engine = create_engine(DW_URL)

NAVBAR = dbc.NavbarSimple(
    children=[
        dbc.NavItem(dbc.NavLink("Ejecutivo", href="http://localhost:8050")),
        dbc.NavItem(dbc.NavLink("Ventas", href="http://localhost:8051", active=True)),
        dbc.NavItem(dbc.NavLink("Inventario", href="http://localhost:8052")),
        dbc.NavItem(dbc.NavLink("Logistica", href="http://localhost:8053")),
        dbc.NavItem(dbc.NavLink("Produccion", href="http://localhost:8054")),
    ],
    brand="Farmacia 'Enfermito te ves mas bonito'",
    color="success",
    dark=True,
)


def query(sql):
    try:
        return pd.read_sql(sql, engine)
    except Exception:
        return pd.DataFrame()


def build_layout():
    df_ventas = query("SELECT * FROM v_ventas_diarias")
    df_estac = query("SELECT * FROM v_estacionalidad")

    if df_ventas.empty:
        fig_line = px.scatter(title="Sin datos. Ejecute main.py")
        fig_treemap = px.scatter(title="Sin datos. Ejecute main.py")
        fig_cat = px.scatter(title="Sin datos. Ejecute main.py")
    else:
        df_mens = df_ventas.groupby(
            ['anio', 'mes', 'nombre_mes', 'region'], as_index=False
        ).agg(ingresos_netos=('ingresos_netos', 'sum'))
        df_mens['periodo'] = (
            df_mens['anio'].astype(str) + '-' + df_mens['mes'].astype(str).str.zfill(2)
        )
        df_mens = df_mens.sort_values('periodo')
        fig_line = px.line(
            df_mens, x='periodo', y='ingresos_netos', color='region',
            title='Ingresos Mensuales por Region',
            labels={'ingresos_netos': 'Ingresos (Q)', 'periodo': 'Mes'},
            markers=True
        )
        fig_line.update_layout(template='plotly_white')

        df_tree = df_ventas.groupby(['region', 'categoria', 'medicamento'], as_index=False).agg(
            ingresos_netos=('ingresos_netos', 'sum')
        )
        fig_treemap = px.treemap(
            df_tree, path=['region', 'categoria', 'medicamento'],
            values='ingresos_netos',
            title='Ingresos por Region > Categoria > Medicamento',
            color='ingresos_netos', color_continuous_scale='Greens'
        )

        df_cat = df_ventas.groupby('categoria', as_index=False).agg(
            unidades_vendidas=('unidades_vendidas', 'sum')
        ).sort_values('unidades_vendidas', ascending=False)
        fig_cat = px.bar(
            df_cat, x='categoria', y='unidades_vendidas',
            title='Unidades Vendidas por Categoria',
            color='unidades_vendidas', color_continuous_scale='Greens'
        )
        fig_cat.update_layout(template='plotly_white', xaxis_tickangle=-30)

    if df_estac.empty:
        fig_heat = px.scatter(title="Sin datos. Ejecute main.py")
    else:
        df_pivot = df_estac.pivot_table(
            index='medicamento', columns='mes',
            values='ventas_mes', aggfunc='sum', fill_value=0
        )
        fig_heat = px.imshow(
            df_pivot,
            title='Heatmap Estacionalidad — Ventas por Medicamento y Mes',
            color_continuous_scale='YlOrRd',
            labels={'x': 'Mes', 'y': 'Medicamento', 'color': 'Unidades'},
            aspect='auto'
        )
        fig_heat.update_layout(template='plotly_white')

    return dbc.Container([
        NAVBAR,
        html.Br(),
        html.H3("Dashboard de Ventas", className="text-center"),
        html.Hr(),
        dbc.Row([dbc.Col([
            dcc.Graph(figure=fig_line),
            html.P(
                "Comparacion de ingresos mensuales segmentados por region geografica. "
                "Permite identificar que regiones tienen mejor desempeno y detectar caidas atipicas por zona.",
                className="text-muted small px-2"
            ),
        ], width=12)]),
        dbc.Row([
            dbc.Col([
                dcc.Graph(figure=fig_heat),
                html.P(
                    "Mapa de calor que muestra el volumen de ventas de cada medicamento por mes del anio. "
                    "Las celdas mas oscuras indican mayor demanda estacional. "
                    "Util para planificar compras anticipadas en temporadas altas.",
                    className="text-muted small px-2"
                ),
            ], width=7),
            dbc.Col([
                dcc.Graph(figure=fig_cat),
                html.P(
                    "Volumen total de unidades vendidas agrupado por categoria terapeutica. "
                    "Muestra que lineas de productos tienen mayor rotacion y demanda en la red de farmacias.",
                    className="text-muted small px-2"
                ),
            ], width=5),
        ]),
        dbc.Row([dbc.Col([
            dcc.Graph(figure=fig_treemap),
            html.P(
                "Vista jerarquica de los ingresos: cada bloque representa una Region, "
                "subdividida por Categoria terapeutica y luego por Medicamento. "
                "El tamano del bloque es proporcional al ingreso generado en ese nivel.",
                className="text-muted small px-2"
            ),
        ], width=12)]),
    ], fluid=True)


app.layout = build_layout()

if __name__ == '__main__':
    app.run(debug=False, port=8051, host='0.0.0.0')
