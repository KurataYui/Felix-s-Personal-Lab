clear;
clc;
close all;

rng(7);

%% Simulation parameters

dt = 0.1;
T_end = 120;

t = 0:dt:T_end;
N = length(t);

%% Physical parameters

A = 0.05;       % Tank cross-sectional area [m^2]
a = 0.0005;     % Outlet area [m^2]
Cd = 0.62;      % Discharge coefficient
g = 9.81;       % Gravity [m/s^2]
rho = 1000;     % Water density [kg/m^3]

h0 = 0.5;       % True initial water level [m]

%% Input flow

q_eq = Cd*a*sqrt(2*g*h0); %  q required in order to maintain the eq. height of h0

u = q_eq*ones(1,N);

u(t >= 20 & t < 60) = 1.4*q_eq; % The tank fills up
u(t >= 60 & t < 90) = 0.6*q_eq; % The tank is progressively emptied

%% True physical state

x_true = zeros(1,N);
x_true(1) = h0;

for k = 1:N-1

    q_out = Cd*a*sqrt(2*g*x_true(k));

    h_dot = (u(k) - q_out)/A;

    x_true(k+1) = x_true(k) + dt*h_dot;

end

assert(all(x_true > 0));

%% Sensor parameters

sigma_A = 0.03;     % Level uncertainty [m]
sigma_B = 100;      % Pressure uncertainty [Pa]

H_A = 1;
H_B = rho*g;

R_A = sigma_A^2;
R_B = sigma_B^2;

%% Synthetic measurements

z_A = H_A*x_true + sigma_A*randn(1,N);

z_B = NaN(1,N);
idx_B = 11:10:N;

z_B(idx_B) = H_B*x_true(idx_B)+sigma_B*randn(1,length(idx_B));

%% Physical system and measurements

% figure;
% 
% subplot(2,1,1);
% 
% plot(t,u*1000,'k','LineWidth',1.5);
% xlabel('Time [s]');
% ylabel('Input flow [L/s]');
% grid on;
% 
% subplot(2,1,2);
% 
% plot(t,x_true,'k--','LineWidth',2);
% hold on;
% 
% plot(t,z_A,'.');
% plot(t,z_B/(rho*g),'.');
% 
% legend('True level','Sensor A','Sensor B');
% xlabel('Time [s]');
% ylabel('Water level [m]');
% grid on;

%% Kalman filter parameters

x0_est = 0.35;
P0 = 0.1^2;

Q = 1e-7;       % Process variance per step [m^2]

x_est = zeros(2,N);
P_hist = zeros(2,N);
NEES = zeros(2,N);
NIS_A = NaN(2,N);
NIS_B = NaN(2,N);

%% Fixed linearization

h_bar = 0.5; % Estate from which we linearize

Phi_0 = 1 - dt*Cd*a*sqrt(2*g)/(2*A*sqrt(h_bar)); % The jacobian derived from the modeling of how the tank empties 

B_0 = dt/A; % The coefficient that ponders the effect of the in-and-out flow equilibrium 

%% KF and EKF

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

%% KF vs EKF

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

RMSE = sqrt(mean(err.^2,2));
Bias = mean(err,2);

disp(table(RMSE,Bias,'RowNames',{'KF','EKF'}));

figure;

subplot(3,1,1);
plot(t,NEES);
yline(1,'k--');
ylabel('NEES');
legend('KF','EKF','Expected value');
grid on;

subplot(3,1,2);
plot(t,NIS_A);
yline(1,'k--');
ylabel('NIS A');
grid on;

subplot(3,1,3);
plot(t(idx_B),NIS_B(:,idx_B));
yline(1,'k--');
ylabel('NIS B');
xlabel('Time [s]');
grid on;

idx_post = t >= 10;

Mean_NEES = mean(NEES(:,idx_post),2);
Mean_NIS_A = mean(NIS_A(:,idx_post),2);
Mean_NIS_B = mean(NIS_B(:,idx_post),2,'omitnan');

disp(table(Mean_NEES,Mean_NIS_A,Mean_NIS_B,...
    'RowNames',{'KF','EKF'}));