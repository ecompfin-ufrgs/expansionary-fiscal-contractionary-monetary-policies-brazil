# BR-DSGE-Mix — Dupla 4

## Simulation and Conditional Forecasting

**Disciplina:** Macrofinanças Computacionais

## Objetivo

Implementação de funcionalidades de simulação macroeconômica e previsão condicional utilizando GNU Octave e Dynare, no contexto do projeto BR-DSGE-Mix.

### FR-09 — Impulse Response Functions

- Cálculo das funções impulso-resposta (IRFs) para choques estruturais monetário e fiscal.
- Horizonte de 20 trimestres.

### FR-10 — Conditional Forecasting

- Previsão condicional a trajetórias contrafactuais dos instrumentos monetário e fiscal.
- Horizonte de 16 trimestres (2027Q1–2030Q4).
- Cálculo das trajetórias médias condicionais e dos intervalos preditivos de 68% e 90%.

## Metodologia

A implementação utiliza as funcionalidades nativas do Dynare, aplicadas a um modelo novo-keynesiano simplificado e calibrado.

A integração entre Python e GNU Octave é realizada por meio do módulo `subprocess`.

**Fluxo computacional:**

Python → GNU Octave → Dynare → Extração e validação dos resultados → Exportação em CSV e PNG.

## Estrutura do projeto

| Arquivo ou diretório | Descrição |
|---|---|
| `simulation.mod` | Especificação do modelo econômico e execução das simulações no Dynare. |
| `run_simulation.m` | Invocação do Dynare, extração, validação e exportação dos resultados. |
| `br_dsge_mix_dupla_4.ipynb` | Notebook para reprodução do trabalho. |
| `resultados/` | Resultados numéricos e gráficos. |
| `testes_iniciais/` | Registros de desenvolvimento preliminar, não integrantes da entrega final. |

## Reprodução dos resultados

Para reproduzir o trabalho, basta abrir o notebook `br_dsge_mix_dupla_4.ipynb` no Google Colab e executar suas células sequencialmente.

## Escopo e limitações

O modelo utilizado possui caráter ilustrativo, com parâmetros calibrados e projeções iniciadas no estado estacionário.

Os intervalos de 68% e 90% são intervalos preditivos condicionais com parâmetros fixos, não incorporando a incerteza posterior dos parâmetros de uma estimação bayesiana.

Os resultados não constituem previsões empíricas para a economia brasileira.

A implementação representa um protótipo funcional independente, passível de adaptação ao modelo completo BR-DSGE-Mix.

## Referências técnicas

- [Dynare — Documentação oficial](https://www.dynare.org/manual/)
- [GNU Octave — Documentação oficial](https://docs.octave.org/)
- [Python — subprocess](https://docs.python.org/3/library/subprocess.html)
