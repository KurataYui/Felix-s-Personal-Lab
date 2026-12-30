% Educational two-state KF: temperature and constant heating rate.
% Reorganized from learner's submitted script and discussion.
clear; clc; close all;
rng(7);

%% Simulation parameters
% 1: coupled state dynamics; 2: intentionally decoupled model
case_id = 1;

N = 100;
dt = 1;
t = (1:N)*dt;
heating_rate = 0.1;
sigma_z = 2;

% True states: 2-by-N; only temperature is measured.
x_true = [20 + heating_rate*t;
          heating_rate*ones(1,N)];

%% Kalman filter parameters
switch case_id
    case 1
        Phi = [1,dt; 0,1];
        scenario = 'Coupled model';
    case 2
        Phi = eye(2);
        scenario = 'Decoupled model';
    otherwise
        error('Choose case_id equal to 1 or 2.');
end
H = [1,0];
Q = zeros(2,2);
R = sigma_z^2;
z = H*x_true + sigma_z*randn(1,N);
x_prev = [15;0];
P_prev = diag([5^2,0.2^2]);
I = eye(2);
assert(isequal(size(z),[1,N]));

%% Preallocation
x_est = zeros(2,N);
P_hist = zeros(2,2,N);
K_hist = zeros(2,N);
innovation = zeros(1,N);

%% Kalman filter loop
for k = 1:N
    % State and covariance prediction
    x_pred = Phi*x_prev;
    P_pred = Phi*P_prev*transpose(Phi) + Q;

    % Measurement innovation and gain
    innovation(k) = z(k) - H*x_pred;
    S = H*P_pred*transpose(H) + R;
    K = P_pred*transpose(H)/S;

    % Posterior state and covariance
    x_update = x_pred + K*innovation(k);
    P_update = (I-K*H)*P_pred;

    % Store a state vector, a covariance matrix and a gain vector
    x_est(:,k) = x_update;
    P_hist(:,:,k) = P_update;
    K_hist(:,k) = K;
    x_prev = x_update;
    P_prev = P_update;
end

%% State estimation results
figure('Name',scenario);
subplot(2,1,1);
plot(t,x_true(1,:),'k--','LineWidth',2); hold on;
plot(t,z,'.','Color',[0.6 0.6 0.6]);
plot(t,x_est(1,:),'b','LineWidth',2);
legend('True temperature','Measurements','KF estimate','Location','best');
xlabel('Time [s]'); ylabel('Temperature [degC]'); grid on;
subplot(2,1,2);
plot(t,x_true(2,:),'k--','LineWidth',2); hold on;
plot(t,x_est(2,:),'b','LineWidth',2);
legend('True heating rate','KF estimate','Location','best');
xlabel('Time [s]'); ylabel('Heating rate [degC/s]'); grid on;

%% Covariance and Kalman gain
figure('Name','Covariance');
subplot(3,1,1);
plot(t,squeeze(P_hist(1,1,:)),'LineWidth',2);
xlabel('Time [s]'); ylabel('P11 [degC^2]'); grid on;
subplot(3,1,2);
plot(t,squeeze(P_hist(2,2,:)),'LineWidth',2);
xlabel('Time [s]'); ylabel('P22 [(degC/s)^2]'); grid on;
subplot(3,1,3);
plot(t,squeeze(P_hist(1,2,:)),'LineWidth',2);
xlabel('Time [s]'); ylabel('P12 [degC^2/s]'); grid on;
figure('Name','Kalman gain components');
subplot(2,1,1);
plot(t,K_hist(1,:),'b','LineWidth',2);
xlabel('Time [s]'); ylabel('K1 [-]'); grid on;
subplot(2,1,2);
plot(t,K_hist(2,:),'r','LineWidth',2);
xlabel('Time [s]'); ylabel('K2 [1/s]'); grid on;
% The components have different units, hence separate axes.

%% Numerical evaluation (new; not reported in supplied screenshots)
error_est = x_est - x_true;
RMSE = sqrt(mean(error_est.^2,2));
mean_error = mean(error_est,2);
O = [H; H*Phi];
fprintf('%s\n',scenario);
fprintf('Observability rank: %d / %d\n',rank(O),2);
fprintf('Temperature RMSE: %.4f degC\n',RMSE(1));
fprintf('Heating rate RMSE: %.4f degC/s\n',RMSE(2));
fprintf('Mean temperature error: %.4f degC\n',mean_error(1));
fprintf('Mean heating rate error: %.4f degC/s\n',mean_error(2));
disp('Final posterior covariance:');
disp(P_hist(:,:,end));
