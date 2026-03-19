
%% ===== Extract signals from Dataset =====

q_sig = output.getElement('q_out').Values;
qd_sig = output.getElement('qd_out').Values;

q_ref_sig = output.getElement('ref_q [rad]').Values;
qd_ref_sig = output.getElement('ref_qd [rad/s]').Values;

t = q_sig.Time;

q = squeeze(q_sig.Data);
qd = squeeze(qd_sig.Data);

q_ref = squeeze(q_ref_sig.Data);
qd_ref = squeeze(qd_ref_sig.Data);


%% ===== Overshoot calculation (Trajectory-safe) =====

%% ===== Errors =====

pos_err = q - q_ref;
vel_err = qd - qd_ref;
[pos_ref_peak,ref_pos_idx] = max(q_ref);
[pos_peak,pos_idx] = max(q);

pos_overshoot = max(0,(pos_peak-pos_ref_peak)/abs(pos_ref_peak)*100);

[vel_ref_peak,ref_vel_idx] = max(abs(qd_ref));
[vel_peak,vel_idx] = max(abs(qd));

vel_overshoot = max(0,(vel_peak-vel_ref_peak)/vel_ref_peak*100);

%% ===== Tracking error =====

pos_error = max(abs(pos_err));
vel_error = max(abs(vel_err));

%% ===== Requirements =====

req_pos_os = 2;
req_vel_os = 2;

req_pos_err = 4e-3;
req_vel_err = 0.02;

%% ===== PASS / FAIL =====

pass_pos_os = pos_overshoot <= req_pos_os;
pass_vel_os = vel_overshoot <= req_vel_os;

pass_pos_err = pos_error <= req_pos_err;
pass_vel_err = vel_error <= req_vel_err;

%% ===== Result Table =====

Requirement = [
"Position Overshoot"
"Velocity Overshoot"
"Position Error"
"Velocity Error"
];

Value = [
pos_overshoot
vel_overshoot
pos_error
vel_error
];

Limit = [
req_pos_os
req_vel_os
req_pos_err
req_vel_err
];

Unit = [
"%"
"%"
"rad"
"rad/s"
];

Pass = [
pass_pos_os
pass_vel_os
pass_pos_err
pass_vel_err
];

ResultTable = table(Requirement,Value,Limit,Unit,Pass)

%% ===== Plot =====

figure
tiledlayout(2,2,'TileSpacing','compact')

%% Position Tracking
nexttile

plot(t,q,'b','LineWidth',1.6)
hold on

plot(t,q_ref,'--k','LineWidth',1.6)

plot(t(pos_idx),pos_peak,'ro','MarkerSize',8,'LineWidth',2)

title('Position Tracking')
xlabel('Time (s)')
ylabel('rad')

legend('Actual','Reference','Overshoot','Location','best')

grid on


%% Velocity Tracking
nexttile

plot(t,qd,'b','LineWidth',1.6)
hold on

plot(t,qd_ref,'--k','LineWidth',1.6)

plot(t(vel_idx),qd(vel_idx),'ro','MarkerSize',8,'LineWidth',2)

title('Velocity Tracking')
xlabel('Time (s)')
ylabel('rad/s')

legend('Actual','Reference','Overshoot','Location','best')

grid on


%% Position Error
nexttile

plot(t,pos_err,'LineWidth',1.6)

hold on

yline(req_pos_err,'--r')
yline(-req_pos_err,'--r')

title('Position Error')
xlabel('Time (s)')
ylabel('rad')

legend('Error','Limit','Location','best')

grid on


%% Velocity Error
nexttile

plot(t,vel_err,'LineWidth',1.6)

hold on

yline(req_vel_err,'--r')
yline(-req_vel_err,'--r')

title('Velocity Error')
xlabel('Time (s)')
ylabel('rad/s')

legend('Error','Limit','Location','best')

grid on