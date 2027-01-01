clear;
clc;
close all;

rng(7);

%% Simulation parameters

dt = 0.1;
T_end = 100;

t = dt:dt:T_end;
N = length(t);
heating_rate = 0.1; % degC/s

x_true = 20 + heating_rate*t;
%x_true = 20 * ones(1,N); % used for the initial cases 
%% Sensor parameters

sigma_A = 2;
sigma_B = 0.5;

%% Sensor measurements

z_A = x_true + sigma_A * randn(1,N);
z_B = NaN(1,N);
idx_B = 10:10:N;
z_B(idx_B) = x_true(idx_B) + sigma_B*randn(1,length(idx_B));

%% Kalman filter parameters
% Using the sequential approach allows the use of the scalar approach
Phi = 1;
H = 1;

Q = 0.05; % The first case without periodicity was at 0
% The second case includes 0.05 which makes it so the error accumulates
% until the most trustworthy sensor comes into action, resetting it.


R_A = sigma_A^2;
R_B = sigma_B^2;

x_prev = 15;
P_prev = 5^2;

%% Preallocation

x_est = zeros(1,N);
P_hist = zeros(1,N);

K_A_hist = NaN(1,N);
K_B_hist = NaN(1,N);

innovation_A = NaN(1,N);
innovation_B = NaN(1,N);

for k = 1:N

    % 1. Prediction

    x_pred = Phi*x_prev;
    P_pred = Phi*P_prev*transpose(Phi) + Q;
    % 2. Sensor A measurement update

    innovation_A(k) = z_A(k) - H*x_pred;

    S_A = H*P_pred*transpose(H) + R_A;
    K_A = P_pred*transpose(H)/S_A;

    x_update = x_pred + K_A*innovation_A(k);
    P_update = (1-K_A*H)*P_pred;

    K_A_hist(k) = K_A;
    % 3. Sensor B measurement update (if available)

    if ~isnan(z_B(k))

        innovation_B(k) = z_B(k) - H*x_update;

        S_B = H*P_update*transpose(H) + R_B;
        K_B = P_update*transpose(H)/S_B;

        x_update = x_update + K_B*innovation_B(k);
        P_update = (1-K_B*H)*P_update;

        K_B_hist(k) = K_B;

    end

    % 4. Store results

    x_est(k) = x_update;
    P_hist(k) = P_update;

    % 5. Prepare next iteration

    x_prev = x_update;
    P_prev = P_update;

end


figure;

subplot(3,1,1);

plot(t,x_true,'k--','LineWidth',2);
hold on;
plot(t,z_A,'.','Color',[0.6 0.6 0.6]);
plot(t,z_B,'.','Color',[0.3 0.3 0.3]);
plot(t,x_est,'b','LineWidth',2);

legend('True state','Measurements A','Measurements B','KF estimate');
xlabel('Iteration');
ylabel('Temperature');
grid on;

subplot(3,1,2);

plot(t,P_hist,'r','LineWidth',2);
xlabel('Iteration');
ylabel('Covariance P');
grid on;

subplot(3,1,3);

plot(t,K_A_hist,'k','LineWidth',2);
hold on;

plot(t(idx_B),K_B_hist(idx_B),'ro',...
    'MarkerSize',4);

legend('Sensor A gain','Sensor B gain');
xlabel('Time [s]');
ylabel('Kalman gain');
grid on;