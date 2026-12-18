
% BR-DSGE-Mix - Dupla 4
% Simulation and Conditional Forecasting

% 1. Configuração do Dynare

addpath('/usr/lib/dynare/matlab');

% 2. Execução do modelo

dynare simulation.mod noclearall;

% 3. FR-09: Funções Impulso-Resposta

variaveis = {'x', 'pi', 'i', 'g', 'rn'};

nomes = {'Hiato do produto', 'Inflação', 'Taxa de juros', ...
         'Gastos governamentais', 'Taxa natural de juros'};

choques = {'e_m', 'e_g'};

titulos = {'Choque monetário', 'Choque fiscal'};

horizonte = 20;

trimestres = (1:horizonte)';

% Pasta para os resultados

if ~exist('resultados', 'dir')
    mkdir('resultados');
end

% Extração das IRFs

for j = 1:length(choques)

    resultados_irf = trimestres;

    figura = figure('visible', 'off', ...
                    'position', [100 100 1200 1000]);

    for k = 1:length(variaveis)

        campo = [variaveis{k}, '_', choques{j}];

        resposta = oo_.irfs.(campo);
        resposta = resposta(:);

        % Verificação do horizonte

        assert(numel(resposta) == horizonte);
        assert(all(isfinite(resposta)));

        % Armazenamento dos resultados

        resultados_irf = [resultados_irf, resposta];

        % Construção dos gráficos

        subplot(3, 2, k);

        plot(trimestres, resposta, 'b', 'LineWidth', 2);

        hold on;

        plot(trimestres, zeros(horizonte, 1), 'k--');

        title(nomes{k});
        xlabel('Trimestre');
        ylabel('Desvio');

        grid on;
        xlim([1 horizonte]);

    end

    % Exportação dos gráficos

    print(figura, ['resultados/irf_', choques{j}, '.png'], ...
          '-dpng', '-r150');

    close(figura);

    % Exportação dos dados em CSV

    arquivo = ['resultados/irf_', choques{j}, '.csv'];

    fid = fopen(arquivo, 'w');

    fprintf(fid, 'trimestre,x,pi,i,g,rn\n');

    fclose(fid);

    dlmwrite(arquivo, resultados_irf, '-append', ...
             'delimiter', ',', 'precision', '%.12g');

    disp([titulos{j}, ': IRFs exportadas com sucesso.']);

end

disp('FR-09: todas as IRFs possuem 20 trimestres.');

% 4. FR-10: Previsão condicional

horizonte = 16;
trimestres = (1:horizonte)';

for k = 1:length(variaveis)

    campo = variaveis{k};

    % Extração das médias condicionais

    media = forecast90.cond.Mean.(campo);
    media = media(2:end);
    media = media(:);

    % Extração dos intervalos de 68%

    inferior68 = forecast68.cond.ci.(campo)(1, 2:end)';
    superior68 = forecast68.cond.ci.(campo)(2, 2:end)';

    % Extração dos intervalos de 90%

    inferior90 = forecast90.cond.ci.(campo)(1, 2:end)';
    superior90 = forecast90.cond.ci.(campo)(2, 2:end)';

    % Validação dos resultados

    resultados = [media, inferior68, superior68, ...
                  inferior90, superior90];

    assert(isequal(size(resultados), [horizonte, 5]));
    assert(all(isfinite(resultados(:))));
    assert(all(inferior68 <= superior68 + 1e-8));
    assert(all(inferior90 <= inferior68 + 1e-8));
    assert(all(superior90 >= superior68 - 1e-8));

    disp([nomes{k}, ': previsão validada.']);

end

% Verificação das trajetórias impostas
% Valores correspondentes ao cenário definido em simulation.mod

assert(all(abs(forecast90.cond.Mean.i(2:end) - 0.005) < 1e-8));
assert(all(abs(forecast90.cond.Mean.g(2:end) - 0.01) < 1e-8));
assert(all(abs(forecast68.cond.Mean.i(2:end) - 0.005) < 1e-8));
assert(all(abs(forecast68.cond.Mean.g(2:end) - 0.01) < 1e-8));

disp('FR-10: previsões condicionais validadas.');

% 5. FR-10: Exportação dos resultados

figura = figure('visible', 'off', ...
                'position', [100 100 1200 1000]);

for k = 1:length(variaveis)

    campo = variaveis{k};

    % Extração dos resultados

    media = forecast90.cond.Mean.(campo);
    media = media(2:end);
    media = media(:);

    inferior68 = forecast68.cond.ci.(campo)(1, 2:end)';
    superior68 = forecast68.cond.ci.(campo)(2, 2:end)';

    inferior90 = forecast90.cond.ci.(campo)(1, 2:end)';
    superior90 = forecast90.cond.ci.(campo)(2, 2:end)';

    % Exportação em CSV

    resultados = [trimestres, media, inferior68, ...
                  superior68, inferior90, superior90];

    arquivo = ['resultados/forecast_', campo, '.csv'];

    fid = fopen(arquivo, 'w');

    fprintf(fid, 'trimestre,media,inferior68,superior68,inferior90,superior90\n');

    fclose(fid);

    dlmwrite(arquivo, resultados, '-append', ...
             'delimiter', ',', 'precision', '%.12g');

    % Construção dos gráficos

    subplot(3, 2, k);

    hold on;

    % Intervalo de 90%

    fill([trimestres; flipud(trimestres)], ...
         [inferior90; flipud(superior90)], ...
         [0.80 0.87 0.96], 'EdgeColor', 'none');

    % Intervalo de 68%

    fill([trimestres; flipud(trimestres)], ...
         [inferior68; flipud(superior68)], ...
         [0.45 0.65 0.88], 'EdgeColor', 'none');

    % Média condicional

    plot(trimestres, media, 'b', 'LineWidth', 2);

    % Linha de referência

    plot(trimestres, zeros(horizonte, 1), 'k--');

    title(nomes{k});
    xlabel('Trimestre');
    ylabel('Desvio');

    grid on;
    box on;
    xlim([1 horizonte]);

    % Identificação dos trimestres

    set(gca, 'XTick', [1 5 9 13 16], ...
             'XTickLabel', {'2027Q1', '2028Q1', ...
                            '2029Q1', '2030Q1', '2030Q4'});

    % Ajuste das margens das variáveis controladas

    if strcmp(campo, 'i') || strcmp(campo, 'g')

        margem = max(abs(media)) * 0.20 + 0.001;

        ylim([min([0; media]) - margem, ...
              max([0; media]) + margem]);

    end

end

% 6. Legenda geral das previsões condicionais

subplot(3, 2, 6);

hold on;

rectangle('Position', [0.10 0.75 0.18 0.08], ...
          'FaceColor', [0.80 0.87 0.96], ...
          'EdgeColor', 'none');

text(0.33, 0.79, 'Intervalo de 90%');

rectangle('Position', [0.10 0.55 0.18 0.08], ...
          'FaceColor', [0.45 0.65 0.88], ...
          'EdgeColor', 'none');

text(0.33, 0.59, 'Intervalo de 68%');

plot([0.10 0.28], [0.39 0.39], ...
     'b', 'LineWidth', 2);

text(0.33, 0.39, 'Média condicional');

plot([0.10 0.28], [0.19 0.19], 'k--');

text(0.33, 0.19, 'Estado estacionário');

xlim([0 1]);
ylim([0 1]);

axis off;

title('Legenda');

% Exportação da figura

print(figura, 'resultados/conditional_forecast.png', ...
      '-dpng', '-r150');

close(figura);

disp('FR-10: previsões e gráficos exportados com sucesso.');

disp('Simulação concluída.');
