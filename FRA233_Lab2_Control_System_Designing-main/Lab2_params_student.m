% Pendulum Param
L = 0.1;     % [m]  (massless link)
mp = 0.05;   % [kg] (point mass)
g = 9.81;    % [m/s^2]
% Motor Param from experiment
eff = 1;
ke = 0.0687;
km = ke * eff ;
Lm = 4e-3;
R = 3;
b = 4.91e-06;
J = 3.35e-05;

sampling_time = 0.001;


% Define the Laplace variable
s = tf('s');

Plant = km / ((J*R + mp*L^2*R)*s^2 + (b*R + ke*km)*s + km);
Plant = minreal(Plant);


Kp = 0.139638;
Ki = 0.10223059;
Kd = 0 ;

Dis = 0.04;
st = 4;
Va =5;