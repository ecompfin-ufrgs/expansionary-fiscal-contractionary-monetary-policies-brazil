import numpy as np
import pandas as pd
import pytest
from scipy.io import loadmat
from statsmodels.tsa.filters.hp_filter import hpfilter

from br_dsge_mix.data import preprocessing as pp

IDX = pd.period_range("2008Q1", "2026Q4", freq="Q")


def passeio_aleatorio(seed=0):
    rng = np.random.default_rng(seed)
    return pd.Series(100 + rng.normal(size=len(IDX)).cumsum(), index=IDX, name="x")


def test_subtrair_media():
    assert abs(pp.subtrair_media(passeio_aleatorio()).mean()) < 1e-12


def test_diferenca_log():
    s = pd.Series(100 * np.exp(0.01 * np.arange(len(IDX))), index=IDX)
    d = pp.primeira_diferenca(s)
    assert np.isnan(d.iloc[0])
    assert np.allclose(d.iloc[1:], 0.01)


def test_diferenca_simples():
    s = pd.Series(2.0 * np.arange(len(IDX)), index=IDX)
    assert np.allclose(pp.primeira_diferenca(s, log=False).iloc[1:], 2.0)


def test_diferenca_log_valor_zero():
    with pytest.raises(ValueError):
        pp.primeira_diferenca(pd.Series([1.0, 0.0, 2.0]))


def test_hp_unilateral_nao_olha_futuro():
    s = passeio_aleatorio()
    s2 = s.copy()
    s2.iloc[50:] += 30
    pd.testing.assert_series_equal(pp.hp_unilateral(s).iloc[:50], pp.hp_unilateral(s2).iloc[:50])


def test_hp_unilateral_vs_statsmodels():
    # no ultimo ponto tem que bater com o HP normal
    s = passeio_aleatorio()
    ciclo, _ = hpfilter(s.values, lamb=1600)
    assert pp.hp_unilateral(s).iloc[-1] == pytest.approx(ciclo[-1])


def test_hp_tendencia_linear():
    s = pd.Series(3 + 0.5 * np.arange(len(IDX)), index=IDX)
    assert np.allclose(pp.hp_unilateral(s).dropna(), 0, atol=1e-8)


def test_hp_primeiras_obs_nan():
    h = pp.hp_unilateral(passeio_aleatorio(), min_obs=8)
    assert h.iloc[:7].isna().all()
    assert h.iloc[7:].notna().all()


def test_parquet(tmp_path):
    df = pd.DataFrame({"y_obs": passeio_aleatorio(1), "pi_obs": passeio_aleatorio(2)})
    pp.exportar_parquet(df, tmp_path / "processed" / "obs.parquet")
    pd.testing.assert_frame_equal(pd.read_parquet(tmp_path / "processed" / "obs.parquet"), df)


def test_mat(tmp_path):
    df = pd.DataFrame({"y_obs": passeio_aleatorio(1), "pi_obs": passeio_aleatorio(2)})
    df.iloc[0, 0] = np.nan
    pp.exportar_mat(df, tmp_path / "obs.mat")
    m = loadmat(tmp_path / "obs.mat")
    assert m["y_obs"].shape == (len(df), 1)
    assert np.isnan(m["y_obs"][0, 0])
    assert np.array_equal(m["pi_obs"].ravel(), df["pi_obs"].values)


def test_mat_nome_invalido(tmp_path):
    with pytest.raises(ValueError):
        pp.exportar_mat(pd.DataFrame({"PIB real": [1.0, 2.0]}), tmp_path / "x.mat")
