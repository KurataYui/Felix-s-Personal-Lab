% Educational scalar KF: synthetic temperature observations.
% Consolidated from the scripts discussed with the learner.
% Select one case, run the script, and inspect its output.
% This organized copy should be compared with the learner's original files.
clear; clc; close all;
rng(7);

%% Scenario selection
% 1: constant, Q=0
% 2: constant, Q=0.5
% 3: step,     Q=0
% 4: step,     Q=0.5
% 5: ramp,     Q=0, unknown heating
% 6: ramp,     Q=0.5, unknown heating
% 7: ramp,     Q=0, known heating
case_id = 1;

N = 100;
t = 1:N;
sigma_z = 2;
heating_rate = 0.1; % degC per sample, used only in ramp scenarios
x_true = 20*ones(1,N);
Q = 0;
u = 0; % Known process increment available to the estimator
switch case_id
    case 1
        scenario = 'Constant, Q=0';
    case 2
        scenario = 'Constant, Q=0.5';
        Q = 0.5;
    case 3
        scenario = 'Step, Q=0';
        x_true(51:end) = 24;
    case 4
        scenario = 'Step, Q=0.5';
        x_true(51:end) = 24;
        Q = 0.5;
    case 5
        scenario = 'Ramp, Q=0, unknown heating';
        x_true = 20 + heating_rate*(t-1);
    case 6
        scenario = 'Ramp, Q=0.5, unknown heating';
        x_true = 20 + heating_rate*(t-1);
        Q = 0.5;
    case 7
        scenario = 'Ramp, Q=0, known heating';
        x_true = 20 + heating_rate*(t-1);
        u = heating_rate;
    otherwise
        error('Choose case_id between 1 and 7.');
end

%% Observation and filter parameters
z = x_true + sigma_z*randn(1,N);
Phi = 1;
H = 1;
B = 1;
R = sigma_z^2;
x_prev = 15;
P_prev = 5^2;

%% Preallocation
x_est = zeros(1,N); % posterior state history
P_hist = zeros(1,N);
K_hist = zeros(1,N);
innovation = zeros(1,N);

%% Kalman filter loop
for k = 1:N
    % Prediction
    x_pred = Phi*x_prev + B*u;
    P_pred = Phi*P_prev*transpose(Phi) + Q;

    % Measurement innovation and gain
    innovation(k) = z(k) - H*x_pred;
    S = H*P_pred*transpose(H) + R;
    K = P_pred*transpose(H)/S;

    % Measurement update
    x_update = x_pred + K*innovation(k);
    P_update = (1-K*H)*P_pred;

    % Store posterior values and prepare next iteration
    x_est(k) = x_update;
    P_hist(k) = P_update;
    K_hist(k) = K;
    x_prev = x_update;
    P_prev = P_update;
end

%% Visualizations
figure('Name',scenario);
subplot(3,1,1);
plot(t,x_true,'k--','LineWidth',2); hold on;
plot(t,z,'.','Color',[0.6 0.6 0.6]);
plot(t,x_est,'b','LineWidth',2);
legend('True state','Measurements','KF estimate','Location','best');
xlabel('Iteration'); ylabel('Temperature [degC]'); grid on;
subplot(3,1,2);
plot(t,P_hist,'r','LineWidth',2);
xlabel('Iteration'); ylabel('P [degC^2]'); grid on;
subplot(3,1,3);
plot(t,K_hist,'LineWidth',2);
xlabel('Iteration'); ylabel('Kalman gain'); grid on;

%% Numerical evaluation (new; not reported in supplied screenshots)
error_est = x_est - x_true;
RMSE = sqrt(mean(error_est.^2));
mean_error = mean(error_est);
fprintf('%s\n',scenario);
fprintf('RMSE: %.4f degC\n',RMSE);
fprintf('Mean error: %.4f degC\n',mean_error);
fprintf('Final covariance: %.6f degC^2\n',P_hist(end));
fprintf('Final gain: %.6f\n',K_hist(end));
figure('Name','Error and modelled uncertainty');
plot(t,error_est,'b','LineWidth',1.5); hold on;
plot(t,2*sqrt(P_hist),'r--',t,-2*sqrt(P_hist),'r--');
yline(0,'k:');
xlabel('Iteration'); ylabel('Estimation error [degC]');
legend('Error','+2 sigma','-2 sigma','Location','best'); grid on;
