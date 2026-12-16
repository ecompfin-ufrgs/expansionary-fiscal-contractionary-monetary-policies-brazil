/*
 * BR-DSGE-Mix: DSGE core engine (SDD 2.1.1.2)
 *
 */

// -----------------------------------------------------------------------------
// Variables
// -----------------------------------------------------------------------------
var
    // households (logs)
    c          (long_name='Aggregate consumption')
    co         (long_name='Consumption, optimizing households')
    crt        (long_name='Consumption, rule-of-thumb households')
    lam        (long_name='Marginal utility, optimizing households')
    n          (long_name='Hours worked')
    w          (long_name='Real wage')
    // firms and prices (logs)
    y          (long_name='Output (GDP)')
    mc         (long_name='Real marginal cost')
    infl       (long_name='Inflation (IPCA), quarterly')
    infl_star  (long_name='Optimal reset price')
    disp       (long_name='Price dispersion')
    x1         (long_name='Price setting, auxiliary 1')
    x2         (long_name='Price setting, auxiliary 2')
    // monetary policy (logs)
    r          (long_name='Selic, gross quarterly')
    // fiscal policy
    g          (long_name='Government spending (log)')
    tax        (long_name='Lump-sum taxes (log)')
    b          (long_name='Public debt, end of period (log)')
    sp_y       (long_name='Primary surplus / GDP')
    debt_y     (long_name='Debt / annual GDP')
    nfsp_y     (long_name='Nominal deficit (NFSP) / GDP')
    // exogenous processes
    a          (long_name='Technology (log)')
    z          (long_name='Preference (log)')
    // observables (demeaned, percent)
    dy_obs     (long_name='Obs.: GDP growth, q/q')
    pi_obs     (long_name='Obs.: IPCA inflation, q/q')
    i_obs      (long_name='Obs.: Selic, quarterly')
    nfsp_obs   (long_name='Obs.: NFSP / GDP')
    ;

varexo
    eps_a      (long_name='Technology shock')
    eps_z      (long_name='Preference shock')
    eps_nu     (long_name='Monetary policy shock')
    eps_g      (long_name='Government spending shock')
    eps_s      (long_name='Primary surplus shock')
    ;

parameters
    betta        (long_name='Discount factor')
    siggma       (long_name='Inverse elasticity of intertemporal substitution')
    varphi       (long_name='Inverse Frisch elasticity')
    omega        (long_name='Share of rule-of-thumb households')
    epsilon      (long_name='Elasticity of substitution between goods')
    theta        (long_name='Calvo probability of not resetting prices')
    iota         (long_name='Indexation to past inflation')
    pi_target    (long_name='Annual inflation target')
    rho_r        (long_name='Taylor rule: smoothing')
    phi_pi       (long_name='Taylor rule: inflation')
    phi_dy       (long_name='Taylor rule: output growth')
    gy           (long_name='Government spending / GDP')
    by           (long_name='Debt / annual GDP')
    rho_s        (long_name='Fiscal rule: smoothing of the surplus')
    gamma_b      (long_name='Fiscal rule: response to debt')
    rho_a        (long_name='AR(1) technology')
    rho_z        (long_name='AR(1) preference')
    rho_g        (long_name='AR(1) government spending')
    ;

// -----------------------------------------------------------------------------
// Calibration (quarterly) -- provisional
// -----------------------------------------------------------------------------
betta     = 0.988;
siggma    = 1;
varphi    = 1;
omega     = 0.4;
epsilon   = 6;
theta     = 0.75;
iota      = 0.5;
pi_target = 0.045;
rho_r     = 0.8;
phi_pi    = 1.5;
phi_dy    = 0.25;
gy        = 0.33;
by        = 0.75;
rho_s     = 0.7;
gamma_b   = 0.3;
rho_a     = 0.9;
rho_z     = 0.5;
rho_g     = 0.9;


// -----------------------------------------------------------------------------
// Model equations
// -----------------------------------------------------------------------------





// -----------------------------------------------------------------------------
// Observables and priors
// -----------------------------------------------------------------------------
varobs dy_obs pi_obs i_obs nfsp_obs;

estimated_params;        // provisional
    siggma,   gamma_pdf,     1,  0.25;
    varphi,   gamma_pdf,     1,  0.3;
    omega,    beta_pdf,      0.4,  0.1;
    theta,    beta_pdf,      0.75,  0.05;
    iota,     beta_pdf,      0.5,  0.15;
    rho_r,    beta_pdf,      0.8,  0.1;
    phi_pi,   normal_pdf,    1.5,  0.25;
    phi_dy,   normal_pdf,    0.25,  0.1;
    rho_s,    beta_pdf,      0.7,  0.15;
    gamma_b,  gamma_pdf,     0.3,  0.15;
    rho_a,    beta_pdf,      0.9,  0.1;
    rho_z,    beta_pdf,      0.5,  0.15;
    rho_g,    beta_pdf,      0.9,  0.1;


    // Shocks (provisional; preferencialmente ajustar conforme media e desvio-padrao no periodo 2008-2026 conforme os dados em processed)
    // aqui, define-se que os choques seguem a distribuicao gama inversa (inv_gamma_pdf)
    stderr eps_a,  inv_gamma_pdf, 0.01, 0.05;
    stderr eps_z,  inv_gamma_pdf, 0.01, 0.05;
    stderr eps_nu, inv_gamma_pdf, 0.01, 0.05;
    stderr eps_g,  inv_gamma_pdf, 0.01, 0.05;
    stderr eps_s,  inv_gamma_pdf, 0.01, 0.05;
end;


// -----------------------------------------------------------------------------
// Bayesian estimation (Random-Walk Metropolis-Hastings); convergence test (Brooks-Gelman-Rubin)
// -----------------------------------------------------------------------------

estimation(
    datafile = '../data/processed/processed.mat',        // arquivo .mat a ser gerado pelo processamento dos dados
    first_obs = 1,                 // inicio da estimacao na primeira observacao nos dados processados (deve ser 2008-Q1)
    mode_compute = 4,              // csminwel (otimizador local do tipo Newton, Chris Sims - padrao do Dynare)
    mh_replic = 100000,            // numero de iteracoes do Random-Walk MH em cada cadeia
    mh_nblocks = 4,                // numero de cadeias paralelas no RWMH (para o Brooks-Gelman-Rubin)
    mh_drop = 0.25,                // burn-in (descarte) das primeiras mh_drop iteracoes do MH
    mh_jscale = 0.35,              // jump scale (define o tamanho dos passos no passeio aleatorio)
    mh_init_scale = 2,             // dispersao dos pontos iniciais no RWMH
    brooks_gelman_plotrows = 3,    // linhas de parametros por figura no Brooks-Gelman-Rubin
    smoother                       // filtro de Kalman
) dy_obs pi_obs i_obs debt_y;          // inclui nas saidas do Dynare o crescimento do PIB, o IPCA, a taxa de juros nominal e a relacao divida-PIB


// -----------------------------------------------------------------------------
// Historical shock decomposition
// -----------------------------------------------------------------------------

shock_groups(name = br_dsge_groups);
    Fiscal = eps_g, eps_s;      // government spending, primary surplus shocks
    Monetary = eps_nu;          // monetary policy shock
    External = eps_a, eps_z;    // technology, preference shocks
end;

shock_decomposition(
    use_shock_groups = br_dsge_groups,
    parameter_set = posterior_mean
) dy_obs pi_obs debt_y;
