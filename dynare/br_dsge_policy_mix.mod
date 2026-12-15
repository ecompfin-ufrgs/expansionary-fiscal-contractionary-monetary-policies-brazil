/*
 * =============================================================================
 *  BR-DSGE-Mix -- Core DSGE model (SDD item 2.1.1.2, "DSGE Core Engine")
 * =============================================================================
 *
 *  New Keynesian model of the Brazilian fiscal-monetary policy mix:
 *    - Households:  CRRA utility, preference shock, money demand, bonds
 *    - Firms:       Calvo (1983) staggered prices, decreasing returns to labor;
 *                   non-reoptimizing firms index prices to a geometric average of
 *                   past inflation and the inflation target (inflation inertia)
 *    - Central bank: Taylor rule with interest-rate smoothing (Selic)
 *    - Government:  spending, lump-sum taxes, one-period nominal debt,
 *                   fiscal rule (taxes respond to the debt level)
 *
 *  Baseline: Gali (2015), "Monetary Policy, Inflation, and the Business Cycle",
 *  2nd ed., Chapter 3, following the non-linear Dynare implementation by
 *  Johannes Pfeifer (github.com/JohannesPfeifer/DSGE_mod, Gali_2015).
 *  Extension: government sector and measurement equations for Brazilian data.
 *
 *  The equations are written in NON-LINEAR form. Dynare computes the first-order
 *  (log-)linear approximation, applies the generalized Schur (QZ) decomposition
 *  and checks the Blanchard-Kahn conditions (SRS FR-04, FR-05).
 *
 *  Timing convention: b_real is the real value of debt at the END of period t,
 *  so it enters the budget constraint as b_real(-1) (predetermined variable).
 *
 *  Monetary/fiscal regimes (Leeper, 1991) -- both are determinate:
 *    - Active monetary / passive fiscal (baseline): phi_pi > 1, phi_b > 1/betta - 1
 *    - Passive monetary / active fiscal:            phi_pi < 1, phi_b < 1/betta - 1
 *  Any other combination violates the Blanchard-Kahn conditions (SRS NFR-04).
 *
 *  Why indexation: with 4.5% trend inflation and NO indexation, the Calvo block
 *  shrinks the determinacy region (Ascari and Ropele, 2009) and the baseline
 *  Taylor rule fails Blanchard-Kahn. Indexation to the target removes the
 *  trend-inflation distortion: in steady state Pi_star = 1 and S = 1.
 *
 *  Requires Dynare >= 5.0 (tested with Dynare 6.0 under GNU Octave 8.4).
 *
 *  NOTE: the calibration below is a PLACEHOLDER for testing. Final values must
 *  come from DOMAIN.md / the estimation step (SDD item 2.1.1.3).
 * =============================================================================
 */

// -----------------------------------------------------------------------------
// Macro switches
// -----------------------------------------------------------------------------
// Defaults can be overridden from the command line, e.g. dynare br_dsge_policy_mix -DRUN_IRFS=0
@#ifndef RUN_IRFS
  @#define RUN_IRFS = 1     // 1 = compute impulse responses after the checks
@#endif
@#ifndef ESTIMATION
  @#define ESTIMATION = 0   // 1 = run Bayesian estimation (SDD 2.1.1.3; needs data file)
@#endif

// -----------------------------------------------------------------------------
// Endogenous variables
// -----------------------------------------------------------------------------
var
    // Households and aggregate demand
    C               ${C}$               (long_name='Consumption')
    Y               ${Y}$               (long_name='Output')
    N               ${N}$               (long_name='Hours worked')
    W_real          ${\frac{W}{P}}$     (long_name='Real wage')
    Q               ${Q}$               (long_name='Bond price')
    M_real          ${\frac{M}{P}}$     (long_name='Real money balances')

    // Firms and price setting (Calvo)
    MC              ${mc}$              (long_name='Real marginal cost')
    Pi              ${\Pi}$             (long_name='Gross inflation')
    Pi_star         ${\Pi^*}$           (long_name='Optimal reset price relative to P')
    Pi_ind          ${\Pi^{ind}}$       (long_name='Indexation factor of non-reoptimized prices')
    S               ${S}$               (long_name='Price dispersion')
    x_aux_1         ${x_1}$             (long_name='Aux. var. 1, recursive price setting')
    x_aux_2         ${x_2}$             (long_name='Aux. var. 2, recursive price setting')

    // Monetary policy
    R               ${R}$               (long_name='Gross nominal interest rate (Selic)')
    realinterest    ${R^r}$             (long_name='Gross real interest rate')

    // Fiscal policy
    G               ${G}$               (long_name='Government spending')
    Tax             ${T}$               (long_name='Lump-sum taxes')
    b_real          ${b}$               (long_name='Real public debt, end of period')
    debt_y          ${b/4Y}$            (long_name='Debt-to-annual-GDP ratio')
    primsurp_y      ${sp}$              (long_name='Primary surplus, share of GDP')
    nfsp_y          ${nfsp}$            (long_name='Nominal deficit (NFSP), share of GDP')

    // Exogenous processes
    A               ${A}$               (long_name='Technology (TFP)')
    Z               ${Z}$               (long_name='Preference shifter')
    nu              ${\nu}$             (long_name='Monetary policy shock process')
    g_hat           ${\hat{g}}$         (long_name='Government spending shock process')
    t_hat           ${\hat{t}}$         (long_name='Tax shock process')
    md              ${md}$              (long_name='Money demand shock process')

    // Annualized rates (for reporting, percent)
    pi_ann          ${\pi^{ann}}$       (long_name='Annualized inflation, %')
    i_ann           ${i^{ann}}$         (long_name='Annualized nominal interest rate, %')
    r_real_ann      ${r^{ann}}$         (long_name='Annualized real interest rate, %')
    log_y           ${\log Y}$          (long_name='Log output')

    // Observables (demeaned, percent) -- measurement equations, SDD 3.1
    dy_obs          ${\Delta y^{obs}}$  (long_name='Obs.: real GDP growth, q/q')
    pi_obs          ${\pi^{obs}}$       (long_name='Obs.: IPCA inflation, q/q')
    i_obs           ${i^{obs}}$         (long_name='Obs.: Selic, quarterly rate')
    nfsp_obs        ${nfsp^{obs}}$      (long_name='Obs.: NFSP, share of quarterly GDP')
    dm_obs          ${\Delta m^{obs}}$  (long_name='Obs.: nominal money growth, q/q')
    ;

// -----------------------------------------------------------------------------
// Exogenous shocks
// -----------------------------------------------------------------------------
varexo
    eps_a           ${\varepsilon_a}$   (long_name='Technology shock')
    eps_z           ${\varepsilon_z}$   (long_name='Preference (demand) shock')
    eps_nu          ${\varepsilon_\nu}$ (long_name='Monetary policy shock')
    eps_g           ${\varepsilon_g}$   (long_name='Government spending shock')
    eps_t           ${\varepsilon_t}$   (long_name='Tax shock')
    eps_md          ${\varepsilon_{md}}$ (long_name='Money demand shock')
    ;

// -----------------------------------------------------------------------------
// Parameters
// -----------------------------------------------------------------------------
// Names with doubled letters (alppha, betta, siggma) avoid clashes with
// built-in MATLAB/Octave functions.
parameters
    betta           ${\beta}$           (long_name='Discount factor')
    siggma          ${\sigma}$          (long_name='Inverse elasticity of intertemporal substitution')
    varphi          ${\varphi}$         (long_name='Inverse Frisch elasticity')
    alppha          ${\alpha}$          (long_name='1 - labor share in production')
    epsilon         ${\epsilon}$        (long_name='Elasticity of substitution between goods')
    theta           ${\theta}$          (long_name='Calvo probability of not resetting prices')
    iota            ${\iota}$           (long_name='Price indexation to past inflation')
    tau             ${\tau}$            (long_name='Labor subsidy')
    eta             ${\eta}$            (long_name='Semi-elasticity of money demand')
    pi_target_ann   ${\pi^*}$           (long_name='Annual inflation target (steady state)')

    phi_pi          ${\phi_\pi}$        (long_name='Taylor rule: inflation response')
    phi_y           ${\phi_y}$          (long_name='Taylor rule: output response')
    rho_r           ${\rho_r}$          (long_name='Taylor rule: interest-rate smoothing')

    gy              ${g_y}$             (long_name='Steady-state G/Y')
    by              ${b_y}$             (long_name='Steady-state debt / annual GDP')
    phi_b           ${\phi_b}$          (long_name='Fiscal rule: tax response to debt')
    phi_tg          ${\phi_{tg}}$       (long_name='Fiscal rule: tax response to spending')

    rho_a           ${\rho_a}$          (long_name='AR(1) technology')
    rho_z           ${\rho_z}$          (long_name='AR(1) preference')
    rho_nu          ${\rho_\nu}$        (long_name='AR(1) monetary policy shock')
    rho_g           ${\rho_g}$          (long_name='AR(1) government spending')
    rho_t           ${\rho_t}$          (long_name='AR(1) tax shock')
    rho_md          ${\rho_{md}}$       (long_name='AR(1) money demand')
    ;

// -----------------------------------------------------------------------------
// Calibration (quarterly frequency) -- PLACEHOLDER VALUES FOR TESTING
// -----------------------------------------------------------------------------
betta         = 0.988;   // ~4.9% annual real interest rate in steady state
siggma        = 1;       // log utility in consumption
varphi        = 1;       // unitary Frisch elasticity
alppha        = 1/3;
epsilon       = 6;       // 20% steady-state markup
theta         = 0.75;    // prices reset on average once a year
iota          = 0.5;     // half indexed to past inflation, half to the target
tau           = 0;       // no labor subsidy (distorted steady state)
eta           = 4;       // Gali (2008), Ch. 2
pi_target_ann = 0.045;   // 4.5% p.a., Brazilian target for most of 2008-2026

phi_pi        = 1.5;
phi_y         = 0.125;   // = 0.5/4 (quarterly)
rho_r         = 0.8;

gy            = 0.20;    // government consumption ~20% of GDP
by            = 0.75;    // gross debt ~75% of annual GDP
phi_b         = 0.05;    // > 1/betta - 1 = 0.012  =>  passive fiscal policy
phi_tg        = 0;

rho_a         = 0.9;
rho_z         = 0.5;
rho_nu        = 0.5;
rho_g         = 0.9;
rho_t         = 0.9;
rho_md        = 0.5;

// -----------------------------------------------------------------------------
// Model equations (non-linear)
// -----------------------------------------------------------------------------
model;

    // ---------------- Steady-state values as functions of parameters ----------------
    // Model-local variables (#) mirror the steady_state_model block below. They are
    // used instead of steady_state(x) so that the STATIC model stays non-singular
    // (steady_state(x) collapses to x in the static model, turning the policy
    // rules into identities).
    # Pi_ss   = (1 + pi_target_ann)^(1/4);
    # R_ss    = Pi_ss / betta;
    # MC_ss   = (epsilon-1) / (epsilon*(1-tau));
    # N_ss    = (MC_ss*(1-alppha) / (1-gy)^siggma)^(1/(siggma*(1-alppha) + varphi + alppha));
    # Y_ss    = N_ss^(1-alppha);
    # G_ss    = gy * Y_ss;
    # b_ss    = by * 4 * Y_ss;
    # Tax_ss  = G_ss + (R_ss/Pi_ss - 1) * b_ss;
    # nfsp_ss = b_ss * (1 - 1/Pi_ss) / Y_ss;

    // ---------------- Households ----------------
    [name='Labor supply (intratemporal FOC)']
    W_real = C^siggma * N^varphi;

    [name='Euler equation (bond price)']
    Q = betta * (C(+1)/C)^(-siggma) * (Z(+1)/Z) / Pi(+1);

    [name='Nominal interest rate = inverse bond price']
    R = 1/Q;

    [name='Fisher equation']
    R = realinterest * Pi(+1);

    [name='Money demand']
    M_real = Y * R^(-eta) * exp(md);

    // ---------------- Firms ----------------
    [name='Aggregate production function']
    Y = A * (N/S)^(1-alppha);

    [name='Real marginal cost']
    MC = W_real / ((1-alppha) * Y/N * S);

    [name='Indexation rule of non-reoptimized prices']
    Pi_ind = Pi(-1)^iota * Pi_ss^(1-iota);

    [name='Law of motion of the price level (Calvo)']
    1 = theta * (Pi/Pi_ind)^(epsilon-1) + (1-theta) * Pi_star^(1-epsilon);

    [name='Law of motion of price dispersion']
    S = (1-theta) * Pi_star^(-epsilon/(1-alppha)) + theta * (Pi/Pi_ind)^(epsilon/(1-alppha)) * S(-1);

    [name='Optimal price setting (FOC)']
    Pi_star^(1 + epsilon*alppha/(1-alppha)) = x_aux_1/x_aux_2 * (1-tau) * epsilon/(epsilon-1);

    [name='Price setting recursion 1 (marginal cost)']
    x_aux_1 = Z * C^(-siggma) * Y * MC + betta * theta * (Pi(+1)/Pi_ind(+1))^(epsilon/(1-alppha)) * x_aux_1(+1);

    [name='Price setting recursion 2 (revenue)']
    x_aux_2 = Z * C^(-siggma) * Y + betta * theta * (Pi(+1)/Pi_ind(+1))^(epsilon-1) * x_aux_2(+1);

    // ---------------- Market clearing ----------------
    [name='Goods market clearing']
    Y = C + G;

    // ---------------- Monetary policy ----------------
    [name='Taylor rule with smoothing (Selic)']
    log(R/R_ss) = rho_r * log(R(-1)/R_ss)
        + (1-rho_r) * ( phi_pi * log(Pi/Pi_ss) + phi_y * log(Y/Y_ss) )
        + nu;

    // ---------------- Fiscal policy ----------------
    [name='Government spending']
    G = G_ss * exp(g_hat);

    [name='Fiscal rule (taxes respond to lagged debt)']
    Tax = Tax_ss
        + phi_b  * (b_real(-1) - b_ss)
        + phi_tg * (G - G_ss)
        + Y_ss * t_hat;

    [name='Government budget constraint']
    b_real = R(-1) * b_real(-1) / Pi + G - Tax;

    [name='Debt-to-annual-GDP ratio']
    debt_y = b_real / (4*Y);

    [name='Primary surplus, share of GDP']
    primsurp_y = (Tax - G) / Y;

    [name='Nominal deficit (NFSP), share of GDP']
    nfsp_y = (b_real - b_real(-1)/Pi) / Y;

    // ---------------- Exogenous processes ----------------
    [name='Technology']
    log(A) = rho_a * log(A(-1)) + eps_a;

    [name='Preference']
    log(Z) = rho_z * log(Z(-1)) + eps_z;

    [name='Monetary policy shock']
    nu = rho_nu * nu(-1) + eps_nu;

    [name='Government spending shock']
    g_hat = rho_g * g_hat(-1) + eps_g;

    [name='Tax shock']
    t_hat = rho_t * t_hat(-1) + eps_t;

    [name='Money demand shock']
    md = rho_md * md(-1) + eps_md;

    // ---------------- Reporting variables ----------------
    [name='Annualized inflation']
    pi_ann = 400 * log(Pi);

    [name='Annualized nominal rate']
    i_ann = 400 * log(R);

    [name='Annualized real rate']
    r_real_ann = 400 * log(realinterest);

    [name='Log output']
    log_y = log(Y);

    // ---------------- Measurement equations (demeaned data, %) ----------------
    [name='Obs.: GDP growth']
    dy_obs = 100 * (log(Y) - log(Y(-1)));

    [name='Obs.: inflation']
    pi_obs = 100 * (log(Pi) - log(Pi_ss));

    [name='Obs.: Selic']
    i_obs = 100 * (log(R) - log(R_ss));

    [name='Obs.: NFSP']
    nfsp_obs = 100 * (nfsp_y - nfsp_ss);

    [name='Obs.: nominal money growth']
    dm_obs = 100 * (log(M_real) - log(M_real(-1)) + log(Pi) - log(Pi_ss));

end;

// -----------------------------------------------------------------------------
// Analytical steady state (SRS FR-04)
// -----------------------------------------------------------------------------
// Derivation: remove time subscripts and shocks; solve recursively.
// Hours N come from equating labor supply and labor demand, using
// C = (1-gy)*Y and Y = (N/S)^(1-alppha):
//   N^(siggma*(1-alppha)+varphi+alppha) = MC*(1-alppha)*S^(alppha+siggma*(1-alppha)) / (1-gy)^siggma
steady_state_model;
    // Exogenous processes
    A     = 1;
    Z     = 1;
    nu    = 0;
    g_hat = 0;
    t_hat = 0;
    md    = 0;

    // Prices and interest rates
    Pi           = (1 + pi_target_ann)^(1/4);
    R            = Pi / betta;
    Q            = 1 / R;
    realinterest = R / Pi;

    // Calvo block: indexation implies Pi/Pi_ind = 1 in steady state,
    // hence no price dispersion and the standard markup
    Pi_ind  = Pi;
    Pi_star = 1;
    S       = 1;
    MC      = (epsilon-1) / (epsilon*(1-tau));

    // Real allocation
    N      = (MC*(1-alppha) * S^(alppha + siggma*(1-alppha)) / (1-gy)^siggma)^(1/(siggma*(1-alppha) + varphi + alppha));
    Y      = A * (N/S)^(1-alppha);
    G      = gy * Y;
    C      = Y - G;
    W_real = C^siggma * N^varphi;
    M_real = Y * R^(-eta);

    x_aux_1 = Z * C^(-siggma) * Y * MC / (1 - betta*theta);
    x_aux_2 = Z * C^(-siggma) * Y      / (1 - betta*theta);

    // Government
    b_real     = by * 4 * Y;
    Tax        = G + (R/Pi - 1) * b_real;     // keeps debt constant
    debt_y     = by;
    primsurp_y = (Tax - G) / Y;
    nfsp_y     = b_real * (1 - 1/Pi) / Y;

    // Reporting
    pi_ann     = 400 * log(Pi);
    i_ann      = 400 * log(R);
    r_real_ann = 400 * log(realinterest);
    log_y      = log(Y);

    // Observables (demeaned)
    dy_obs   = 0;
    pi_obs   = 0;
    i_obs    = 0;
    nfsp_obs = 0;
    dm_obs   = 0;
end;

// -----------------------------------------------------------------------------
// Shock standard deviations (non-linear model: 0.01 = 1%)
// -----------------------------------------------------------------------------
shocks;
    var eps_a;  stderr 0.01;
    var eps_z;  stderr 0.01;
    var eps_nu; stderr 0.0025;   // 25 bp quarterly = 1 p.p. annualized Selic
    var eps_g;  stderr 0.01;
    var eps_t;  stderr 0.005;
    var eps_md; stderr 0.01;
end;

// -----------------------------------------------------------------------------
// Verification (SRS FR-04, FR-05)
// -----------------------------------------------------------------------------
resid;                  // residuals of each equation at the analytical steady state
steady(tolf=1e-10);     // ||F(y_ss, theta)||_inf < 1e-10
check;                  // eigenvalues and Blanchard-Kahn conditions
model_diagnostics;      // singularity / collinearity checks

@#if RUN_IRFS == 1
// -----------------------------------------------------------------------------
// Impulse responses, first-order solution (feeds SDD 2.1.1.4)
// -----------------------------------------------------------------------------
stoch_simul(order=1, irf=20, nograph)
    Y C pi_ann i_ann r_real_ann debt_y primsurp_y nfsp_y;
@#endif

@#if ESTIMATION == 1
// -----------------------------------------------------------------------------
// Bayesian estimation skeleton -- belongs to SDD item 2.1.1.3
// Requires a data file whose columns are named exactly as the varobs below.
// -----------------------------------------------------------------------------
set_dynare_seed(20080101);   // fixed PRNG seed: reproducible MCMC (SRS 2.4, NFR-03)

// Observables: data/processed/br_dsge_observables.mat must contain one column
// vector per name below (see preprocessing.exportar_mat). NaN = missing value.
varobs dy_obs pi_obs i_obs nfsp_obs dm_obs;

estimated_params;
    // parameter, prior shape, prior mean, prior std
    siggma,      gamma_pdf,     1.50,  0.375;
    varphi,      gamma_pdf,     2.00,  0.750;
    theta,       beta_pdf,      0.75,  0.100;
    iota,        beta_pdf,      0.50,  0.150;
    phi_pi,      normal_pdf,    1.50,  0.250;
    phi_y,       normal_pdf,    0.125, 0.050;
    rho_r,       beta_pdf,      0.75,  0.100;
    phi_b,       gamma_pdf,     0.05,  0.020;
    rho_a,       beta_pdf,      0.50,  0.200;
    rho_z,       beta_pdf,      0.50,  0.200;
    rho_nu,      beta_pdf,      0.50,  0.200;
    rho_g,       beta_pdf,      0.50,  0.200;
    rho_t,       beta_pdf,      0.50,  0.200;
    rho_md,      beta_pdf,      0.50,  0.200;
    stderr eps_a,  inv_gamma_pdf, 0.01,  2;
    stderr eps_z,  inv_gamma_pdf, 0.01,  2;
    stderr eps_nu, inv_gamma_pdf, 0.0025, 2;
    stderr eps_g,  inv_gamma_pdf, 0.01,  2;
    stderr eps_t,  inv_gamma_pdf, 0.005, 2;
    stderr eps_md, inv_gamma_pdf, 0.01,  2;
end;

estimation(datafile='../data/processed/br_dsge_observables.mat',
           first_obs=1, mode_compute=4, mh_replic=20000, mh_nblocks=2,
           mh_jscale=0.3, bayesian_irf, smoother) Y pi_ann i_ann debt_y;
@#endif
