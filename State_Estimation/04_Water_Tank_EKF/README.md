# 04 — Nonlinear state estimation: water tank

**Question.** How does a fixed linearization compare with an extended Kalman filter when the system moves away from its nominal operating point?

I used a gravity-drained water tank as a small physical example to bridge linear Kalman filtering and nonlinear state estimation. The aim was to derive the system dynamics, implement two estimators using the same measurements, and understand the role of the local Jacobian.

## Physical model

An open tank has constant cross-sectional area $A$, an outlet of area $a$, and a known volumetric inflow $u=q_{\mathrm{in}}$. With incompressible water and atmospheric pressure at the free surface and outlet,

$$
A\dot h=u-C_da\sqrt{2gh}.
$$

The state is $x=h$; Euler's explicit method gives

$$
f_d(x_k,u_k)=x_k+\frac{\Delta t}{A}
\left(u_k-C_da\sqrt{2gx_k}\right).
$$

| Parameter | Value |
|---|---:|
| Tank area | 0.05 m² |
| Outlet area | 0.0005 m² |
| Discharge coefficient | 0.62 |
| Gravity | 9.81 m/s² |
| Density | 1,000 kg/m³ |
| Nominal height (and deterministic initial height) | 0.5 m |
| Deterministic-case filter prior | 0.35 m |
| Initial variance | 0.01 m² |
| Time step | 0.1 s |
| Duration | 120 s |
| Discrete process variance | 10⁻⁷ m²/step |

The nominal inflow is $q_{\mathrm{eq}}=C_da\sqrt{2g\bar h}$, where $\bar h=0.5$ m. I stepped the inflow to 1.4 times nominal at 20 s, to 0.6 times nominal at 60 s, and back to nominal at 90 s.

![Water tank response and synthetic measurements](Results/01_physical_model_and_measurements.png)

## Measurement models

Both sensors measure the same height through different physical quantities. Their measurement models are linear even though the propagation model is nonlinear.

| Sensor | Measurement | Rate | Noise standard deviation |
|---|---|---:|---:|
| A | Level, $z_A=h+v_A$ | 10 Hz | 0.03 m |
| B | Gauge pressure, $z_B=\rho gh+v_B$ | 1 Hz | 100 Pa |

The equivalent height variance of the pressure sensor is $R_{B,h}=R_B/(\rho g)^2$. Its equivalent standard deviation is about 0.0102 m. I used the original sensor units during filtering; the pressure readings are converted to height only for visualization. The two independent measurement updates are processed sequentially, with a single propagation per time step.

## Estimator comparison

### Fixed linearization (KF)

At the nominal operating point $(\bar h,q_{\mathrm{eq}})$, the discrete transition and input coefficients are

$$
\Phi_0=1-\frac{\Delta t C_da\sqrt{2g}}{2A\sqrt{\bar h}},
\qquad B_0=\frac{\Delta t}{A}.
$$

The linearized dynamics evolve deviations from the operating point:

$$
\delta\hat x_k^-=\Phi_0\delta\hat x_{k-1}^+
+B_0\delta u_{k-1}.
$$

When using absolute heights in the filter, the reference must be restored:

$$
\hat x_k^-=\bar h+\Phi_0(\hat x_{k-1}^+-\bar h)
+B_0(u_{k-1}-q_{\mathrm{eq}}).
$$

### Extended Kalman filter (EKF)

The EKF propagates the estimate through the nonlinear discrete model,

$$
\hat x_k^-=f_d(\hat x_{k-1}^+,u_{k-1}),
$$

while the covariance uses its Jacobian evaluated at the previous posterior estimate:

$$
\Phi_{k-1}=1-\frac{\Delta t C_da\sqrt{2g}}{2A\sqrt{\hat x_{k-1}^+}},
\qquad
P_k^-=\Phi_{k-1}P_{k-1}^+\Phi_{k-1}^{T}+Q.
$$

Both estimators use identical linear measurement updates, initial conditions, process covariance and seeded sensor measurements.

## Single-realization accuracy results

![Comparison of KF and EKF estimates, errors and covariance](Results/02_KF_vs_EKF.png)

| Estimator | RMSE (mm) | Signed mean error (mm) |
|---|---:|---:|
| KF | 2.3543 | -1.2036 |
| EKF | **2.0303** | -0.64892 |

[Reported MATLAB metrics (CSV, in metres)](Results/performance_metrics.csv).

In this particular realization, the EKF reduced RMSE by approximately 13.8% and the magnitude of the signed mean error by 46.1%. These percentages describe one seeded experiment, not ensemble-average performance. The largest separation between estimates is visible around the highest water level, where the system is furthest from the fixed linearization point. The KF nonetheless tracks the level closely because the state is well observed by both sensors.

## Statistical consistency

Accuracy and consistency answer different questions. I extended the original comparison to test whether the error is compatible with the covariance used by the filter, not merely whether the RMSE is small.

For the posterior state error $e_k=\hat x_k^+-x_k$, the normalized estimation error squared is

$$
\epsilon_k=e_k^T(P_k^+)^{-1}e_k.
$$

For an innovation $\nu_k=z_k-H_k\hat x_k^-$ and its covariance $S_k=H_kP_k^-H_k^T+R_k$, the normalized innovation squared is

$$
\eta_k=\nu_k^T S_k^{-1}\nu_k.
$$

Both statistics are dimensionless. With a consistent Gaussian scalar model, their expected values are 1. I calculate NEES after all available measurement corrections and NIS before each individual measurement correction; for sensor B, the prediction used in its innovation is the estimate already corrected by sensor A. I leave the NIS of B undefined at time steps without a pressure measurement.

### Single realization

![NEES and NIS for one seeded run](Results/03_single_run_NEES_NIS.webp)

| Estimator | Mean NEES | Mean NIS A | Mean NIS B |
|---|---:|---:|---:|
| KF | 0.72029 | 1.0267 | 1.124 |
| EKF | 0.46202 | 1.0255 | 1.115 |

[Single-run consistency metrics (CSV)](Results/single_run_consistency_metrics.csv). All means here exclude the first 10 s. These temporal averages are preliminary diagnostics, not formal tests based on independent errors.

### Monte Carlo experiment

I performed 200 independent realizations for each of two configurations. Both filters receive exactly the same synthetic measurements within a realization. I seed the pseudorandom generator once before the outer Monte Carlo loop; I do not reseed it inside the loop.

| Condition | Matched | Unmatched |
|---|---|---|
| Initial true height | Gaussian, mean 0.5 m and variance 0.01 m² | Fixed at 0.5 m |
| Filter initial estimate | 0.5 m | 0.35 m |
| True additive process noise | Zero-mean Gaussian, variance $Q$ per step | Zero |
| Filter process variance | $Q=10^{-7}$ m² per step | Same |
| Measurement noise | Independent Gaussian samples | Independent Gaussian samples |

Here *matched* refers to the stochastic assumptions and nonlinear truth model used for the EKF; the fixed-linearization KF retains its modeling approximation in both cases. I compute the average NEES and NIS **across runs at each sample time**, not across consecutive time steps:

$$
\operatorname{ANEES}_k=\frac{1}{M}\sum_{i=1}^{M}\epsilon_k^{(i)}.
$$

The average NIS is defined similarly at measurement times. The expected value for each scalar statistic is 1. The nominal pointwise 95% acceptance interval is

$$
\left[\frac{\chi^2_{Mn}(0.025)}{M},\frac{\chi^2_{Mn}(0.975)}{M}\right],
$$

where $n=1$ for the scalar state or an individual scalar measurement. For $M=200$, this is approximately [0.814, 1.205]. I compute the quantiles using MATLAB's `gammaincinv`, so the Statistics and Machine Learning Toolbox is not required. The chi-square reference is approximate for the EKF, and the intervals are pointwise rather than simultaneous.

### Ensemble accuracy

To complement consistency testing, I now record a separate RMSE for each filter and realization, over both the complete trajectory and the interval from 10 s onward. I summarize the ensemble using the arithmetic mean and sample standard deviation of the per-run RMSE values. This is distinct from taking the square root of the pooled mean squared error. The two filters share the same simulated measurements within each run, so I also summarize their paired RMSE differences. Percentage improvement denotes the reduction of the ensemble mean RMSE relative to the KF mean, not the average of individual percentage improvements.

The following results are from my MATLAB reruns of both configurations, each with 200 realizations. The reported standard deviations describe between-run variability, not uncertainty in the estimated ensemble means.

| Scenario | Filter | Mean RMSE (mm) | RMSE std (mm) | Mean post RMSE (mm) | Post RMSE std (mm) |
|---|---|---:|---:|---:|---:|
| Matched | KF | 3.0799 | 0.5925 | 2.7136 | 0.5658 |
| Matched | EKF | 2.9066 | 0.5247 | 2.5032 | 0.4764 |
| Unmatched | KF | 2.4414 | 0.5029 | 1.8085 | 0.3494 |
| Unmatched | EKF | 2.3006 | 0.4999 | 1.6079 | 0.2749 |

| Scenario | Reduction of mean RMSE, full (%) | Reduction after 10 s (%) | Mean paired reduction (mm) | Paired reduction std (mm) |
|---|---:|---:|---:|---:|
| Matched | 5.628 | 7.750 | 0.173339 | 0.306993 |
| Unmatched | 5.767 | 11.091 | 0.140800 | 0.182099 |

[Ensemble RMSE metrics (CSV, in metres)](Results/monte_carlo_accuracy_metrics.csv) · [Paired improvements (CSV)](Results/monte_carlo_accuracy_improvements.csv).

Across the tested realizations, the EKF improves the mean RMSE by 5.63% (matched) and 5.77% (unmatched) over the complete interval. The corresponding improvements after 10 s are 7.75% and 11.09%. In all four comparisons it also has lower between-run RMSE dispersion. These averages are more representative of the tested scenarios than the original 13.8% single-realization improvement, and complement the stronger difference in ANEES consistency in the matched case. They are not a guarantee of improved accuracy for every individual run or other operating conditions. The matched and unmatched scenarios vary both the truth process noise and the initial-state assumptions, so their absolute RMSE values should not be interpreted as a controlled comparison of filter performance across identical physical conditions.

#### Matched model

![Matched-model Monte Carlo ANEES and ANIS (200 runs)](Results/04_MC_matched_ANEES_ANIS.webp)

#### Unmatched model

![Unmatched-model Monte Carlo ANEES and ANIS (200 runs)](Results/05_MC_unmatched_ANEES_ANIS.webp)

| Scenario | Filter | Mean ANEES | Below (%) | Inside (%) | Above (%) | Mean ANIS A | Mean ANIS B |
|---|---|---:|---:|---:|---:|---:|---:|
| Matched | KF | 1.2669 | 0 | 63.306 | 36.694 | 1.0047 | 1.0105 |
| Matched | EKF | 1.0647 | 0 | 92.189 | 7.8111 | 1.0031 | 0.99782 |
| Unmatched | KF | 0.55927 | 86.104 | 13.896 | 0 | 0.99838 | 0.98295 |
| Unmatched | EKF | 0.43586 | 100 | 0 | 0 | 0.99729 | 0.97536 |

[Monte Carlo consistency metrics (CSV)](Results/consistency_metrics.csv). The table summarizes the time interval 10–120 s inclusive. The percentages describe the fraction of sample times for which ANEES is inside, above or below the pointwise interval; the time samples are correlated, so these percentages are descriptive and not independent hypothesis-test outcomes.

In the matched case, the EKF remains much closer to the expected ANEES than the fixed-linearization KF. The latter exceeds the upper bound for an extended interval around the maximum height. In the unmatched case, the EKF is conservative because its modeled process noise is absent from the truth. The fixed KF briefly falls within the acceptance interval because linearization error and excessive process uncertainty partly offset one another; this is not evidence that its physical model is more accurate. ANIS for both sensors stays near 1 in both cases: measurement noise can dominate the innovation covariance, so a satisfactory ANIS alone is not sufficient evidence for state consistency.

## Simulink implementation and numerical verification

I implemented the same discrete Euler process in Simulink using a Unit Delay, two sum blocks, a square-root block and gains. The delay stores the previous discrete state; it is not a physical communication delay. Two measurement paths generate the level and gauge-pressure readings. The pressure measurement is only used when a separate availability flag is active (every second, starting at 1 s).

For the two estimators I used independent MATLAB Function blocks with persistent state, covariance and previous input. The mode input selects the KF or EKF propagation. This reproduces the original MATLAB time indexing, including the first sample, where only the measurement update is applied. I use From Workspace blocks for time-stamped signals and Constant blocks for the fixed 13-element parameter vector and estimator modes.

![True height, KF and EKF in Simulink](Results/06_Simulink_height_scope.webp)

![KF and EKF covariance in Simulink](Results/07_Simulink_covariance_scope.webp)

I compared all 1,201 sample times with the single-run MATLAB implementation, using identical seeded sensor noise and deterministic truth. The maximum absolute differences obtained in MATLAB were:

| Signal | Maximum absolute difference | Unit |
|---|---:|---|
| True height | 1.11022302462516e-16 | m |
| KF height | 4.44089209850063e-16 | m |
| EKF height | 4.9960036108132e-16 | m |
| KF covariance | 0 | m² |
| EKF covariance | 8.470329472543e-22 | m² |

[MATLAB–Simulink equivalence results (CSV)](Results/matlab_simulink_equivalence.csv).

These differences are consistent with double-precision rounding. The comparison verifies numerical equivalence for this particular scenario, not the physical accuracy of the process model or general correctness under every operating condition. Monte Carlo testing was performed in MATLAB, not repeated in Simulink.

**Model file:** [Water_Tank_04_SL.slx](Simulink/Water_Tank_04_SL.slx). The saved model includes the corrected Constant block for the 13-element parameter vector, both estimator blocks, the scopes and the two logged output vectors used in the verification.

## Run

Open [Water_Tank_EKF_04.m](MATLAB/Water_Tank_EKF_04.m) in MATLAB and run the complete file. It uses elementary operations and `rng(7)`; no estimation toolbox is required. The physical-model plot is commented out in the original saved script; uncomment the corresponding plotting block to generate it. The comparison plot and RMSE/bias table are generated automatically.

The single-run script also computes NEES and NIS. The figures and metrics are from my own MATLAB and Simulink runs.

For the Monte Carlo analysis, run [Water_Tank_EKF_04_MC_analysis.m](MATLAB/Water_Tank_EKF_04_MC_analysis.m), set `matched_model = true` or `false`, and leave `M = 200` to reproduce the reported experiment. The initial RMSE and bias table belongs only to the last realization. The subsequent accuracy summary reports the mean and sample standard deviation of per-run RMSE, both for the full trajectory and after 10 s, plus the paired reduction and relative improvement. The ANEES/ANIS plots and consistency table use the full ensemble. In the repository version I renamed the temporary ANEES matrix to avoid overwriting the physical tank area and labeled the last-run metrics explicitly; the estimator equations and statistics are unchanged.

For Simulink, run the single-realization MATLAB script first, then [Water_Tank_EKF_04_Simulink_signal_preparation.m](MATLAB/Water_Tank_EKF_04_Simulink_signal_preparation.m) to recreate the same measurement noise and time-stamped inputs. Do not initialize the comparison from the last Monte Carlo realization. Finally, [Verify_Water_Tank_04_SL.m](MATLAB/Verify_Water_Tank_04_SL.m) collects the logged signals, checks time and array dimensions, and compares them against the MATLAB histories. This packaged verification script has not been rerun in MATLAB; the values above are from the original command-window comparison.

## Takeaways and limitations

- A fixed linearization evolves deviations around an operating point; the reference must be restored to recover the absolute state.
- An EKF propagates the state using the nonlinear process model and the covariance using its local Jacobian. Numerical integration and nonlinear linearization are distinct choices.
- The usefulness of a more complex estimator depends on the operating region, measurement availability, uncertainty and required accuracy.
- The simulated truth and EKF use the same physical parameters and Euler discretization, so this is a controlled comparison, not independent validation on a real system. RMSE/bias from the original experiment represent a single realization; both the ensemble RMSE and consistency assessments now use 200 runs per configuration.
- An ANEES near its expected value can mask compensating errors; NIS and NEES complement RMSE and bias rather than replace them.
- The model requires positive water height; draining to zero would require a physically appropriate boundary treatment.

Next, I plan to apply these estimation fundamentals to a simulated, civilian navigation problem using GNSS and inertial measurements.
