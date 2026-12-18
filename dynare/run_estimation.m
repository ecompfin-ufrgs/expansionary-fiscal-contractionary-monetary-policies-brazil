%{
run_estimation.m
Descricao: Codigo para executar o modelo no Dynare, a ser chamado via subprocess pelo src/br_dsge_mix/bridge/dynare_runner.py
%}

% Diretorio de trabalho
script_dir = fileparts(mfilename('fullpath'));
cd(script_dir);

% Diretorio de saida
output_dir = fullfile(script_dir, 'output');
if ~exist(output_dir, 'dir')
    mkdir(output_dir);
end

% Sem exibicao dos graficos gerados
try
    graphics_toolkit('gnuplot');
catch
end
set(0, 'defaultfigurevisible', 'off');

% Execucao do Dynare
try
    dynare br_dsge_policy_mix noclearall nodisplay;

    % Salvamento em .mat
    results_file = fullfile(output_dir, 'br_dsge_results.mat');
    save('-v7', results_file, 'M_', 'oo_', 'options_');
        % 'M_': metadados do modelo, com variaveis, parametros e choques
        % 'oo_': resultados da execucao do Dynare
        % 'options_': opcoes escolhidas para a execucao
    fprintf('Execucao do Dynare concluida, com resultados salvos em %s\n', results_file);
catch err
    fprintf(2, 'Erro na execucao do Dynare: %s\n', err.message);
    exit(1);  % erro
end

exit(0);    % sucesso
