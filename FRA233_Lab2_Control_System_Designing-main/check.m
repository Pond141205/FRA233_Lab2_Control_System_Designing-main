
% ตรวจสอบตัวแปร output
if ~exist('output', 'var')
    error('ไม่พบตัวแปร "output" ใน Workspace');
end

setpoints = {'90', '180', '270', '360'};
colors = {'r', 'g', 'b', 'm'}; 

% กำหนดเกณฑ์มาตรฐานจาก Table 2
OS_LIMIT  = 5.0;       % % (Overshoot)
TS_LIMIT  = 2.5;       % seconds (Settling Time)
ESS_LIMIT = 0.004;     % rad (Absolute Steady-state Error)

fprintf('\n--- Strict Validation Report: Requirement Part 2.2 ---\n');
fprintf('%-10s | %-8s | %-8s | %-10s | %-8s\n', 'Setpoint', 'OS(%)', 'Ts(s)', '|ess|(rad)', 'Result');
fprintf('------------------------------------------------------------\n');

figure('Name', 'Requirement 2.2: Strict Performance Analysis', 'Position', [100, 100, 1100, 600]);
hold on; grid on;

for i = 1:length(setpoints)
    sp_val = setpoints{i};
    try
        % ดึงข้อมูลสัญญาณ
        feedback = output.getElement(['Feedback', sp_val]).Values;
        setpoint = output.getElement(['Set Point', sp_val]).Values;
        q_error = output.getElement(['q_error', sp_val]).Values;
        
        t = feedback.Time;
        data = feedback.Data;
        target = setpoint.Data(end);
        
        % 1. คำนวณ Overshoot (%)
        peak_val = max(data);
        os_pct = ((peak_val - target) / target) * 100;
        if os_pct < 0, os_pct = 0; end
        
        % 2. คำนวณ Settling Time (2% Threshold)
        tol = 0.02 * abs(target);
        idx_outside = find(abs(data - target) > tol, 1, 'last');
        ts = t(idx_outside); if isempty(ts), ts = 0; end
        
        % 3. คำนวณ Absolute Steady-state Error
        ess = mean(abs(q_error.Data(end-50:end)));
        
        % --- Strict Logic Verification ---
        % ต้องผ่านทั้ง 3 เงื่อนไข ถึงจะให้สถานะ PASSED
        is_os_pass  = (os_pct <= OS_LIMIT);
        is_ts_pass  = (ts <= TS_LIMIT);
        is_ess_pass = (ess <= ESS_LIMIT);
        
        if is_os_pass && is_ts_pass && is_ess_pass
            final_status = 'PASSED';
        else
            final_status = 'FAILED';
        end
        
        % แสดงผลตาราง
        fprintf('%-10s | %-8.2f | %-8.2f | %-10.5f | %-8s\n', ...
            [sp_val, ' deg'], os_pct, ts, ess, final_status);
            
        % พล็อตกราฟพร้อมระบุสถานะใน Legend
        displayName = sprintf('%s°: %s (OS:%.1f%%, Ts:%.1fs, e:%.4f)', ...
            sp_val, final_status, os_pct, ts, ess);
            
        plot(t, data, 'Color', colors{i}, 'LineWidth', 1.5, 'DisplayName', displayName);
        plot(setpoint.Time, setpoint.Data, '--', 'Color', colors{i}, 'HandleVisibility', 'off');
        
    catch ME
        fprintf('Error processing %s: %s\n', sp_val, ME.message);
    end
end

% ตกแต่งกราฟ
title('Position Response: Part 2.2 Validation (Strict Criteria)');
xlabel('Time (seconds)');
ylabel('Position (rad)');
legend('Location', 'eastoutside', 'FontSize', 9);
hold off;