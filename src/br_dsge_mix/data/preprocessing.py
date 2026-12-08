"""
Modulo 1 (ETL) - tratamento das series brutas -> observaveis do modelo (FR-03)

entrada: df bruto do ingestion.py
saida: matriz Y trimestral (2008Q1-2026Q4) em data/processed/ (.parquet e .mat)
"""
import re
from pathlib import Path

import numpy as np
import pandas as pd
from scipy.io import savemat

PERIODO_INICIO = "2008Q1"
PERIODO_FIM = "2026Q4"

COLUNAS_RAW = ["codigo_serie", "data", "valor", "frequencia", "unidade", "data_coleta"]

TRATAMENTOS = {}


def validar_entrada(df_raw):
    raise NotImplementedError


def para_trimestral(serie, agregacao="media"):
    raise NotImplementedError


def dessazonalizar(serie, metodo="x13"):
    raise NotImplementedError


def _tendencia_hp(y, lamb):
    n = len(y)
    K = np.diff(np.eye(n), n=2, axis=0)  # segundas diferencas
    return np.linalg.solve(np.eye(n) + lamb * K.T @ K, y)


def hp_unilateral(serie, lamb=1600, min_obs=8):
    """HP one-sided: em cada t roda o HP so com os dados ate t e pega o ultimo ponto.
    Retorna o hiato. As primeiras min_obs-1 obs ficam NaN."""
    if min_obs < 3:
        raise ValueError("min_obs tem que ser >= 3")
    s = serie.dropna()
    y = s.values.astype(float)
    hiato = np.full(len(y), np.nan)
    for t in range(min_obs - 1, len(y)):
        hiato[t] = y[t] - _tendencia_hp(y[:t + 1], lamb)[-1]
    return pd.Series(hiato, index=s.index, name=serie.name).reindex(serie.index)


def primeira_diferenca(serie, log=True):
    if log:
        if (serie.dropna() <= 0).any():
            raise ValueError(f"serie {serie.name} tem valor <= 0, nao da pra tirar log")
        serie = np.log(serie)
    return serie.diff()


def subtrair_media(serie):
    return serie - serie.mean()


def transformar_serie(serie, regra):
    raise NotImplementedError


def montar_observaveis(df_raw, tratamentos=TRATAMENTOS):
    raise NotImplementedError


def exportar_parquet(df, caminho):
    caminho = Path(caminho)
    caminho.parent.mkdir(parents=True, exist_ok=True)
    df.to_parquet(caminho)


def exportar_mat(df, caminho):
    """uma variavel por coluna (vetor coluna), com o mesmo nome do varobs no .mod"""
    for c in df.columns:
        if not re.match(r"^[A-Za-z][A-Za-z0-9_]{0,62}$", str(c)):
            raise ValueError(f"nome invalido pro Dynare: {c}")
    caminho = Path(caminho)
    caminho.parent.mkdir(parents=True, exist_ok=True)
    savemat(caminho, {str(c): df[c].values.astype(float).reshape(-1, 1) for c in df.columns})
