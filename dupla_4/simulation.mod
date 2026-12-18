
// BR-DSGE-Mix - Dupla 4
// Simulation and Conditional Forecasting
// Modelo novo-keynesiano simplificado e calibrado

// 1. Variáveis endógenas

var x pi i g rn;

// 2. Choques exógenos

varexo e_m e_g e_r;

// 3. Parâmetros

parameters beta sigma kappa gamma_g rho_i phi_pi phi_x rho_g rho_r;

// 4. Calibração

beta = 0.99;
sigma = 1.00;
kappa = 0.10;
gamma_g = 0.20;
rho_i = 0.70;
phi_pi = 1.50;
phi_x = 0.50;
rho_g = 0.80;
rho_r = 0.80;

// 5. Equações do modelo

model(linear);

    // Curva IS dinâmica
    x = x(+1) - ((1/sigma) * (i - pi(+1) - rn)) + (gamma_g*g);

    // Curva de Phillips novo-keynesiana
    pi = (beta*pi(+1)) + (kappa*x);

    // Regra de Taylor
    i = (rho_i*i(-1)) + ((1 - rho_i) * ((phi_pi*pi) + (phi_x*x))) + e_m;

    // Política fiscal
    g = (rho_g*g(-1)) + e_g;

    // Taxa natural de juros
    rn = (rho_r*rn(-1)) + e_r;

end;

// 6. Estado estacionário

steady_state_model;

    x = 0;
    pi = 0;
    i = 0;
    g = 0;
    rn = 0;

end;

// 7. Desvios-padrão dos choques

shocks;

    var e_m; stderr 0.01;
    var e_g; stderr 0.01;
    var e_r; stderr 0.01;

end;

// 8. Solução e verificação

steady;
check;

// 9. FR-09: Funções Impulso-Resposta

stoch_simul(
    order = 1,
    irf = 20,
    irf_shocks = (e_m, e_g),
    nograph
) x pi i g rn;

// 10. FR-10: Previsão condicional
// Horizonte ilustrativo: 2027Q1-2030Q4
// Cenário contrafactual definido pelo usuário

conditional_forecast_paths;

    // Instrumento monetário
    var i;
    periods 1:16;
    values 0.005;

    // Instrumento fiscal
    var g;
    periods 1:16;
    values 0.01;

end;

// Intervalo de 68%

set_dynare_seed(12345);

conditional_forecast(
    parameter_set = calibration,
    controlled_varexo = (e_m, e_g),
    periods = 16,
    replic = 5000,
    conf_sig = 0.68
);

forecast68 = oo_.conditional_forecast;

// Intervalo de 90%

set_dynare_seed(12345);

conditional_forecast(
    parameter_set = calibration,
    controlled_varexo = (e_m, e_g),
    periods = 16,
    replic = 5000,
    conf_sig = 0.90
);

forecast90 = oo_.conditional_forecast;
