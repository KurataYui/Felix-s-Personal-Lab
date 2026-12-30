clear;
clc;
close all;

rng(7);

%% Simulation parameters

N = 100;
dt = 1;

t = (1:N)*dt;

heating_rate = 0.1;
sigma_z = 2;

x_true=[20+heating_rate*t;
    heating_rate*ones(1,N)]; % 2x100 matrix where the first row contains the true temperature and the second one the true heating associated
H=[1,0];
z= H*x_true+sigma_z*randn(1,N);
%% Kalman filter parameters

Phi = [1,0; % to check the effect of dt in the KF, we can just remove dt
       0,1]; % this will allow us to check the K2, P22, P12 effect from the more precise modelling. 
Q = zeros(2,2);

R = sigma_z^2;

x_prev = [15;0];

P_prev = diag([5^2, 0.2^2]);

I = eye(2);
%% Preallocation

x_est = zeros(2,N); % estimation
P_hist = zeros(2,2,N); % historic record of P, the error covariance matrix
K_hist = zeros(2,N); % historic record of K, Kalman's gain

innovation = zeros(1,N); % historic record of the difference between the measurement produced by the estimate "a priori" and the measurement

%% Kalman filter loop
for i=1:N
    % 1. Prediction
    x_pred = Phi*x_prev; % + turns to - in the non constant model
    P_pred = Phi*P_prev*transpose(Phi)+Q; % Same with the error covariance
    % 2. Measurement innovation
    innovation(i) = z(i) - H*x_pred; % innovation is the difference between the measurement and the measurement that we expect from the a priori state
    % 3. Kalman gain
    S = H*P_pred*transpose(H)+R; % Covariance of the innovation
    K = P_pred*transpose(H)/S;
    % 4. Measurement update
    x_update = x_pred + K * innovation(i); % The new estimate of the state for the k-step, updated according to the kalman gain
    P_update = (I-K*H)*P_pred; % Posterior error covariance after incorporating the measurement information.
    % 5. Store results
    x_est(:,i) = x_update;
    P_hist(:,:,i) = P_update;
    K_hist(:,i) = K;
    % 6. Prepare next iteration
    x_prev = x_update;
    P_prev = P_update;
end 
%% State estimation results

figure;

subplot(2,1,1);

plot(t,x_true(1,:),'k--','LineWidth',2);
hold on;
plot(t,z,'.','Color',[0.6 0.6 0.6]);
plot(t,x_est(1,:),'b','LineWidth',2);

legend('True temperature','Measurements','KF estimate');
xlabel('Time [s]');
ylabel('Temperature [degC]');
grid on;

subplot(2,1,2);

plot(t,x_true(2,:),'k--','LineWidth',2);
hold on;
plot(t,x_est(2,:),'b','LineWidth',2);

legend('True heating rate','KF estimate');
xlabel('Time [s]');
ylabel('Heating rate [degC/s]');
grid on;

%% Covariance and Kalman gain

figure;

subplot(3,1,1);

plot(t,squeeze(P_hist(1,1,:)),'LineWidth',2);
xlabel('Time [s]');
ylabel('P11');
grid on;

subplot(3,1,2);

plot(t,squeeze(P_hist(2,2,:)),'LineWidth',2);
xlabel('Time [s]');
ylabel('P22');
grid on;

subplot(3,1,3);

plot(t,squeeze(P_hist(1,2,:)),'LineWidth',2);
xlabel('Time [s]');
ylabel('P12');
grid on;

figure;

plot(t,K_hist(1,:),'b','LineWidth',2);
hold on;
plot(t,K_hist(2,:),'r','LineWidth',2);

legend('Temperature gain','Heating rate gain');
xlabel('Time [s]');
ylabel('Kalman gain');
grid on;