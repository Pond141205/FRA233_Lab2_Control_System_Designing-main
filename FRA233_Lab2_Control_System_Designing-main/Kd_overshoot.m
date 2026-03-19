

% ตรวจสอบตัวแปร output ใน Workspace
if ~exist('output', 'var')
    error('ไม่พบตัวแปร "output" ใน Workspace กรุณารัน Simulation ก่อน');
end

setpoints = {'90', '180', '270', '360'};
colors = {'r', 'g', 'b', 'm'}; 

figure('Name', 'P Controller Performance: Overshoot Analysis', 'Position', [100, 100, 1100, 600]);
hold on; grid on;

fprintf('\n--- Overshoot Analysis Results (Requirement: OS <= 10%%) ---\n');
fprintf('%-10s | %-15s | %-15s\n', 'Setpoint', 'Overshoot (%)', 'Status');
fprintf('------------------------------------------------------------\n');

for i = 1:length(setpoints)
    sp_val = setpoints{i};
    try
        % ดึงข้อมูลจาก Dataset 'output'
        feedback = output.getElement(['Feedback', sp_val]).Values;
        setpoint = output.getElement(['Set Point', sp_val]).Values;
        
        % --- 1. คำนวณ Overshoot (%) ---
        % สูตร: ((Peak - Target) / Target) * 100
        peak_val = max(feedback.Data);
        target_val = setpoint.Data(end);
        
        overshoot_pct = ((peak_val - target_val) / target_val) * 100;
        if overshoot_pct < 0, overshoot_pct = 0; end % กรณีไม่มี overshoot (Underdamped)
        
        % ตรวจสอบเกณฑ์ Requirement
        status = 'PASSED';
        if overshoot_pct > 10, status = 'FAILED (>10%)'; end
        
        % แสดงผลใน Command Window
        fprintf('%-10s | %-15.2f | %-15s\n', sp_val, overshoot_pct, status);
        
        % --- 2. พล็อตกราฟ ---
        % ชื่อใน Legend แสดงเฉพาะองศาและค่า Overshoot
        displayName = sprintf('Actual %s° (OS: %.1f%%)', sp_val, overshoot_pct);
        
        plot(feedback.Time, feedback.Data, 'Color', colors{i}, 'LineWidth', 1.5, 'DisplayName', displayName);
        plot(setpoint.Time, setpoint.Data, '--', 'Color', colors{i}, 'LineWidth', 1.0, 'HandleVisibility', 'off');
        
    catch ME
        fprintf('Error loading setpoint %s: %s\n', sp_val, ME.message);
    end
end

% ตกแต่งกราฟ
title('Position Response: Overshoot Validation (Requirement \leq 10%)');
xlabel('Time (seconds)');
ylabel('Position (rad)');
legend('Location', 'eastoutside', 'FontSize', 10);
hold off;