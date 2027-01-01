# 02 — Matrix Kalman filter

**Question.** Can temperature observations alone inform the estimate of a constant but unknown heating rate?

## Setup

Two states: temperature and rate of temperature change. True initial temperature 20 °C; true rate 0.1 °C/s; dt = 1 s; N = 100; R = 4 °C²; Q = 0; initial estimate [15; 0]; initial covariance diag([25, 0.04]). Temperature is the only measurement.

| Case ID | Transition | State plots | Covariance | Gain |
|---|---|---|---|---|
| 1 | [1, dt; 0, 1] | [Figure](Results/01_coupled_states.png) | [Figure](Results/02_coupled_covariance.png) | [Figure](Results/03_coupled_gain.png) |
| 2 | I₂ (deliberately decoupled) | [Figure](Results/04_decoupled_states.png) | [Figure](Results/05_decoupled_covariance.png) | [Figure](Results/06_decoupled_gain.png) |

## Run

Open [matrix_kalman_filter_02.m](MATLAB/matrix_kalman_filter_02.m), select `case_id`, and run. This consolidated version uses the equations and initial conditions from my original implementation. It also includes a dimension check, separates the gain plots by unit, and adds numerical error summaries. The original simulations and screenshots are available below; a complete MATLAB rerun of the consolidated script is still pending.

## Original MATLAB script

[Download the original matrix_kalman_filter_02.m](MATLAB/Original/matrix_kalman_filter_02.m). I have kept my original MATLAB script byte-for-byte to document the development of this exercise. Its saved configuration is case 2 (identity transition matrix, deliberately decoupled). In the coupled experiment, the transition matrix instead includes the time-step term in its upper-right entry. The consolidated script above provides both cases without manually editing the original. End-to-end reproduction with the consolidated script remains pending.

## Takeaways

- Coupled dynamics produce cross-covariance, allowing a measurement innovation to inform both states.
- The observability matrix has rank two for the coupled model and rank one for the decoupled model.
- In the latter, with zero initial cross-covariance and zero Q, K₂ and P₁₂ stay zero; P₂₂ stays at 0.04. A state estimate cannot be corrected without information.
