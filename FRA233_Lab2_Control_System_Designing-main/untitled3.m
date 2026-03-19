% ดึง signal จาก Dataset
y_sig = output.getElement(3);   % Feedback
r_sig = output.getElement(2);   % Set Point

y = y_sig.Values;
r = r_sig.Values;

t = y.Time;
y_data = y.Data;
r_data = r.Data;

% steady state
r_final = r_data(end);

% หา peak
[y_peak, idx_peak] = max(y_data);

% Peak time
peak_time = t(idx_peak);

% Overshoot (%)
overshoot = ((y_peak - r_final) / r_final) * 100;

% แสดงผล
fprintf('Peak Time = %.4f sec\n', peak_time);
fprintf('Overshoot = %.2f %%\n', overshoot);