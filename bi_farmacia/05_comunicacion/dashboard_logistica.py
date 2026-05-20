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
app.title = "Dashboard Logistica - Farmacia"
engine = create_engine(DW_URL)

NAVBAR = dbc.NavbarSimple(
    children=[
        dbc.NavItem(dbc.NavLink("Ejecutivo", href="http://localhost:8050")),
        dbc.NavItem(dbc.NavLink("Ventas", href="http://localhost:8051")),
        dbc.NavItem(dbc.NavLink("Inventario", href="http://localhost:8052")),
        dbc.NavItem(dbc.NavLink("Logistica", href="http://localhost:8053", active=True)),
        dbc.NavItem(dbc.NavLink("Produccion", href="http://localhost:8054")),
    ],
    brand="Farmacia 'Enfermito te ves mas bonito'",
    color="info",
    dark=True,
)


def query(sql):
    try:
        return pd.read_sql(sql, engine)
    except Exception:
        return pd.DataFrame()


def build_layout():
    df = query("SELECT * FROM v_logistica_pedidos")

    if df.empty:
        fig_fill = px.scatter(title="Sin datos. Ejecute main.py")
        fig_oct = px.scatter(title="Sin datos. Ejecute main.py")
        fig_costo = px.scatter(title="Sin datos. Ejecute main.py")
        df_criticos = pd.DataFrame()
    else:
        df_fill = df.groupby('nombre_sucursal', as_index=False).agg(
            fill_rate_pct=('fill_rate_pct', 'mean')
        ).sort_values('fill_rate_pct', ascending=False)
        fig_fill = px.bar(
            df_fill, x='nombre_sucursal', y='fill_rate_pct',
            title='Fill Rate (%) por Sucursal',
            color='fill_rate_pct',
            color_continuous_scale='RdYlGn',
            range_color=[50, 100],
            labels={'fill_rate_pct': 'Fill Rate (%)', 'nombre_sucursal': 'Sucursal'}
        )
        fig_fill.update_layout(template='plotly_white', xaxis_tickangle=-30)
        fig_fill.add_hline(y=95, line_dash='dash', line_color='red',
                           annotation_text='Meta 95%')

        df_oct = df.groupby('prioridad', as_index=False).agg(
            oct_promedio_dias=('oct_promedio_dias', 'mean')
        )
        fig_oct = px.bar(
            df_oct, x='prioridad', y='oct_promedio_dias',
            title='Tiempo de Ciclo de Pedido (OCT) por Prioridad',
            color='prioridad',
            color_discrete_map={'NORMAL': 'steelblue', 'ALTA': 'orange', 'URGENTE': 'red'},
            labels={'oct_promedio_dias': 'Dias Promedio', 'prioridad': 'Prioridad'}
        )
        fig_oct.update_layout(template='plotly_white')

        df_cos = df.groupby(['anio', 'nombre_mes'], as_index=False).agg(
            costo_total_despacho=('costo_total_despacho', 'sum'),
            mes=('anio', 'first')
        )
        df_cos = df.groupby(['anio', 'trimestre'], as_index=False).agg(
            costo_total_despacho=('costo_total_despacho', 'sum')
        )
        df_cos['periodo'] = df_cos['anio'].astype(str) + '-Q' + df_cos['trimestre'].astype(str)
        df_cos = df_cos.sort_values(['anio', 'trimestre'])
        fig_costo = px.line(
            df_cos, x='periodo', y='costo_total_despacho',
            title='Costo Logistico Total por Trimestre',
            markers=True,
            labels={'costo_total_despacho': 'Costo (Q)', 'periodo': 'Trimestre'}
        )
        fig_costo.update_layout(template='plotly_white')

        df_criticos = df[df['fill_rate_pct'] < 90][
            ['nombre_sucursal', 'prioridad', 'total_lineas',
             'fill_rate_pct', 'oct_promedio_dias']
        ].sort_values('fill_rate_pct').head(10)

    tabla_criticos = dbc.Table.from_dataframe(
        df_criticos if not df_criticos.empty
        else pd.DataFrame(columns=['nombre_sucursal', 'prioridad', 'total_lineas',
                                   'fill_rate_pct', 'oct_promedio_dias']),
        striped=True, bordered=True, hover=True, responsive=True, size='sm'
    )

    return dbc.Container([
        NAVBAR,
        html.Br(),
        html.H3("Dashboard de Logistica", className="text-center"),
        html.Hr(),
        dbc.Row([
            dbc.Col([
                dcc.Graph(figure=fig_fill),
                html.P(
                    "Porcentaje promedio de unidades entregadas vs. solicitadas por sucursal (Fill Rate). "
                    "La linea roja marca la meta operacional del 95%. "
                    "Valores por debajo indican problemas de abastecimiento o quiebres de stock en bodega.",
                    className="text-muted small px-2"
                ),
            ], width=7),
            dbc.Col([
                dcc.Graph(figure=fig_oct),
                html.P(
                    "Tiempo promedio en dias desde la generacion de un pedido hasta su entrega (OCT: Order Cycle Time), "
                    "segmentado por nivel de prioridad. Pedidos URGENTES deben tener los ciclos mas cortos.",
                    className="text-muted small px-2"
                ),
            ], width=5),
        ]),
        dbc.Row([dbc.Col([
            dcc.Graph(figure=fig_costo),
            html.P(
                "Evolucion trimestral del costo total de despacho y distribucion hacia las sucursales. "
                "Permite identificar incrementos anómalos de costos y planificar el presupuesto logistico "
                "para los proximos trimestres.",
                className="text-muted small px-2"
            ),
        ], width=12)]),
        html.H5("Pedidos con Fill Rate critico (< 90%)"),
        html.P(
            "Pedidos que no alcanzaron el 90% de tasa de cumplimiento. "
            "Estos casos representan desabastecimiento real en sucursales y deben investigarse "
            "para identificar si el origen es falta de stock en bodega o falla operativa.",
            className="text-muted small"
        ),
        tabla_criticos,
    ], fluid=True)


app.layout = build_layout()

if __name__ == '__main__':
    app.run(debug=False, port=8053, host='0.0.0.0')
