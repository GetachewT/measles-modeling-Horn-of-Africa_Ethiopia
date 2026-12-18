# Model description

## Deterministic SEIR

Compartments: S (susceptible), E (exposed, not yet infectious), I (infectious), R (immune).
N = S + E + I + R. Vaccinated people (coverage x efficacy) start in R.

```
dS/dt = -beta * S * I / N
dE/dt =  beta * S * I / N - sigma * E
dI/dt =  sigma * E - gamma * I
dR/dt =  gamma * I
dC/dt =  sigma * E          (cumulative people who became infectious)
```

- `gamma = 1 / infectious period`
- `sigma = 1 / latent period`
- `beta = R0 * gamma`
- Herd immunity threshold (immune fraction): `1 - 1/R0`; required vaccination coverage: `(1 - 1/R0) / efficacy`.

## Stochastic SEIR

Daily chain-binomial transitions with the same parameters:

```
new_E ~ Binomial(S, 1 - exp(-beta * I / N))
new_I ~ Binomial(E, 1 - exp(-sigma))
new_R ~ Binomial(I, 1 - exp(-gamma))
```

A run counts as a *major outbreak* if total cases reach `stochastic$major_outbreak_threshold`.

## Age-structured SEIR

K age groups with contact matrix C. Force of infection in group i:

```
lambda_i = sum_j B[i, j] * I_j / N_j,    B = q * C
```

`q` is calibrated so that the dominant eigenvalue of the next-generation matrix `K[i, j] = B[i, j] * N_i / N_j / gamma` equals the configured R0.

## Fitting

Weekly reported cases ~ NegativeBinomial(mean = rho * weekly model incidence, size = dispersion). R0, initial infectious count (I0) and reporting probability rho are estimated by maximum likelihood (`optim`, Nelder-Mead). Because R0, I0 and rho can trade off against each other, check the fit visually and consider profile likelihoods or Bayesian methods (pomp, rstan, brms) for uncertainty.
