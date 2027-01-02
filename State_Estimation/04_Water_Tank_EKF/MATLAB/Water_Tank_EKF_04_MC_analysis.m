clear;
clc;
close all;

rng(7);

%% Simulation parameters

M = 200;
matched_model = true;

dt = 0.1;
T_end = 120;

t = 0:dt:T_end;
N = length(t);

NEES_MC = NaN(2,N,M);
NIS_A_MC = NaN(2,N,M);
NIS_B_MC = NaN(2,N,M);

% Paired accuracy metrics: one RMSE per estimator and realization.
RMSE_MC = NaN(2,M);
RMSE_post_MC = NaN(2,M);
idx_post = t >= 10;

%% Physical parameters

A = 0.05;       % Tank cross-sectional area [m^2]
a = 0.0005;     % Outlet area [m^2]
Cd = 0.62;      % Discharge coefficient
g = 9.81;       % Gravity [m/s^2]
rho = 1000;     % Water density [kg/m^3]

h0 = 0.5;       % True initial water level [m]
%% Sensor parameters

sigma_A = 0.03;     % Level uncertainty [m]
sigma_B = 100;      % Pressure uncertainty [Pa]

H_A = 1;
H_B = rho*g;

R_A = sigma_A^2;
R_B = sigma_B^2;
%% Kalman filter parameters

P0 = 0.1^2;

Q = 1e-7;       % Process variance per step [m^2]

%% Input flow

q_eq = Cd*a*sqrt(2*g*h0); %  q required in order to maintain the eq. height of h0

u = q_eq*ones(1,N);

u(t >= 20 & t < 60) = 1.4*q_eq; % The tank fills up
u(t >= 60 & t < 90) = 0.6*q_eq; % The tank is progressively emptied
%% Fixed linearization

h_bar = 0.5; % Estate from which we linearize

Phi_0 = 1 - dt*Cd*a*sqrt(2*g)/(2*A*sqrt(h_bar)); % The jacobian derived from the modeling of how the tank empties 

B_0 = dt/A; % The coefficient that ponders the effect of the in-and-out flow equilibrium 

idx_B = 11:10:N;
for m = 1:M

    x_true = zeros(1,N);

    if matched_model
        x0_est = h0;
        x_true(1) = h0 + sqrt(P0)*randn;
        Q_true = Q;
    else
        x0_est = 0.35;
        x_true(1) = h0;
        Q_true = 0;
    end

    for k = 1:N-1

        assert(x_true(k) > 0);

        q_out = Cd*a*sqrt(2*g*x_true(k));
        h_dot = (u(k) - q_out)/A;

        x_true(k+1) = x_true(k) + dt*h_dot ...
            + sqrt(Q_true)*randn;

    end

    % Synthetic measurements
    z_A = H_A*x_true + sigma_A*randn(1,N);

    z_B = NaN(1,N);

    z_B(idx_B) = H_B*x_true(idx_B)+sigma_B*randn(1,length(idx_B));
    % Initialization of filter histories
    x_est = zeros(2,N);
    P_hist = zeros(2,N);
    NEES = zeros(2,N);
    NIS_A = NaN(2,N);
    NIS_B = NaN(2,N);
    % KF and EKF
    for c = 1:2

        x_prev = x0_est;
        P_prev = P0;

        for k = 1:N

            %% Prediction

            if k == 1

                x_pred = x_prev;
                P_pred = P_prev;

            else

                if c == 1

                    % Linear KF
                    Phi = Phi_0;

                    x_pred = h_bar + Phi*(x_prev - h_bar)+B_0*(u(k-1) - q_eq);
                else

                    % Extended Kalman Filter
                    assert(x_prev > 0);

                    x_pred = x_prev + dt/A*(u(k-1) - Cd*a*sqrt(2*g*x_prev));

                    Phi = 1 - dt*Cd*a*sqrt(g/2)/(A*sqrt(x_prev));

                end

                P_pred = Phi*P_prev*Phi' + Q;

            end

            %% Sensor A update

            innovation = z_A(k) - H_A*x_pred;

            S = H_A*P_pred*H_A' + R_A;
            K = P_pred*H_A'/S;
            NIS_A(c,k) = innovation^2/S;
            x_update = x_pred + K*innovation;
            P_update = (1-K*H_A)*P_pred;

            %% Sensor B update

            if ~isnan(z_B(k))

                innovation = z_B(k) - H_B*x_update;

                S = H_B*P_update*H_B' + R_B;
                K = P_update*H_B'/S;
                NIS_B(c,k) = innovation^2/S;
                x_update = x_update + K*innovation;
                P_update = (1-K*H_B)*P_update;

            end

            %% Store results

            x_est(c,k) = x_update;
            P_hist(c,k) = P_update;

            x_prev = x_update;
            P_prev = P_update;
            NEES(c,k) = (x_update - x_true(k))^2/P_update;

        end

    end

    NEES_MC(:,:,m) = NEES;
    NIS_A_MC(:,:,m) = NIS_A;
    NIS_B_MC(:,:,m) = NIS_B;

    err_run = x_est - x_true;
    RMSE_MC(:,m) = sqrt(mean(err_run.^2,2));
    RMSE_post_MC(:,m) = sqrt(mean(err_run(:,idx_post).^2,2));

end



%% KF vs EKF (last Monte Carlo realization only)

err = x_est - x_true;

figure;

subplot(3,1,1);
plot(t,x_true,'k--','LineWidth',2);
hold on;
plot(t,x_est(1,:),'r');
plot(t,x_est(2,:),'b');
legend('True state','KF','EKF');
ylabel('Water level [m]');
grid on;

subplot(3,1,2);
plot(t,err(1,:),'r');
hold on;
plot(t,err(2,:),'b');
legend('KF','EKF');
ylabel('Estimation error [m]');
grid on;

subplot(3,1,3);
plot(t,P_hist(1,:),'r');
hold on;
plot(t,P_hist(2,:),'b');
legend('KF','EKF');
xlabel('Time [s]');
ylabel('Covariance [m^2]');
grid on;

RMSE_last = sqrt(mean(err.^2,2));
Bias_last = mean(err,2);

disp(table(RMSE_last,Bias_last,'RowNames',{'KF','EKF'}));

%% Monte Carlo accuracy summary

% Mean and sample standard deviation of per-run RMSE [m].
RMSE_mean = mean(RMSE_MC,2);
RMSE_std = std(RMSE_MC,0,2);
RMSE_post_mean = mean(RMSE_post_MC,2);
RMSE_post_std = std(RMSE_post_MC,0,2);

disp(table(RMSE_mean,RMSE_std,RMSE_post_mean,RMSE_post_std,...
    'RowNames',{'KF','EKF'}));

% Relative reduction of the ensemble means, not the mean of run-wise ratios.
Improvement_pct = 100*(1-RMSE_mean(2)/RMSE_mean(1));
Improvement_post_pct = 100*(1-RMSE_post_mean(2)/RMSE_post_mean(1));

% Paired difference: positive values favor EKF.
Paired_RMSE_reduction_mean = mean(RMSE_MC(1,:)-RMSE_MC(2,:));
Paired_RMSE_reduction_std = std(RMSE_MC(1,:)-RMSE_MC(2,:));

fprintf('Reduction of mean RMSE (full interval): %.3f %%\n',Improvement_pct);
fprintf('Reduction of mean RMSE (t >= 10 s): %.3f %%\n',Improvement_post_pct);
fprintf('Paired RMSE reduction: mean %.6g m, std %.6g m\n',...
    Paired_RMSE_reduction_mean,Paired_RMSE_reduction_std);

%% Monte Carlo statistical analysis

ANEES = mean(NEES_MC,3);
ANIS_A = mean(NIS_A_MC,3);
ANIS_B = mean(NIS_B_MC,3);

alpha = 0.05;
nx = 1;

lower = 2*gammaincinv(alpha/2,M*nx/2)/M;
upper = 2*gammaincinv(1-alpha/2,M*nx/2)/M;

figure;

subplot(3,1,1);
plot(t,ANEES.');
yline(1,'k--');
yline(lower,'r--');
yline(upper,'r--');
ylabel('ANEES');
legend('KF','EKF','Expected value','Lower bound','Upper bound');
grid on;

subplot(3,1,2);
plot(t,ANIS_A.');
yline(1,'k--');
yline(lower,'r--');
yline(upper,'r--');
ylabel('ANIS A');
grid on;

subplot(3,1,3);
plot(t(idx_B),ANIS_B(:,idx_B).');
yline(1,'k--');
yline(lower,'r--');
yline(upper,'r--');
ylabel('ANIS B');
xlabel('Time [s]');
grid on;

ANEES_post = ANEES(:,idx_post);

Mean_ANEES = mean(ANEES_post,2);

Below_pct = 100*mean(ANEES_post < lower,2);
Inside_pct = 100*mean(ANEES_post >= lower & ANEES_post <= upper,2);
Above_pct = 100*mean(ANEES_post > upper,2);

Mean_ANIS_A = mean(ANIS_A(:,idx_post),2);
Mean_ANIS_B = mean(ANIS_B(:,idx_post),2,'omitnan');

disp(table(Mean_ANEES,Below_pct,Inside_pct,...
    Above_pct,Mean_ANIS_A,Mean_ANIS_B,...
    'RowNames',{'KF','EKF'}));