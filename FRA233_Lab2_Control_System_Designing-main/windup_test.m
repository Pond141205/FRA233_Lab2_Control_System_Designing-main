

% ตรวจสอบตัวแปร output ใน Workspace
if ~exist('output', 'var')
    error('ไม่พบตัวแปร "output" ใน Workspace');
end

setpoints = {'90', '180', '270', '360'};
colors = {'r', 'g', 'b', 'm'}; 

figure('Name', 'Windup Analysis: PID_out vs Vin', 'Position', [100, 100, 1000, 600]);

% --- กราฟที่ 1: PID_out (สัญญาณจาก Controller ก่อนเข้า Saturation) ---
subplot(2,1,1); hold on; grid on;
for i = 1:length(setpoints)
    sp = setpoints{i};
    % ดึงข้อมูล PID_out จาก Dataset
    pid_data = output.getElement(['PID_out', sp]).Values;
    plot(pid_data.Time, pid_data.Data, 'Color', colors{i}, 'LineWidth', 1.2, 'DisplayName', ['PID\_out ', sp, '°']);
end
title('Controller Output (PID\_out)');
ylabel('Voltage (V)');
legend('show', 'Location', 'eastoutside');

% --- กราฟที่ 2: Vin (สัญญาณที่จ่ายจริง หลังผ่าน Saturation) ---
subplot(2,1,2); hold on; grid on;
for i = 1:length(setpoints)
    sp = setpoints{i};
    % ดึงข้อมูล vin จาก Dataset
    vin_data = output.getElement(['vin', sp]).Values;
    plot(vin_data.Time, vin_data.Data, 'Color', colors{i}, 'LineWidth', 1.5, 'DisplayName', ['Vin ', sp, '°']);
end
title('Actual Applied Voltage (Vin)');
xlabel('Time (seconds)');
ylabel('Voltage (V)');
legend('show', 'Location', 'eastoutside');

hold off;