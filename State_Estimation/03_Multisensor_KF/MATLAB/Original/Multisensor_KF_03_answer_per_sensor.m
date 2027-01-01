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

%% Preallocation
x_est = zeros(3,N);
P_hist = zeros(3,N);

K_A_hist = NaN(1,N);
K_B_hist = NaN(1,N);

innovation_A = NaN(1,N);
innovation_B = NaN(1,N);

use_A = [true, false, true];
use_B = [false, true, true];


for c = 1:3
    x_prev = 15;
    P_prev = 5^2;

    for k = 1:N

        % Prediction
        x_update = Phi*x_prev;
        P_update = Phi*P_prev*transpose(Phi) + Q;

        % Sensor A
        if use_A(c)

            innovation = z_A(k) - H*x_update;
            S = H*P_update*transpose(H) + R_A;
            K = P_update*transpose(H)/S;

            x_update = x_update + K*innovation;
            P_update = (1-K*H)*P_update;

        end

        % Sensor B
        if use_B(c) && ~isnan(z_B(k))

            innovation = z_B(k) - H*x_update;
            S = H*P_update*transpose(H) + R_B;
            K = P_update*transpose(H)/S;

            x_update = x_update + K*innovation;
            P_update = (1-K*H)*P_update;

        end

        % Store results
        x_est(c,k) = x_update;
        P_hist(c,k) = P_update;

        x_prev = x_update;
        P_prev = P_update;

    end
end


figure;

subplot(3,1,1);

plot(t,x_true,'k--','LineWidth',2);
hold on;
plot(t,z_A,'.','Color',[0.6 0.6 0.6]);
plot(t,z_B,'.','Color',[0.3 0.3 0.3]);
plot(t,x_est(1,:),'r','LineWidth',1.5);
plot(t,x_est(2,:),'g','LineWidth',1.5);
plot(t,x_est(3,:),'b','LineWidth',2);

legend('True state','Measurements A','Measurements B','KF A','KF B','KF A+B');
xlabel('Time [s]');
ylabel('Temperature [degC]');
grid on;

subplot(3,1,2);

plot(t,P_hist(1,:),'r','LineWidth',2);
hold on;
plot(t,P_hist(2,:),'b','LineWidth',2);
plot(t,P_hist(3,:),'g','LineWidth',2);
legend('KF A','KF B','KF A+B');
xlabel('Time [s]');
ylabel('Covariance P [degC^2]');
grid on;

RMSE = sqrt(mean((x_est - x_true).^2, 2));

subplot(3,1,3);

bar(RMSE);
xticklabels({'KF A','KF B','KF A+B'});
ylabel('RMSE [degC]');
grid on;