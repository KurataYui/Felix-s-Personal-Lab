% Exercise 03 - Multi-rate scalar Kalman filter.
% Consolidated from my two original multisensor KF scripts. No estimation toolbox.
clear; clc; close all;

%% Select scenario
% 1: constant, Q=0; 2: constant, Q=0.05
% 3: ramp, Q=0;     4: ramp, Q=0.05
case_id = 4;
rates = [0 0 0.1 0.1];              % true heating rate [degC/s]
Q_values = [0 0.05 0 0.05];         % discrete variance per step [degC^2]
assert(ismember(case_id,1:4), 'Select case_id from 1 to 4.');
heating_rate = rates(case_id);
Q = Q_values(case_id);

rng(7);
dt = 0.1; T_end = 100;
t = dt:dt:T_end;
N = numel(t);
x_true = 20 + heating_rate*t;
Phi = 1; H = 1;                     % deliberately constant-state model
sigma_A = 2; sigma_B = 0.5;
R_A = sigma_A^2; R_B = sigma_B^2;

%% Shared synthetic measurements (B is available every second)
z_A = x_true + sigma_A*randn(1,N);
z_B = NaN(1,N);
idx_B = 10:10:N;
z_B(idx_B) = x_true(idx_B) + sigma_B*randn(1,numel(idx_B));

%% A only, B only, A+B (sequential, without intervening propagation)
use_A = [true false true];
use_B = [false true true];
names = {'KF A','KF B','KF A+B'};
colors = [0.85 0.15 0.15; 0.1 0.6 0.1; 0.1 0.25 0.85];
x_est = zeros(3,N);
P_hist = zeros(3,N);
K_A_hist = NaN(3,N);
K_B_hist = NaN(3,N);
innovation_A = NaN(3,N);
innovation_B = NaN(3,N);

for c = 1:3
    x_prev = 15; P_prev = 25;       % independent and identical prior
    for k = 1:N
        % Prediction, once per time step
        x_update = Phi*x_prev;
        P_update = Phi*P_prev*Phi' + Q;
        if use_A(c)
            innovation_A(c,k) = z_A(k) - H*x_update;
            S = H*P_update*H' + R_A;
            K = P_update*H'/S;
            x_update = x_update + K*innovation_A(c,k);
            P_update = (1-K*H)*P_update;
            K_A_hist(c,k) = K;
        end
        if use_B(c) && ~isnan(z_B(k))
            innovation_B(c,k) = z_B(k) - H*x_update;
            S = H*P_update*H' + R_B;
            K = P_update*H'/S;
            x_update = x_update + K*innovation_B(c,k);
            P_update = (1-K*H)*P_update;
            K_B_hist(c,k) = K;
        end
        x_est(c,k) = x_update;
        P_hist(c,k) = P_update;
        x_prev = x_update; P_prev = P_update;
    end
end

% Model-implied covariance ordering, not a guarantee of realized RMSE.
assert(all(P_hist(:) >= 0));
assert(all(P_hist(3,:) <= min(P_hist(1,:),P_hist(2,:)) + 1e-12));

%% Performance assessment
% I originally evaluated these metrics in the MATLAB command window.
% Error sign: estimate minus truth. Post-transient window is t >= 10 s.
err = x_est - x_true;
idx = t >= 10;
RMSE = sqrt(mean(err.^2,2));
Bias = mean(err,2);
RMSE_post = sqrt(mean(err(:,idx).^2,2));
Bias_post = mean(err(:,idx),2);
Results = table(RMSE,Bias,RMSE_post,Bias_post,'RowNames',names);
fprintf('Case %d: heating rate %.2f degC/s, Q = %.2f degC^2\n', ...
    case_id,heating_rate,Q);
disp(Results);

%% State, covariance, and full/post-transient RMSE comparison
figure;
subplot(3,1,1);
plot(t,x_true,'k--','LineWidth',2); hold on;
plot(t,z_A,'.','Color',[.6 .6 .6]);
plot(t,z_B,'.','Color',[.3 .3 .3]);
for c = 1:3
    plot(t,x_est(c,:),'Color',colors(c,:),'LineWidth',1.5);
end
legend([{'True state','Measurements A','Measurements B'},names]);
xlabel('Time [s]'); ylabel('Temperature [degC]'); grid on;

subplot(3,1,2); hold on;
for c = 1:3
    plot(t,P_hist(c,:),'Color',colors(c,:),'LineWidth',1.5);
end
legend(names); xlabel('Time [s]'); ylabel('Covariance P [degC^2]'); grid on;

subplot(3,1,3);
bar([RMSE,RMSE_post]); xticklabels(names);
legend('Full run','t >= 10 s'); ylabel('RMSE [degC]'); grid on;

%% Final five seconds: resolved covariance cycle
idx = t >= 95;
figure; hold on;
for c = 1:3
    plot(t(idx),P_hist(c,idx),'Color',colors(c,:),'LineWidth',1.5);
end
legend(names); xlabel('Time [s]'); ylabel('Covariance P [degC^2]'); grid on;
fprintf('Final-window covariance min/max by filter [degC^2]:\n');
disp(table(min(P_hist(:,idx),[],2),max(P_hist(:,idx),[],2), ...
    'VariableNames',{'P_min','P_max'},'RowNames',names));

%% Fused gains
figure; hold on;
plot(t,K_A_hist(3,:),'k','LineWidth',1.5);
plot(t(idx_B),K_B_hist(3,idx_B),'ro','MarkerSize',4);
legend('Sensor A gain','Sensor B gain');
xlabel('Time [s]'); ylabel('Kalman gain'); grid on;
