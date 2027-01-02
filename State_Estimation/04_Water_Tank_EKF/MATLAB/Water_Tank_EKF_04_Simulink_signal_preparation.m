rng(7);
u_sim = [t(:),u(:)];
v_A = sigma_A*randn(1,N);
v_B = zeros(1,N);
v_B(idx_B) = sigma_B*randn(1,length(idx_B));

valid_B = zeros(1,N);
valid_B(idx_B) = 1;

v_A_sim = [t(:),v_A(:)];
v_B_sim = [t(:),v_B(:)];
valid_B_sim = [t(:),valid_B(:)];

x0_est_sl = 0.35;
P0 = 0.1^2;
A=0.05;
tank_params = [dt,A,Cd,a,g,rho,h_bar,q_eq, Q,R_A,R_B,x0_est_sl,P0];

numel(tank_params)