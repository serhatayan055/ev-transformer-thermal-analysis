%% Thermal and Lifetime Impact Analysis of EV Charging on a 400 kVA Transformer
% Electrical Energy Conversion (EEC) Design Project
% Category: Three-Phase Transformer
% References:
%   1) S. J. Chapman, Electric Machinery Fundamentals, 5th ed.
%   2) IEEE Std C57.91-2011 (Thermal & Insulation Aging Model)

clear; clc; close all;

%% 1. Transformer Nameplate & OC/SC Test Parameters (400 kVA, 34.5/0.4 kV, Dyn11, ONAN)
S_rated = 400;          % kVA
V_HV    = 34500;        % V (line-to-line)
V_LV    = 400;          % V (line-to-line)
f       = 50;           % Hz
a_LL    = V_HV / V_LV;  % Line-to-line turns ratio (86.25)

I_HV_rated = (S_rated * 1e3) / (sqrt(3) * V_HV);   % 6.69 A
I_LV_rated = (S_rated * 1e3) / (sqrt(3) * V_LV);   % 577.35 A

% Open-Circuit Test (LV side at rated voltage)
V_oc_L = 400;                  % V
P_oc   = 750;                  % W (core loss)
I_oc_L = 0.012 * I_LV_rated;   % 1.2% no-load current (6.93 A)

% Short-Circuit Test (HV side at rated current, uk = 4.5%)
u_k    = 0.045;
V_sc_L = u_k * V_HV;           % 1552.5 V
P_sc   = 4600;                 % W (full-load copper loss at 75 C)
I_sc_L = I_HV_rated;           % 6.69 A

%% 2. Per-Phase Equivalent Circuit (Chapman Method)
% Excitation branch (LV side, Y-connected)
V_oc_ph = V_oc_L / sqrt(3);
P_oc_ph = P_oc / 3;
I_oc_ph = I_oc_L;

Y_e    = I_oc_ph / V_oc_ph;
G_c    = P_oc_ph / (V_oc_ph^2);
B_m    = sqrt(Y_e^2 - G_c^2);
R_c_LV = 1 / G_c;
X_m_LV = 1 / B_m;

% Series impedance (HV wye-equivalent)
V_sc_ph = V_sc_L / sqrt(3);
P_sc_ph = P_sc / 3;
I_sc_ph = I_sc_L;

Z_eq_HV = V_sc_ph / I_sc_ph;
R_eq_HV = P_sc_ph / (I_sc_ph^2);
X_eq_HV = sqrt(Z_eq_HV^2 - R_eq_HV^2);

% Referred to LV side
R_eq_LV = R_eq_HV / (a_LL^2);
X_eq_LV = X_eq_HV / (a_LL^2);
Z_eq_LV = Z_eq_HV / (a_LL^2);

% Referred to HV side
R_c_HV = R_c_LV * (a_LL^2);
X_m_HV = X_m_LV * (a_LL^2);

% Per-unit values (Base: 400 kVA, 400 V)
Z_base_LV = (V_LV^2) / (S_rated * 1e3);
R_pu = R_eq_LV / Z_base_LV;
X_pu = X_eq_LV / Z_base_LV;
Z_pu = Z_eq_LV / Z_base_LV;

fprintf('=== EQUIVALENT CIRCUIT PARAMETERS ===\n');
fprintf('R_eq (LV / HV / pu): %.2f mOhm  |  %.2f Ohm  |  %.4f pu\n', R_eq_LV*1e3, R_eq_HV, R_pu);
fprintf('X_eq (LV / HV / pu): %.2f mOhm  |  %.2f Ohm  |  %.4f pu\n', X_eq_LV*1e3, X_eq_HV, X_pu);
fprintf('Z_eq (LV / HV / pu): %.2f mOhm  |  %.2f Ohm  |  %.4f pu\n', Z_eq_LV*1e3, Z_eq_HV, Z_pu);
fprintf('R_c  (LV / HV / pu): %.2f Ohm   |  %.3f MOhm |  %.2f pu\n', R_c_LV, R_c_HV/1e6, R_c_LV/Z_base_LV);
fprintf('X_m  (LV / HV / pu): %.2f Ohm   |  %.2f kOhm |  %.2f pu\n\n', X_m_LV, X_m_HV/1e3, X_m_LV/Z_base_LV);

%% 3. 24-Hour Load Profiles and Ambient Temperature (3 Scenarios)
hours = 0:23;

% Scenario A: Residential base load (kVA), PF = 0.90 lagging
S_base = [156 140 128 122 124 136 ...
          168 212 238 228 220 232 ...
          248 244 240 256 288 328 ...
          356 364 360 344 284 208];
PF_base = 0.90;
P_base  = S_base * PF_base;
Q_base  = S_base * sin(acos(PF_base));

% EV Fleet: 20 EVs (10 x 7.4 kW + 10 x 11 kW = 184 kW, 4 h/day = 736 kWh/day)
PF_ev = 0.98;

% Scenario B: Uncontrolled evening charging (18:00 - 22:00 -> indices 19:22)
P_ev_B = zeros(1, 24);
P_ev_B(19:22) = 184.0;
Q_ev_B = P_ev_B * tan(acos(PF_ev));

% Scenario C: Smart off-peak charging (00:00 - 06:00 -> indices 1:6)
P_ev_C = zeros(1, 24);
P_ev_C(1:6) = 736.0 / 6.0;   % 122.67 kW per hour
Q_ev_C = P_ev_C * tan(acos(PF_ev));

% Diurnal warm-season ambient temperature profile (deg C)
theta_A_hr = [27.0 26.5 26.0 26.0 26.0 26.5 ...
              27.5 29.0 31.0 33.0 35.0 36.5 ...
              37.5 38.0 38.0 38.0 37.5 37.0 ...
              36.0 35.0 33.5 32.0 30.0 28.5];

% Combine active and reactive power for each scenario
P_all = {P_base, P_base + P_ev_B, P_base + P_ev_C};
Q_all = {Q_base, Q_base + Q_ev_B, Q_base + Q_ev_C};
names = {'Scenario A (No EV)', 'Scenario B (Uncontrolled EV)', 'Scenario C (Smart EV)'};

%% 4. IEEE Std C57.91-2011 Thermal Model Parameters (ONAN, 65 C rise)
dTheta_TO_R  = 55.0;              % Rated top-oil rise over ambient (C)
dTheta_H_R   = 25.0;              % Rated hot-spot rise over top-oil (C)
R_loss       = P_sc / P_oc;       % Loss ratio (6.133)
n_exp        = 0.8;               % Oil exponent
m_exp        = 0.8;               % Winding exponent
tau_TO       = 2.5;               % Oil thermal time constant (h)
tau_W        = 0.1;               % Winding thermal time constant (h)
L_normal_hrs = 180000;            % Normal insulation life (hours)
L_normal_yrs = L_normal_hrs/8760; % 20.55 years

steps_per_hr = 12;                % 5-minute time step
dt           = 1 / steps_per_hr;
n_cycles     = 5;                 % Repeat 5 days to reach periodic steady state

% Preallocate storage for plotting and summary
S_mat      = zeros(3, 24);
Ploss_mat  = zeros(3, 24);
thetaH_mat = zeros(3, 24 * steps_per_hr);
life_vec   = zeros(1, 3);

fprintf('=== 24-HOUR ELECTRICAL, THERMAL & LIFETIME RESULTS ===\n');
fprintf('%-28s | Peak(kVA) | Load(%%) | E_cu(kWh) | Eff(%%) | VR(%%) | T_Hmax(C) | F_EQA | Life(yrs)\n', 'Scenario');
fprintf('%s\n', repmat('-', 1, 108));

for sc = 1:3
    P_hr  = P_all{sc};
    Q_hr  = Q_all{sc};
    S_hr  = sqrt(P_hr.^2 + Q_hr.^2);
    PF_hr = P_hr ./ S_hr;
    K_hr  = S_hr / S_rated;

    % Electrical losses and all-day efficiency
    P_fe_hr  = (P_oc / 1000) * ones(1, 24);
    P_cu_hr  = (K_hr.^2) * (P_sc / 1000);
    P_tot_hr = P_fe_hr + P_cu_hr;

    E_out  = sum(P_hr);
    E_fe   = sum(P_fe_hr);
    E_cu   = sum(P_cu_hr);
    E_loss = E_fe + E_cu;
    eta_all_day = (E_out / (E_out + E_loss)) * 100;

    % Peak-hour Voltage Regulation (Chapman exact phasor)
    [S_peak, idx_peak] = max(S_hr);
    PF_peak = PF_hr(idx_peak);
    K_peak  = K_hr(idx_peak);

    I_s_mag = (S_peak * 1e3) / (sqrt(3) * V_LV);
    phi_pk  = acos(PF_peak);
    I_s_ph  = I_s_mag * (cos(-phi_pk) + 1i * sin(-phi_pk));
    V_s_ph  = V_LV / sqrt(3);
    V_p_ref = V_s_ph + I_s_ph * (R_eq_LV + 1i * X_eq_LV);
    VR_peak = ((abs(V_p_ref) - abs(V_s_ph)) / abs(V_s_ph)) * 100;

    % Thermal & Arrhenius Aging Simulation
    dTheta_TO = dTheta_TO_R * ((K_hr(1)^2 * R_loss + 1) / (R_loss + 1))^n_exp;
    dTheta_H  = dTheta_H_R * (K_hr(1)^(2 * m_exp));

    theta_TO_day = zeros(1, 24 * steps_per_hr);
    theta_H_day  = zeros(1, 24 * steps_per_hr);
    F_AA_day     = zeros(1, 24 * steps_per_hr);

    for cyc = 1:n_cycles
        idx_sub = 0;
        for h = 1:24
            K     = K_hr(h);
            t_amb = theta_A_hr(h);
            dTO_u = dTheta_TO_R * ((K^2 * R_loss + 1) / (R_loss + 1))^n_exp;
            dH_u  = dTheta_H_R * (K^(2 * m_exp));

            for s = 1:steps_per_hr
                dTheta_TO = dTheta_TO + (dTO_u - dTheta_TO) * (1 - exp(-dt / tau_TO));
                dTheta_H  = dTheta_H  + (dH_u  - dTheta_H)  * (1 - exp(-dt / tau_W));
                t_TO = t_amb + dTheta_TO;
                t_H  = t_TO + dTheta_H;
                f_aa = exp((15000 / 383) - (15000 / (t_H + 273)));

                if cyc == n_cycles
                    idx_sub = idx_sub + 1;
                    theta_TO_day(idx_sub) = t_TO;
                    theta_H_day(idx_sub)  = t_H;
                    F_AA_day(idx_sub)     = f_aa;
                end
            end
        end
    end

    F_EQA    = mean(F_AA_day);
    life_yrs = L_normal_yrs / F_EQA;

    % Save for plotting
    S_mat(sc, :)      = S_hr;
    Ploss_mat(sc, :)  = P_tot_hr;
    thetaH_mat(sc, :) = theta_H_day;
    life_vec(sc)      = life_yrs;

    fprintf('%-28s | %9.1f | %7.1f | %9.2f | %6.2f | %5.2f | %9.1f | %5.3f | %8.1f\n', ...
        names{sc}, S_peak, K_peak*100, E_cu, eta_all_day, VR_peak, max(theta_H_day), F_EQA, life_yrs);
end

%% 5. Plots
t_hr_plot = 0:24;
t_sub     = linspace(0, 24, 24 * steps_per_hr);

% Figure 1: 24-Hour Load Profile
figure(1);
stairs(t_hr_plot, [S_mat(1,:) S_mat(1,end)], 'b-', 'LineWidth', 1.8); hold on;
stairs(t_hr_plot, [S_mat(2,:) S_mat(2,end)], 'r-', 'LineWidth', 1.8);
stairs(t_hr_plot, [S_mat(3,:) S_mat(3,end)], 'g--', 'LineWidth', 1.8);
yline(S_rated, 'k:', 'LineWidth', 1.5);
grid on; xlim([0 24]); xticks(0:3:24);
xlabel('Time of Day (Hours)');
ylabel('Apparent Power Demand (kVA)');
title('24-Hour Transformer Load Profile');
legend('Scenario A (No EV)', 'Scenario B (Uncontrolled EV)', ...
       'Scenario C (Smart EV)', 'Rated Capacity (400 kVA)', 'Location', 'northwest');

% Figure 2: 24-Hour Total Power Losses
figure(2);
stairs(t_hr_plot, [Ploss_mat(1,:) Ploss_mat(1,end)], 'b-', 'LineWidth', 1.8); hold on;
stairs(t_hr_plot, [Ploss_mat(2,:) Ploss_mat(2,end)], 'r-', 'LineWidth', 1.8);
stairs(t_hr_plot, [Ploss_mat(3,:) Ploss_mat(3,end)], 'g--', 'LineWidth', 1.8);
yline((P_oc + P_sc)/1000, 'k:', 'LineWidth', 1.5);
grid on; xlim([0 24]); xticks(0:3:24);
xlabel('Time of Day (Hours)');
ylabel('Total Power Loss (kW)');
title('24-Hour Transformer Power Losses (Core + Copper)');
legend('Scenario A (No EV)', 'Scenario B (Uncontrolled EV)', ...
       'Scenario C (Smart EV)', 'Rated Full-Load Loss (5.35 kW)', 'Location', 'northwest');

% Figure 3: 24-Hour Winding Hot-Spot Temperature
figure(3);
plot(t_sub, thetaH_mat(1,:), 'b-', 'LineWidth', 1.8); hold on;
plot(t_sub, thetaH_mat(2,:), 'r-', 'LineWidth', 1.8);
plot(t_sub, thetaH_mat(3,:), 'g--', 'LineWidth', 1.8);
yline(110, 'k:', 'LineWidth', 1.5);
grid on; xlim([0 24]); xticks(0:3:24);
xlabel('Time of Day (Hours)');
ylabel('Winding Hot-Spot Temperature (°C)');
title('24-Hour Winding Hot-Spot Temperature (IEEE C57.91)');
legend('Scenario A (No EV)', 'Scenario B (Uncontrolled EV)', ...
       'Scenario C (Smart EV)', 'IEEE Reference Limit (110 °C)', 'Location', 'northwest');

% Figure 4: Estimated Insulation Life Comparison (capped at 30 yrs for display)
figure(4);
display_life = min(life_vec, 30);
bar(display_life, 0.5); hold on;
yline(L_normal_yrs, 'r--', 'LineWidth', 1.5);
grid on; ylim([0 36]);
set(gca, 'XTickLabel', {'Scenario A (No EV)', 'Scenario B (Uncontrolled EV)', 'Scenario C (Smart EV)'});
ylabel('Estimated Insulation Life (Years)');
title('Estimated Transformer Insulation Lifetime');
legend('Estimated Life (Capped at 30 yrs)', 'IEEE Normal Life (20.55 yrs)', 'Location', 'northeast');