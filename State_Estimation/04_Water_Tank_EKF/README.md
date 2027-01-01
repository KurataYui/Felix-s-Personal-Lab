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
| True initial height | 0.5 m |
| Filter prior | 0.35 m |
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

## Results

![Comparison of KF and EKF estimates, errors and covariance](Results/02_KF_vs_EKF.png)

| Estimator | RMSE (mm) | Signed mean error (mm) |
|---|---:|---:|
| KF | 2.3543 | -1.2036 |
| EKF | **2.0303** | -0.64892 |

[Reported MATLAB metrics (CSV, in metres)](Results/performance_metrics.csv).

In this realization, the EKF reduced RMSE by approximately 13.8% and the magnitude of the signed mean error by 46.1%. The largest separation between estimates is visible around the highest water level, where the system is furthest from the fixed linearization point. The KF nonetheless tracks the level closely because the state is well observed by both sensors.

## Run

Open [Water_Tank_EKF_04.m](MATLAB/Water_Tank_EKF_04.m) in MATLAB and run the complete file. It uses elementary operations and `rng(7)`; no estimation toolbox is required. The physical-model plot is commented out in the original saved script; uncomment the corresponding plotting block to generate it. The comparison plot and RMSE/bias table are generated automatically.

This is my original final MATLAB script, preserved byte-for-byte, and the figures and metrics are from my runs.

## Takeaways and limitations

- A fixed linearization evolves deviations around an operating point; the reference must be restored to recover the absolute state.
- An EKF propagates the state using the nonlinear process model and the covariance using its local Jacobian. Numerical integration and nonlinear linearization are distinct choices.
- The usefulness of a more complex estimator depends on the operating region, measurement availability, uncertainty and required accuracy.
- The simulated truth and the EKF use the same physical parameters and Euler discretization, so this is a controlled comparison, not independent validation on a real system. The metrics represent a single noise realization.
- The model requires positive water height; draining to zero would require a physically appropriate boundary treatment.

Next, I plan to apply these estimation fundamentals to a simulated, civilian navigation problem using GNSS and inertial measurements.
