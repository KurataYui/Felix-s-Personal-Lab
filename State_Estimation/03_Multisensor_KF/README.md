# 03 — Multisensor Kalman filter

**Question.** How do measurement precision, update frequency and process-model assumptions affect a multi-rate estimator?

## Setup

The scalar temperature state is propagated every 0.1 s for 100 s (1,000 samples). The true temperature is either constant at 20 °C or increases at 0.1 °C/s. The estimator deliberately assumes `Phi = H = 1` with no known heating input. Its discrete process variance is either 0 or 0.05 °C² per propagation step. All filters start independently at an estimate of 15 °C with variance 25 °C².

| Sensor | Update rate | Standard deviation | Variance |
|---|---:|---:|---:|
| A | 10 Hz | 2 °C | 4 °C² |
| B | 1 Hz | 0.5 °C | 0.25 °C² |

Independent zero-mean Gaussian measurement noise is generated with MATLAB `rng(7)`. B is represented by NaN between acquisitions. Three filters process the same available observations: A only, B only, and A+B, with A processed before B when both arrive. Propagation occurs once per time step, not between sequential updates. Equivalent joint updates require independent measurement errors (or proper treatment of their correlation).

## Results

| Case ID | Truth | Q (°C²/step) | Three-filter comparison | Fused gain history |
|---|---|---:|---|---|
| 1 | Constant | 0 | [Screenshot](Results/04_comparison_constant_Q0.png) | [Screenshot](Results/01_fused_constant_Q0.png) |
| 2 | Constant | 0.05 | Numerical metrics below; comparative screenshot not supplied | [Screenshot](Results/02_fused_constant_Q005.png) |
| 3 | Ramp | 0 | [Screenshot](Results/05_comparison_ramp_Q0.png) | — |
| 4 | Ramp | 0.05 | [Screenshot](Results/06_comparison_ramp_Q005.png) | [Screenshot](Results/03_fused_ramp_Q005.png) |

### Post-transient RMSE (°C)

| Truth | Q | A | B | A+B |
|---|---:|---:|---:|---:|
| Constant | 0 | **0.041056** | 0.1151 | 0.064481 |
| Constant | 0.05 | 0.46021 | 0.36811 | **0.34835** |
| Ramp | 0 | **3.0316** | 3.1017 | 3.0734 |
| Ramp | 0.05 | 0.46774 | 0.39477 | **0.35936** |

[Full numerical record: RMSE and signed mean error](Results/performance_metrics.csv). All 12 rows were supplied by the learner from MATLAB. The post-transient interval is t >= 10 s, a fixed evaluation window, not a claim that the actual error has reached stationarity. Bias = mean(estimate − truth).

For the ramp with Q = 0.05, fusion reduces post-transient RMSE by 23.2% compared with A and 9.0% compared with B. With Q = 0 the filter becomes increasingly overconfident in its deliberately mismatched constant-state model; fusion cannot remove that mismatch. In the constant Q = 0 case, A alone happens to give the smallest realized RMSE. Lower model-implied covariance is not a deterministic guarantee of lower error in any single noise realization.

### Covariance in steady periodic operation

![Learner screenshot: last five seconds of the three covariance histories](Results/07_periodic_covariance.png)

Let F_r(p) = r(p+Q)/(p+Q+r) denote one propagation followed by a scalar measurement of variance r, and G_r(p) = rp/(p+r) denote an update alone. For Q = 0.05:

- A: the fixed point of F_4 solves p² + Qp − 4Q = 0, giving p = 0.42291182 °C².
- B: the posterior immediately following its measurement solves p = G_0.25(p + 10Q), giving 0.18301270 °C²; the largest stored value is p + 9Q = 0.63301270 °C² (the prior before B is larger by Q).
- A+B: the posterior immediately following B solves p = G_0.25(F_4^10(p)). Iterating that deterministic map yields 0.15127201 °C²; the largest stored value occurs one step before B and is 0.37361967 °C². A's gain ranges from 0.04790740 to 0.09576313 and B's gain tends to 0.60508806 in the fused filter.

These values are independently calculated from scalar covariance equations and agree with the screenshot at its plotted resolution. The gain and covariance depend on the assumed models and acquisition schedule, not on the realized measurements. The original comparison screenshots swap the B and A+B covariance colors relative to the temperature panel; the detailed covariance screenshot and consolidated script use consistent colors throughout.

### Information and discretization

For a direct scalar measurement with independent errors, each observation adds 1/R to information (inverse covariance) at update time. Nominal information contributions per second are 2.5 for A, 4 for B and 6.5 for their combination, in (°C² s)⁻¹. This is most directly interpretable as accumulated information in the static Q = 0 case; process uncertainty and measurement timing matter when Q > 0. Sensitivity H = 1 is identical for both sensors, despite their different noise variances and acquisition rates.

For a scalar random walk of fixed continuous noise intensity q, Q = q dt. Changing the propagation frequency without rescaling Q would change the assumed process uncertainty per second. Here Q is a tuning parameter and the simulated truth is deterministic.

## Run

Open [multisensor_kalman_filter_03.m](MATLAB/multisensor_kalman_filter_03.m), select `case_id` and run the complete file. It reproduces the three filters, adds gain histories, a covariance zoom, and the same metric formulas used in the learner's MATLAB command window. It also checks nonnegative covariance and the covariance ordering. The consolidated script was reviewed but not executed in MATLAB here; the numerical performance table is the learner's actual command-window output, not a claimed independent rerun.

### Original MATLAB scripts and evidence

- [Multisensor_KF_03.m](MATLAB/Original/Multisensor_KF_03.m): sequential fused estimator; saved configuration is ramp with Q = 0.05.
- [Multisensor_KF_03_answer_per_sensor.m](MATLAB/Original/Multisensor_KF_03_answer_per_sensor.m): A, B and A+B comparison; saved configuration is ramp with Q = 0.05.

Both originals are preserved byte-for-byte, with their original comments. The latter was uploaded with a duplicate-filename suffix `(1)`, removed only in the repository filename. Screenshots are from learner-supplied MATLAB runs; WebP files were converted to PNG for consistent display. The case 3 comparison source had a misleading Q_0_05 filename, but the plotted ramp lag, collapsing covariance and reported RMSE match Q = 0. No missing comparison screenshot was fabricated.

## Takeaways and limitations

- Higher measurement precision and higher acquisition rate have different roles; the most useful sensor depends on dynamics, timing and noise.
- Multi-rate updates can generate stationary periodic covariance even when system matrices are constant.
- Fusion reduces model-implied uncertainty, but an incorrect system model can still produce large actual errors.
- One seeded noise realization is not a statistical validation or a tuning study. No real sensor data or employer-specific material are included.
