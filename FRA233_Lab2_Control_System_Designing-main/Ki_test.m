% ตรวจสอบตัวแปรใน Workspace

if ~exist('output', 'var')

error('ไม่พบตัวแปร "output" ใน Workspace');

end

setpoints = {'90', '180', '270', '360'};

colors = {'r', 'g', 'b', 'm'};

figure('Name', 'P Controller Performance Analysis');

hold on; grid on;

for i = 1:length(setpoints)

sp_val = setpoints{i};

try

feedback = output.getElement(['Feedback', sp_val]).Values;

setpoint = output.getElement(['Set Point', sp_val]).Values;

error_sig = output.getElement(['q_error', sp_val]).Values;


% คำนวณ Steady-state Error

ess = mean(abs(error_sig.Data(end-50:end)));


% พล็อตเส้น Feedback และระบุชื่อพร้อมค่า ess ใน Legend

displayName = sprintf('Actual %s° (e_{ss}=%.4f rad)', sp_val, ess);

plot(feedback.Time, feedback.Data, 'Color', colors{i}, 'LineWidth', 1.5, 'DisplayName', displayName);


% พล็อตเส้น Setpoint (เส้นประ)

plot(setpoint.Time, setpoint.Data, '--', 'Color', colors{i}, 'LineWidth', 1.0, 'HandleVisibility', 'off');


catch ME

fprintf('Error loading %s: %s\n', sp_val, ME.message);

end

end

title('Position Response: Comparison and Steady-state Error Analysis');

xlabel('Time (seconds)');

ylabel('Position (rad)');

legend('Location', 'northeast'); % แสดง Legend ที่รวมค่า Error ไว้แล้ว

hold off; 