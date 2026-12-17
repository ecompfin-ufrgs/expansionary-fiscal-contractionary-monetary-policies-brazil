"""
dynare_runner.py
Descricao: Chama o script Octave dynare/run_estimation.m via subprocess no Python
"""

from pathlib import Path
import shutil                   # encontra executaveis no path
import subprocess

def run_dynare_estimation(
    project_root: Path | str | None = None,     # caminho da raiz do repositorio
    octave_bin: str = "octave",                 # invocar o Octave
    timeout: int = 7200,                        # tempo-limite de execucao em segundos
) -> Path:                                      # (a funcao devolve um objeto Path)
    if project_root is not None:                            
        root = Path(project_root)               # converte project_root para objeto Path
    else:
        root = Path(__file__).resolve().parents[3]     # volta ate a raiz do repositorio
    run_estimation_path = root / "dynare" / "run_estimation.m"              # caminho para o .m
    results_path = root / "dynare" / "output" / "br_dsge_results.mat"       # caminho para o .mat de saida

    if not run_estimation_path.exists():
        raise FileNotFoundError(f"Arquivo nao encontrado: {run_estimation_path}")       # erro caso nao encontre o .m

    executavel = shutil.which(octave_bin)
    if executavel is None:
        raise FileNotFoundError(f"Executavel do Octave nao encontrado")                 # erro caso nao encontre o Octave

    cmd = [executavel, "--no-gui", "--quiet", str(run_estimation_path)]                 # comando para executar o .m
    proc = subprocess.run(                           # executa o comando via subprocess
        cmd,
        cwd = str(run_estimation_path.parent),
        capture_output = True,
        text = True,
        timeout=timeout,
    )

    if proc.returncode != 0:            # verifica se o codigo de erro e nao nulo (i.e. se ha erro)
        raise RuntimeError(             
            f"Falha na execucao do Dynare, codigo {proc.returncode}\n Saida padrao da execucao: {proc.stdout} \n Erro padrao da execucao: {proc.stderr}"
        )

    if not results_path.exists():       # verifica se foi criado o .mat de resultados
        raise FileNotFoundError(f"Arquivo {results_path} nao foi gerado")

    return results_path

if __name__ == "__main__":              # quando o codigo do subprocess e executado diretamente, sem ser importado
    out = run_dynare_estimation()
    print(f"Resultados em {out}")
