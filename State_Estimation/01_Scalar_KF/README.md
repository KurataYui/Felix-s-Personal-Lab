# 01 — Scalar Kalman filter

**Question.** How do the assumed process covariance and the physical model influence estimation accuracy and response to change?

## Setup

100 samples; measurement standard deviation 2 °C; R = 4 °C²; initial estimate 15 °C; initial variance 25 °C². The estimator observes synthetic temperature only. Seed: `rng(7)`.

| Case ID | Truth | Model input | Q | Original result |
|---|---|---|---:|---|
| 1 | Constant, 20 °C | None | 0 | [Figure](Results/01_constant_Q0.png) |
| 2 | Constant, 20 °C | None | 0.5 | [Figure](Results/02_constant_Q05.png) |
| 3 | Step 20 → 24 °C | None | 0 | [Figure](Results/03_step_Q0.png) |
| 4 | Step 20 → 24 °C | None | 0.5 | [Figure](Results/04_step_Q05.png) |
| 5 | Ramp 0.1 °C/sample | None | 0 | [Figure](Results/05_ramp_Q0_unknown_rate.png) |
| 6 | Ramp 0.1 °C/sample | None | 0.5 | [Figure](Results/06_ramp_Q05_unknown_rate.png) |
| 7 | Ramp 0.1 °C/sample | Known rate | 0 | [Figure](Results/07_ramp_Q0_known_rate.png) |

## Run

Open [scalar_kalman_filter_01.m](MATLAB/scalar_kalman_filter_01.m), change `case_id`, then run. This consolidated copy follows the shared learning code, but should be compared with the final local script. It adds RMSE/mean error and an uncertainty plot; no numerical results from those additions are claimed here.

## Takeaways

- With a correct constant model and independent observations, a zero process covariance allows the gain to decrease.
- When the true state changes, the same assumption can cause overconfidence and slow tracking.
- Nonzero process covariance retains responsiveness to new information, with a noise-rejection trade-off.
- A known, correct model input can improve tracking without increasing process covariance.
