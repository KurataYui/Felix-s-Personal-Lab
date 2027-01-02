# State Estimation

I am exploring linear Kalman filtering, uncertainty modelling, observability and multi-rate sensor fusion with synthetic thermal and hydraulic systems. I use elementary MATLAB matrix operations rather than a prebuilt Kalman-filter object so I can understand the underlying algorithms.

## Study guide

[Kalman Filtering and Sensor Fusion — v0.3 (LaTeX source)](Documentation/Kalman_Filter_Study_Guide_v0.3.tex) · [Previous v0.2 PDF](Documentation/Kalman_Filter_Study_Guide_v0.2.pdf) · [v0.2 source](Documentation/Kalman_Filter_Study_Guide_v0.2.tex)

The guide consolidates my 17 pages of handwritten notes from introductory tutorials and my initial reading of Groves, then documents my first three numerical exercises. Version 0.3 adds multi-rate fusion, periodic covariance derivations and all 12 rows of metrics from my MATLAB runs. The updated PDF is pending compilation.

Exercise 04, including Monte Carlo consistency tests and the Simulink verification, is documented separately in its own README.

## Exercises

| Exercise | Focus | Evidence |
|---|---|---|
| [01 — Scalar Kalman filter](01_Scalar_KF/) | Constant state, step and ramp; process noise, model mismatch and known input | Seven MATLAB screenshots |
| [02 — Matrix Kalman filter](02_Matrix_KF/) | Temperature and heating rate; indirect estimation and observability | Six MATLAB screenshots |
| [03 — Multisensor Kalman filter](03_Multisensor_KF/) | Multi-rate measurements, sequential fusion, periodic covariance and model mismatch | Eight MATLAB screenshots and 12 metric rows |
| [04 — Nonlinear water tank: KF vs. EKF](04_Water_Tank_EKF/) | Physical modeling, KF/EKF, multi-rate fusion, NEES/NIS, Monte Carlo and Simulink verification | Seven figures, reported accuracy and consistency metrics, five equivalence checks |

### Selected result

![Multi-rate steady-state covariance comparison](03_Multisensor_KF/Results/07_periodic_covariance.png)

A updates at 10 Hz; B updates at 1 Hz with lower measurement variance. The fused filter has the lowest model-implied covariance. In the ramp case with Q = 0.05, fusion achieved a post-transient RMSE of 0.35936 °C, versus 0.46774 °C (A) and 0.39477 °C (B) in one of my seeded MATLAB simulations. With a mismatched model and Q = 0, all filters lag the ramp.

## Reproduce

Open the relevant script in MATLAB and run the complete file. Exercises 01–03 use a selectable `case_id`; exercise 04 contains a deterministic reference, a Monte Carlo script with two configurations, and a Simulink signal-preparation script. No specialized estimation toolbox is used. The consolidated scripts contain selectable cases. I have kept my six original MATLAB files byte-for-byte in the respective `MATLAB/Original/` directories, with links and saved configurations documented in each exercise README. A complete MATLAB rerun of the consolidated files remains pending; compare with the original screenshots and scripts. Exercise 03 includes the metrics I obtained in the MATLAB command window for all four cases; earlier exercises still need their added numerical metrics checked. Exercise 04 includes my single-run and Monte Carlo scripts, reported accuracy and consistency metrics, and the Simulink equivalence results. See its README for the run sequence and model availability.

## Status

- Completed my scalar, matrix, multi-rate multisensor KF and nonlinear water-tank KF/EKF exercises.
- Theory notes, qualitative results, deterministic periodic covariance calculations and quantitative KF/EKF metrics from my MATLAB simulations documented.
- Completed statistical consistency checks for exercise 04 and numerical MATLAB–Simulink equivalence for its deterministic reference scenario. Independent reruns of the earlier consolidated scripts remain open. Next: reference frames and rigid-body dynamics, then a 2D GNSS–IMU navigation demonstrator.

All examples use synthetic data for educational purposes. The tutorials and book are referenced rather than redistributed. No proprietary employer information or endorsement is included.


