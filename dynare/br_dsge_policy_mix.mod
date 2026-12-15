/*
 * BR-DSGE-Mix: DSGE core engine (SDD 2.1.1.2)
 *
 *
 * Endogenous variables in lower case are LOGS (written with exp()), so the
 * first-order solution computed by Dynare is a log-linearization.
 * Calibration values are provisional; final values come from the estimation.
 */

@#ifndef ESTIMATION
  @#define ESTIMATION = 0   // 1 = Bayesian estimation (needs ../data/processed/br_dsge_observables.mat)
@#endif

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
gy        = 0.20;
by        = 0.75;
rho_s     = 0.7;
gamma_b   = 0.3;
rho_a     = 0.9;
rho_z     = 0.5;
rho_g     = 0.9;

/
end;

estimation(datafile='../data/processed/br_dsge_observables.mat',
           mode_compute=4, mh_replic=20000, mh_nblocks=2, mh_jscale=0.3,
           nograph) y infl r debt_y;
@#endif
