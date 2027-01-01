# State Estimation

I am exploring linear Kalman filtering, uncertainty modelling, observability and multi-rate sensor fusion with synthetic thermal systems. I use elementary MATLAB matrix operations rather than a prebuilt Kalman-filter object so I can understand the underlying algorithms.

## Study guide

[Kalman Filtering and Sensor Fusion — v0.3 (LaTeX source)](Documentation/Kalman_Filter_Study_Guide_v0.3.tex) · [Previous v0.2 PDF](Documentation/Kalman_Filter_Study_Guide_v0.2.pdf) · [v0.2 source](Documentation/Kalman_Filter_Study_Guide_v0.2.tex)

The guide consolidates my 17 pages of handwritten notes from introductory tutorials and my initial reading of Groves, then documents my first three numerical exercises. Version 0.3 adds multi-rate fusion, periodic covariance derivations and all 12 rows of metrics from my MATLAB runs. The updated PDF is pending compilation.

## Exercises

| Exercise | Focus | Evidence |
|---|---|---|
| [01 — Scalar Kalman filter](01_Scalar_KF/) | Constant state, step and ramp; process noise, model mismatch and known input | Seven MATLAB screenshots |
| [02 — Matrix Kalman filter](02_Matrix_KF/) | Temperature and heating rate; indirect estimation and observability | Six MATLAB screenshots |
| [03 — Multisensor Kalman filter](03_Multisensor_KF/) | Multi-rate measurements, sequential fusion, periodic covariance and model mismatch | Eight MATLAB screenshots and 12 metric rows |

### Selected result

![Multi-rate steady-state covariance comparison](03_Multisensor_KF/Results/07_periodic_covariance.png)

A updates at 10 Hz; B updates at 1 Hz with lower measurement variance. The fused filter has the lowest model-implied covariance. In the ramp case with Q = 0.05, fusion achieved a post-transient RMSE of 0.35936 °C, versus 0.46774 °C (A) and 0.39477 °C (B) in one of my seeded MATLAB simulations. With a mismatched model and Q = 0, all filters lag the ramp.

## Reproduce

Open the relevant script in MATLAB, select its `case_id` and run the complete file. No specialized estimation toolbox is used. The consolidated scripts contain selectable cases. I have kept my six original MATLAB files byte-for-byte in the respective `MATLAB/Original/` directories, with links and saved configurations documented in each exercise README. A complete MATLAB rerun of the consolidated files remains pending; compare with the original screenshots and scripts. Exercise 03 includes the metrics I obtained in the MATLAB command window for all four cases; earlier exercises still need their added numerical metrics checked.

## Status

- Completed my scalar, matrix and multi-rate multisensor KF exercises; eight multi-rate screenshots, the earlier figures and six original MATLAB scripts are included.
- Theory notes, qualitative results, deterministic periodic covariance calculation and multi-rate metrics from my MATLAB simulations documented.
- Independent execution of consolidated scripts, statistical consistency checks and nonlinear estimation remain in progress. Next demonstrator: a gravity-drained water tank.

All examples use synthetic data for educational purposes. The tutorials and book are referenced rather than redistributed. I have used ChatGPT for tutoring, code review, assistance with code consolidation, documentation organization and typesetting. No proprietary employer information or endorsement is included.

