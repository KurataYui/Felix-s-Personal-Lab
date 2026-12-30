# State Estimation

Personal engineering learning project: linear Kalman filtering, uncertainty modelling and observability with synthetic thermal systems. The exercises use elementary MATLAB matrix operations rather than a prebuilt Kalman-filter object.

## Study guide

[Kalman Filtering and Sensor Fusion — v0.2 (PDF)](Documentation/Kalman_Filter_Study_Guide_v0.2.pdf) · [LaTeX source](Documentation/Kalman_Filter_Study_Guide_v0.2.tex)

The guide consolidates 17 handwritten pages from introductory tutorials and the initial reading of Groves, then documents the first two numerical exercises.

## Exercises

| Exercise | Focus | Evidence |
|---|---|---|
| [01 — Scalar Kalman filter](01_Scalar_KF/) | Constant state, step and ramp; process noise, model mismatch and known input | Seven MATLAB screenshots |
| [02 — Matrix Kalman filter](02_Matrix_KF/) | Temperature and heating rate; indirect estimation and observability | Six MATLAB screenshots |

### Selected result

![Coupled two-state simulation: temperature and estimated heating rate](02_Matrix_KF/Results/01_coupled_states.png)

When the heating rate is included in the physical model, its estimate approaches the true constant value using temperature observations alone. Removing that coupling prevents the same measurement from informing the second state.

## Reproduce

Open the relevant script in MATLAB, select its `case_id` and run the complete file. No specialized estimation toolbox is used. The consolidated scripts contain selectable cases. The learner's four original MATLAB files are preserved byte-for-byte in the respective `MATLAB/Original/` directories, with links and saved configurations documented in each exercise README. Independent MATLAB execution remains pending; compare with the supplied screenshots and original scripts. The added RMSE and mean-error code still requires numerical validation.

## Status

- Scalar and matrix KF exercises performed; original learner screenshots and four original MATLAB scripts included.
- Theory notes and qualitative results documented.
- Numerical reproducibility, consistency checks, further nonlinear estimation and multisensor reading remain in progress.

All examples use synthetic data for educational purposes. The tutorials and book are referenced rather than redistributed. ChatGPT was used for tutoring, code review, organization and typesetting. No proprietary employer information or endorsement is included.
