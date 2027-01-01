# State Estimation

Personal engineering learning project: linear Kalman filtering, uncertainty modelling, observability and multi-rate sensor fusion with synthetic thermal systems. The exercises use elementary MATLAB matrix operations rather than a prebuilt Kalman-filter object.

## Study guide

[Kalman Filtering and Sensor Fusion — v0.3 (LaTeX source)](Documentation/Kalman_Filter_Study_Guide_v0.3.tex) · [Previous v0.2 PDF](Documentation/Kalman_Filter_Study_Guide_v0.2.pdf) · [v0.2 source](Documentation/Kalman_Filter_Study_Guide_v0.2.tex)

The guide consolidates 17 handwritten pages from introductory tutorials and the initial reading of Groves, then documents the first three numerical exercises. Version 0.3 adds multi-rate fusion, periodic covariance derivations and all 12 learner-reported metric rows; PDF compilation is pending (the local TeX installation could not compile the updated source).

## Exercises

| Exercise | Focus | Evidence |
|---|---|---|
| [01 — Scalar Kalman filter](01_Scalar_KF/) | Constant state, step and ramp; process noise, model mismatch and known input | Seven MATLAB screenshots |
| [02 — Matrix Kalman filter](02_Matrix_KF/) | Temperature and heating rate; indirect estimation and observability | Six MATLAB screenshots |
| [03 — Multisensor Kalman filter](03_Multisensor_KF/) | Multi-rate measurements, sequential fusion, periodic covariance and model mismatch | Seven MATLAB screenshots and 12 metric rows |

### Selected result

![Multi-rate steady-state covariance comparison](03_Multisensor_KF/Results/07_periodic_covariance.png)

A updates at 10 Hz; B updates at 1 Hz with lower measurement variance. The fused filter has the lowest model-implied covariance. In the ramp case with Q = 0.05, fusion achieved a post-transient RMSE of 0.35936 °C, versus 0.46774 °C (A) and 0.39477 °C (B) in a single learner-performed MATLAB run. With a mismatched model and Q = 0, all filters lag the ramp.

## Reproduce

Open the relevant script in MATLAB, select its `case_id` and run the complete file. No specialized estimation toolbox is used. The consolidated scripts contain selectable cases. The learner's six original MATLAB files are preserved byte-for-byte in the respective `MATLAB/Original/` directories, with links and saved configurations documented in each exercise README. Independent MATLAB execution of the consolidated files remains pending; compare with the supplied screenshots and original scripts. Exercise 03 includes the learner's MATLAB command-window metrics for all four cases; earlier exercises still need their added numerical metrics checked.

## Status

- Scalar, matrix and multi-rate multisensor KF exercises performed; learner screenshots and six original MATLAB scripts included.
- Theory notes, qualitative results, deterministic periodic covariance calculation and learner-reported multi-rate metrics documented.
- Independent execution of consolidated scripts, statistical consistency checks and nonlinear estimation remain in progress. Next demonstrator: a gravity-drained water tank.

All examples use synthetic data for educational purposes. The tutorials and book are referenced rather than redistributed. ChatGPT was used for tutoring, code review, organization and typesetting. No proprietary employer information or endorsement is included.

