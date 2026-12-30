clear;
clc;
close all;

rng(7);
%% Simulation parameters

N = 100;
t = 1:N;

heating_rate = 0.1; % Temperature increase per time step

x_true = 20 + heating_rate * (t-1);

sigma_z = 2;

z = x_true + sigma_z * randn(1,N);

%% Kalman filter parameters

Phi = 1;
H = 1;

Q = 0; % 1st run to 0, 2nd to 0.5 third as the first and the fourth as the second one
R = sigma_z^2;
B = 1;
u = heating_rate;
x_prev = 15;
P_prev = 5^2; % Relatively high initial covariance due to low confidence in the initial state estimate.
%% Preallocation
% Memory reserved previous to the start of the loop, so the vectors are not
% expanded continuously. 
% 
x_est = zeros(1,N); % variable de la estimacion actualizada
P_hist = zeros(1,N);
K_hist = zeros(1,N);
innovation = zeros(1,N);
%% Kalman filter loop

for k = 1:N

    % 1. Prediction
    %x_pred = Phi*x_prev + B*u; % Plus turns to -
    x_pred = Phi*x_prev + B*u; % + turns to - in the non constant model
    P_pred = Phi*P_prev*transpose(Phi)+Q; % Same with the error covariance    

    % 2. Measurement innovation
    innovation(k) = z(k) - H*x_pred; % innovation is the difference between the measurement and the measurement that we expect from the a priori state  

    % 3. Kalman gain
    S = H*P_pred*transpose(H)+R; % Covariance of the innovation
    K = P_pred*transpose(H)/S; 

    % 4. Measurement update
    x_update = x_pred + K * innovation(k); % The new estimate of the state for the k-step, updated according to the kalman gain
    P_update = (1-K*H)*P_pred; % Posterior error covariance after incorporating the measurement information.

    % 5. Store results
    x_est(k) = x_update;
    P_hist(k) = P_update;
    K_hist(k) = K;

    % 6. Prepare next iteration
    x_prev = x_update;
    P_prev = P_update;

end
%% Results

figure;

subplot(3,1,1);

plot(t,x_true,'k--','LineWidth',2);
hold on;
plot(t,z,'.','Color',[0.6 0.6 0.6]);
plot(t,x_est,'b','LineWidth',2);

legend('True state','Measurements','KF estimate');
xlabel('Iteration');
ylabel('Temperature');
grid on;

subplot(3,1,2);

plot(t,P_hist,'r','LineWidth',2);
xlabel('Iteration');
ylabel('Covariance P');
grid on;

subplot(3,1,3);

plot(t,K_hist,'LineWidth',2);
xlabel('Iteration');
ylabel('Kalman gain');
grid on;