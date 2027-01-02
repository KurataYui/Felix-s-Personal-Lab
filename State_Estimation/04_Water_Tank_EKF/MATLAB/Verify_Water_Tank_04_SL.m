% Compare a saved Simulink model with the deterministic MATLAB reference.
% Run Water_Tank_EKF_04.m and Water_Tank_EKF_04_Simulink_signal_preparation.m
% first. The model logs h_all_sl = [truth, KF, EKF] and P_all_sl = [KF, EKF].

model_file = fullfile(fileparts(mfilename('fullpath')), '..', ...
                      'Simulink', 'Water_Tank_04_SL.slx');
assert(isfile(model_file), 'The final saved Simulink model is required.');
assert(numel(tank_params) == 13 && isscalar(A), 'Check the tank parameters.');

load_system(model_file);
[~, model_name] = fileparts(model_file);
out = sim(model_name, 'ReturnWorkspaceOutputs', 'on');

H_SL = out.h_all_sl.Data;
P_SL = out.P_all_sl.Data;

H_ref = [x_true(:),x_est.'];
P_ref = P_hist.';

assert(isequal(size(H_SL), size(H_ref)), 'Height dimensions do not match.');
assert(isequal(size(P_SL), size(P_ref)), 'Covariance dimensions do not match.');
assert(max(abs(out.h_all_sl.Time(:)-t(:))) < 1e-10, 'Height timestamps differ.');
assert(max(abs(out.P_all_sl.Time(:)-t(:))) < 1e-10, 'Covariance timestamps differ.');

Max_error_H = max(abs(H_SL-H_ref),[],1);
Max_error_P = max(abs(P_SL-P_ref),[],1);

Signal = {'True height'; 'KF height'; 'EKF height'; ...
          'KF covariance'; 'EKF covariance'};
Unit = {'m'; 'm'; 'm'; 'm^2'; 'm^2'};
Max_absolute_difference = [Max_error_H(:); Max_error_P(:)];
disp(table(Signal, Unit, Max_absolute_difference));

% Absolute tolerances for this double-precision scalar test.
assert(all(Max_error_H < 1e-12), 'Height equivalence test failed.');
assert(all(Max_error_P < 1e-12), 'Covariance equivalence test failed.');
