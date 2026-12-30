# 02 — Matrix Kalman filter

**Question.** Can temperature observations alone inform the estimate of a constant but unknown heating rate?

## Setup

Two states: temperature and rate of temperature change. True initial temperature 20 °C; true rate 0.1 °C/s; dt = 1 s; N = 100; R = 4 °C²; Q = 0; initial estimate [15; 0]; initial covariance diag([25, 0.04]). Temperature is the only measurement.

| Case ID | Transition | State plots | Covariance | Gain |
|---|---|---|---|---|
| 1 | [1, dt; 0, 1] | [Figure](Results/01_coupled_states.png) | [Figure](Results/02_coupled_covariance.png) | [Figure](Results/03_coupled_gain.png) |
| 2 | I₂ (deliberately decoupled) | [Figure](Results/04_decoupled_states.png) | [Figure](Results/05_decoupled_covariance.png) | [Figure](Results/06_decoupled_gain.png) |

## Run

Open [matrix_kalman_filter_02.m](MATLAB/matrix_kalman_filter_02.m), select `case_id`, and run. The reorganized script uses the learner's equations and initial values, includes a dimension check, separates gain plots by unit, and adds numerical error summaries. Compare with the local source and screenshots; MATLAB execution of the packaged file has not been verified.

## Takeaways

- Coupled dynamics produce cross-covariance, allowing a measurement innovation to inform both states.
- The observability matrix has rank two for the coupled model and rank one for the decoupled model.
- In the latter, with zero initial cross-covariance and zero Q, K₂ and P₁₂ stay zero; P₂₂ stays at 0.04. A state estimate cannot be corrected without information.
