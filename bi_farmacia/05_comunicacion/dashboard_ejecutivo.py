import dash
import dash_bootstrap_components as dbc
from dash import dcc, html, Input, Output
import plotly.express as px
import plotly.graph_objects as go
import pandas as pd
from sqlalchemy import create_engine, text
import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from config import DW_URL, DB_ODS

app = dash.Dash(__name__, external_stylesheets=[dbc.themes.FLATLY])
app.title = "Dashboard Ejecutivo - Farmacia"
engine = create_engine(DW_URL)
engine_ods = create_engine(
    f"mysql+mysqlconnector://{DB_ODS['user']}:{DB_ODS['password']}"
    f"@{DB_ODS['host']}:{DB_ODS['port']}/ods_farmacia"
)

NAVBAR = dbc.NavbarSimple(
    children=[
        dbc.NavItem(dbc.NavLink("Ejecutivo", href="http://localhost:8050", active=True)),
        dbc.NavItem(dbc.NavLink("Ventas", href="http://localhost:8051")),
        dbc.NavItem(dbc.NavLink("Inventario", href="http://localhost:8052")),
        dbc.NavItem(dbc.NavLink("Logistica", href="http://localhost:8053")),
        dbc.NavItem(dbc.NavLink("Produccion", href="http://localhost:8054")),
    ],
    brand="Farmacia 'Enfermito te ves mas bonito'",
    brand_href="#",
    color="primary",
    dark=True,
)


def query(sql, eng=None):
    try:
        return pd.read_sql(sql, eng or engine)
    except Exception:
        return pd.DataFrame()


def build_layout():
    df_ventas = query("SELECT * FROM v_ventas_diarias")
    df_alertas = query(
        "SELECT * FROM ods_farmacia.alertas_bi WHERE atendida=0 ORDER BY fecha_alerta DESC LIMIT 20",
        engine_ods
    )
    df_prod = query("SELECT * FROM v_produccion_laboratorio")

    cards = []
    if not df_ventas.empty:
        total_ingresos = df_ventas['ingresos_netos'].sum()
        total_unidades = df_ventas['unidades_vendidas'].sum()
        num_alertas = len(df_alertas)
        cards = [
            dbc.Col(dbc.Card([dbc.CardBody([
                html.H6("Ingresos Totales", className="card-title"),
                html.H4(f"Q {total_ingresos:,.2f}", className="card-text text-success")
            ])]), width=4),
            dbc.Col(dbc.Card([dbc.CardBody([
                html.H6("Unidades Vendidas", className="card-title"),
                html.H4(f"{int(total_unidades):,}", className="card-text text-primary")
            ])]), width=4),
            dbc.Col(dbc.Card([dbc.CardBody([
                html.H6("Alertas Activas", className="card-title"),
                html.H4(str(num_alertas), className="card-text text-danger")
            ])]), width=4),
        ]

    if df_ventas.empty:
        fig_line = px.scatter(title="Sin datos. Ejecute main.py")
        fig_top = px.scatter(title="Sin datos. Ejecute main.py")
    else:
        df_mens = df_ventas.groupby(['anio', 'mes', 'nombre_mes'], as_index=False).agg(
            ingresos_netos=('ingresos_netos', 'sum')
        )
        df_mens['periodo'] = df_mens['anio'].astype(str) + '-' + df_mens['mes'].astype(str).str.zfill(2)
        df_mens = df_mens.sort_values('periodo')
        fig_line = px.line(
            df_mens, x='periodo', y='ingresos_netos',
            title='Ingresos Netos Mensuales',
            labels={'ingresos_netos': 'Ingresos (Q)', 'periodo': 'Mes'},
            markers=True
        )
        fig_line.update_layout(template='plotly_white')

        df_top = df_ventas.groupby('medicamento', as_index=False).agg(
            unidades_vendidas=('unidades_vendidas', 'sum')
        ).nlargest(10, 'unidades_vendidas')
        fig_top = px.bar(
            df_top, x='unidades_vendidas', y='medicamento', orientation='h',
            title='Top 10 Medicamentos por Unidades Vendidas',
            color='unidades_vendidas', color_continuous_scale='Blues'
        )
        fig_top.update_layout(template='plotly_white', yaxis={'categoryorder': 'total ascending'})

    alertas_table = dbc.Table.from_dataframe(
        df_alertas[['tipo_alerta', 'mensaje', 'fecha_alerta']].head(10)
        if not df_alertas.empty
        else pd.DataFrame(columns=['tipo_alerta', 'mensaje', 'fecha_alerta']),
        striped=True, bordered=True, hover=True, responsive=True, size='sm'
    )

    return dbc.Container([
        NAVBAR,
        html.Br(),
        html.H3("Dashboard Ejecutivo", className="text-center"),
        html.Hr(),
        dbc.Row(cards, className="mb-4"),
        dbc.Row([
            dbc.Col([
                dcc.Graph(figure=fig_line),
                html.P(
                    "Evolucion mensual de los ingresos netos totales de toda la red de sucursales. "
                    "Permite identificar tendencias de crecimiento, caidas estacionales y comparar periodos.",
                    className="text-muted small px-2"
                ),
            ], width=8),
            dbc.Col([
                dcc.Graph(figure=fig_top),
                html.P(
                    "Los 10 medicamentos con mayor volumen de unidades vendidas. "
                    "Util para priorizar reabastecimiento y definir estrategias de promocion.",
                    className="text-muted small px-2"
                ),
            ], width=4),
        ]),
        html.H5("Alertas Activas"),
        html.P(
            "Alertas generadas automaticamente por los triggers del sistema: stockout critico (<3 dias), "
            "stockout inminente (<7 dias) y lotes proximos a vencer (<90 dias). "
            "Solo se muestran las alertas no atendidas.",
            className="text-muted small"
        ),
        alertas_table,
    ], fluid=True)


app.layout = build_layout()

if __name__ == '__main__':
    app.run(debug=False, port=8050, host='0.0.0.0')
