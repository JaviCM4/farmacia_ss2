import dash
import dash_bootstrap_components as dbc
from dash import dcc, html
import plotly.express as px
import plotly.graph_objects as go
import pandas as pd
from sqlalchemy import create_engine
import sys
import os

sys.path.insert(0, os.path.join(os.path.dirname(__file__), '..', '..'))
from config import DW_URL

app = dash.Dash(__name__, external_stylesheets=[dbc.themes.FLATLY])
app.title = "Dashboard Produccion - Farmacia"
engine = create_engine(DW_URL)

NAVBAR = dbc.NavbarSimple(
    children=[
        dbc.NavItem(dbc.NavLink("Ejecutivo", href="http://localhost:8050")),
        dbc.NavItem(dbc.NavLink("Ventas", href="http://localhost:8051")),
        dbc.NavItem(dbc.NavLink("Inventario", href="http://localhost:8052")),
        dbc.NavItem(dbc.NavLink("Logistica", href="http://localhost:8053")),
        dbc.NavItem(dbc.NavLink("Produccion", href="http://localhost:8054", active=True)),
    ],
    brand="Farmacia 'Enfermito te ves mas bonito'",
    color="danger",
    dark=True,
)


def query(sql):
    try:
        return pd.read_sql(sql, engine)
    except Exception:
        return pd.DataFrame()


def make_gauge(value, title, max_val=100, threshold=80):
    fig = go.Figure(go.Indicator(
        mode="gauge+number",
        value=value,
        title={'text': title},
        gauge={
            'axis': {'range': [0, max_val]},
            'bar': {'color': "darkblue"},
            'steps': [
                {'range': [0, threshold * 0.6], 'color': "red"},
                {'range': [threshold * 0.6, threshold], 'color': "orange"},
                {'range': [threshold, max_val], 'color': "lightgreen"},
            ],
            'threshold': {
                'line': {'color': "green", 'width': 4},
                'thickness': 0.75,
                'value': threshold
            }
        }
    ))
    fig.update_layout(height=250, margin=dict(t=40, b=10, l=20, r=20))
    return fig


def build_layout():
    df_prod = query("SELECT * FROM v_produccion_laboratorio")
    df_mvb = query("SELECT * FROM v_make_vs_buy")

    if df_prod.empty:
        rendimiento = 0.0
        fig_rend = px.scatter(title="Sin datos. Ejecute main.py")
        fig_dias = px.scatter(title="Sin datos. Ejecute main.py")
    else:
        rendimiento = float(df_prod['rendimiento_promedio_pct'].mean() or 0)
        df_rend = df_prod.groupby('medicamento', as_index=False).agg(
            rendimiento_promedio_pct=('rendimiento_promedio_pct', 'mean')
        ).sort_values('rendimiento_promedio_pct', ascending=False)
        fig_rend = px.bar(
            df_rend, x='medicamento', y='rendimiento_promedio_pct',
            title='Rendimiento Promedio por Medicamento (%)',
            color='rendimiento_promedio_pct',
            color_continuous_scale='RdYlGn',
            range_color=[70, 100],
            labels={'rendimiento_promedio_pct': 'Rendimiento (%)', 'medicamento': 'Medicamento'}
        )
        fig_rend.update_layout(template='plotly_white', xaxis_tickangle=-30)
        fig_rend.add_hline(y=90, line_dash='dash', line_color='red',
                           annotation_text='Meta 90%')

        df_dias = df_prod.groupby('medicamento', as_index=False).agg(
            dias_ciclo_promedio=('dias_ciclo_promedio', 'mean'),
            costo_unitario_promedio=('costo_unitario_promedio', 'mean')
        ).sort_values('dias_ciclo_promedio')
        fig_dias = px.bar(
            df_dias, x='medicamento', y='dias_ciclo_promedio',
            title='Dias de Ciclo de Produccion por Medicamento',
            color='costo_unitario_promedio',
            color_continuous_scale='Blues',
            labels={'dias_ciclo_promedio': 'Dias', 'medicamento': 'Medicamento',
                    'costo_unitario_promedio': 'Costo Unit. (Q)'}
        )
        fig_dias.update_layout(template='plotly_white', xaxis_tickangle=-30)

    horas_usadas = 0.0
    if not df_prod.empty and 'horas_maquina_total' in df_prod.columns:
        horas_usadas = float(df_prod['horas_maquina_total'].sum() or 0)
    horas_disponibles = 2 * 8 * 250  # 2 maquinas x 8h x 250 dias
    oee = min(100.0, round(horas_usadas / horas_disponibles * 100, 1)) if horas_disponibles > 0 else 0.0

    gauge1 = make_gauge(round(rendimiento, 1), "Rendimiento Produccion (%)", threshold=90)
    gauge2 = make_gauge(oee, "OEE Estimado (%)", threshold=75)
    gauge3 = make_gauge(
        round(float(df_prod['rendimiento_promedio_pct'].min() or 0), 1) if not df_prod.empty else 0.0,
        "Rendimiento Minimo (%)", threshold=85
    )

    if df_mvb.empty:
        fig_mvb = px.scatter(title="Sin datos. Ejecute main.py")
    else:
        fig_mvb = px.bar(
            df_mvb.sort_values('ahorro_pct', ascending=False),
            x='medicamento', y='ahorro_pct',
            color='recomendacion',
            title='Make vs Buy — Ahorro (%) de Produccion Propia vs Importacion',
            color_discrete_map={
                'PRODUCIR INTERNAMENTE': 'green',
                'EVALUAR PRODUCCION': 'orange',
                'MANTENER IMPORTACION': 'red'
            },
            labels={'ahorro_pct': 'Ahorro (%)', 'medicamento': 'Medicamento'}
        )
        fig_mvb.add_hline(y=30, line_dash='dash', line_color='green',
                          annotation_text='Umbral producir (30%)')
        fig_mvb.add_hline(y=15, line_dash='dot', line_color='orange',
                          annotation_text='Umbral evaluar (15%)')
        fig_mvb.update_layout(template='plotly_white', xaxis_tickangle=-30)

    return dbc.Container([
        NAVBAR,
        html.Br(),
        html.H3("Dashboard de Produccion", className="text-center"),
        html.Hr(),
        dbc.Row([
            dbc.Col([
                dcc.Graph(figure=gauge1),
                html.P(
                    "Porcentaje promedio de unidades producidas vs. planificadas. "
                    "Meta: 90%. Indica la eficiencia global de la linea de produccion del laboratorio.",
                    className="text-muted small text-center px-2"
                ),
            ], width=4),
            dbc.Col([
                dcc.Graph(figure=gauge2),
                html.P(
                    "OEE (Overall Equipment Effectiveness): horas de maquina utilizadas vs. disponibles "
                    "(2 maquinas x 8h x 250 dias/anio). Meta: 75%. Mide el aprovechamiento real del equipo.",
                    className="text-muted small text-center px-2"
                ),
            ], width=4),
            dbc.Col([
                dcc.Graph(figure=gauge3),
                html.P(
                    "El rendimiento mas bajo registrado entre todos los medicamentos producidos. "
                    "Meta: 85%. Una lectura baja identifica el producto que mas afecta la eficiencia global.",
                    className="text-muted small text-center px-2"
                ),
            ], width=4),
        ]),
        dbc.Row([
            dbc.Col([
                dcc.Graph(figure=fig_rend),
                html.P(
                    "Rendimiento promedio de produccion por medicamento expresado en porcentaje "
                    "(unidades producidas / planificadas). La linea roja marca la meta del 90%. "
                    "Barras en rojo o naranja identifican productos con ineficiencias productivas.",
                    className="text-muted small px-2"
                ),
            ], width=6),
            dbc.Col([
                dcc.Graph(figure=fig_dias),
                html.P(
                    "Tiempo promedio en dias desde el inicio hasta el cierre de una orden de produccion, "
                    "coloreado segun el costo unitario producido. Ciclos mas largos pueden indicar "
                    "cuellos de botella, escasez de materia prima o fallas en maquinaria.",
                    className="text-muted small px-2"
                ),
            ], width=6),
        ]),
        dbc.Row([dbc.Col([
            dcc.Graph(figure=fig_mvb),
            html.P(
                "Analisis Make vs Buy: compara el costo de producir cada medicamento internamente "
                "vs. importarlo de proveedores externos. El porcentaje de ahorro determina la recomendacion: "
                "VERDE (>30% ahorro) = producir, NARANJA (15-30%) = evaluar, ROJO (<15%) = conviene importar.",
                className="text-muted small px-2"
            ),
        ], width=12)]),
    ], fluid=True)


app.layout = build_layout()

if __name__ == '__main__':
    app.run(debug=False, port=8054, host='0.0.0.0')
