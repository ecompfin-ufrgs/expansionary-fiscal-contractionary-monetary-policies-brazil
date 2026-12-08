"""Módulo 1 - ETL: transformação das séries brutas em observáveis do modelo (FR-03).

Entrada: DataFrame bruto entregue por ingestion.py (formato em COLUNAS_RAW).
Saída: matriz de observáveis Y (T x n_y), trimestral 2008Q1-2026Q4,
exportada para data/processed/ em .parquet e .mat (Dynare).
"""
from pathlib import Path

import pandas as pd

PERIODO_INICIO = "2008Q1"
PERIODO_FIM = "2026Q4"

# Formato combinado com ingestion.py (SDD, seção 3.1 - Raw Series Schema)
COLUNAS_RAW = ["codigo_serie", "data", "valor", "frequencia", "unidade", "data_coleta"]

# Tratamento de cada série. PENDENTE: confirmar com o Nelson (DOMAIN.md).
# Exemplo: {"bcb_432": {"nome": "selic", "agregacao": "media",
#           "dessazonalizar": False, "filtro": "nenhum", "log": False}}
TRATAMENTOS: dict[str, dict] = {}


def validar_entrada(df_raw: pd.DataFrame) -> None:
    """Confere se o DataFrame bruto tem as colunas de COLUNAS_RAW e tipos corretos."""
    raise NotImplementedError


def para_trimestral(serie: pd.Series, agregacao: str = "media") -> pd.Series:
    """Converte série mensal/diária em trimestral. agregacao: 'media', 'soma' ou 'fim'."""
    raise NotImplementedError


def dessazonalizar(serie: pd.Series, metodo: str = "stl") -> pd.Series:
    """Remove sazonalidade trimestral. metodo: 'stl' (statsmodels) ou 'x13'."""
    raise NotImplementedError


def hp_unilateral(serie: pd.Series, lamb: float = 1600) -> pd.Series:
    """Filtro HP unilateral (one-sided): retorna o hiato (ciclo) usando só dados até t."""
    raise NotImplementedError


def primeira_diferenca(serie: pd.Series, log: bool = True) -> pd.Series:
    """Taxa de crescimento: diferença do log (log=True) ou diferença simples."""
    raise NotImplementedError


def subtrair_media(serie: pd.Series) -> pd.Series:
    """Remove a média amostral, para a série ficar com média zero."""
    raise NotImplementedError


def transformar_serie(serie: pd.Series, regra: dict) -> pd.Series:
    """Aplica em ordem: trimestralização -> dessazonalização -> filtro/diferença -> demeaning."""
    raise NotImplementedError


def montar_observaveis(df_raw: pd.DataFrame, tratamentos: dict = TRATAMENTOS) -> pd.DataFrame:
    """Transforma todas as séries e junta na matriz Y (índice trimestral, uma coluna por observável)."""
    raise NotImplementedError


def exportar_parquet(df: pd.DataFrame, caminho: Path) -> None:
    """Salva a matriz de observáveis em .parquet (data/processed/)."""
    raise NotImplementedError


def exportar_mat(df: pd.DataFrame, caminho: Path) -> None:
    """Salva em .mat (scipy.io.savemat), uma variável por observável, para o Dynare."""
    raise NotImplementedError
