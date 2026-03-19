datasets = {'set90', 'set180', 'set270', 'set360'};
labels = {'90°', '180°', '270°', '360°'};
colors = {'r', 'g', 'b', 'm'}; 

figure('Name', 'P Controller Performance: Feedback vs Setpoint');
hold on; grid on;

for i = 1:length(datasets)
    % ตรวจสอบตัวแปรใน Workspace
    if evalin('base', sprintf('exist(''%s'', ''var'')', datasets{i}))
        ds = evalin('base', datasets{i});
        
        try
            % 1. ดึงข้อมูล Feedback (ค่าจริง)
            feedback = ds.getElement('Feedback').Values;
            % 2. ดึงข้อมูล Set Point (ค่าเป้าหมาย)
            setpoint = ds.getElement('Set Point').Values;
            
            % พล็อตเส้น Feedback (เส้นทึบ)
            plot(feedback.Time, feedback.Data, 'Color', colors{i}, ...
                'LineWidth', 1.5, 'DisplayName', ['Actual ', labels{i}]);
            
            % พล็อตเส้น Setpoint (เส้นประ) เพื่อเปรียบเทียบ Error
            plot(setpoint.Time, setpoint.Data, '--', 'Color', colors{i}, ...
                'LineWidth', 1.0, 'HandleVisibility', 'off'); % ปิด Legend ของเส้นประเพื่อไม่ให้รก
                
        catch
            warning('Required signals not found in %s. Check Signal Logging in Simulink.', datasets{i});
        end
    else
        fprintf('Warning: Dataset %s not found.\n', datasets{i});
    end
end

% ตกแต่งกราฟ
title('Position Response: Actual vs Target Setpoint');
xlabel('Time (seconds)');
ylabel('Position (rad)');
legend('show', 'Location', 'eastoutside');
hold off;