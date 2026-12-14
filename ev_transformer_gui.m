function ev_transformer_gui()
%% EV Charging Thermal & Lifetime Impact Simulator (MATLAB GUI)
% EEE3003 - Electromechanical Energy Conversion Design Project
% Single-file interactive GUI (compatible with all MATLAB versions).
% Just open this file in MATLAB and click "Run".

    %% Create Main Figure Window
    fig = figure('Name', 'EV Charging Impact on 400 kVA Distribution Transformer', ...
                 'NumberTitle', 'off', ...
                 'Color', [0.95 0.96 0.98], ...
                 'Position', [100, 80, 1180, 680], ...
                 'MenuBar', 'none', ...
                 'ToolBar', 'figure');

    %% Title Banner
    uicontrol(fig, 'Style', 'text', ...
              'String', 'EV Charging Thermal & Lifetime Impact Simulator (400 kVA, 34.5/0.4 kV Dyn11)', ...
              'Units', 'normalized', 'Position', [0.02 0.935 0.96 0.05], ...
              'FontSize', 14, 'FontWeight', 'bold', ...
              'BackgroundColor', [0.11 0.31 0.45], ...
              'ForegroundColor', [1 1 1], ...
              'HorizontalAlignment', 'center');

    %% Left Panel: Simulation Inputs
    pIn = uipanel(fig, 'Title', 'Simulation Parameters', ...
                  'FontSize', 11, 'FontWeight', 'bold', ...
                  'BackgroundColor', [1 1 1], ...
                  'Units', 'normalized', 'Position', [0.02 0.04 0.27 0.87]);

    % Helper positions inside left panel
    lblX = 0.06; lblW = 0.56;
    edtX = 0.65; edtW = 0.29;
    rowH = 0.055;

    % 1. Rated Power (kVA)
    uicontrol(pIn, 'Style', 'text', 'String', 'Rated Power (kVA):', ...
              'Units', 'normalized', 'Position', [lblX 0.89 lblW rowH], ...
              'BackgroundColor', [1 1 1], 'HorizontalAlignment', 'left', 'FontSize', 10);
    hSrated = uicontrol(pIn, 'Style', 'edit', 'String', '400', ...
                        'Units', 'normalized', 'Position', [edtX 0.895 edtW rowH], ...
                        'FontSize', 10);

    % 2. Number of EVs
    uicontrol(pIn, 'Style', 'text', 'String', 'Number of EVs:', ...
              'Units', 'normalized', 'Position', [lblX 0.81 lblW rowH], ...
              'BackgroundColor', [1 1 1], 'HorizontalAlignment', 'left', 'FontSize', 10);
    hNumEV = uicontrol(pIn, 'Style', 'edit', 'String', '20', ...
                       'Units', 'normalized', 'Position', [edtX 0.815 edtW rowH], ...
                       'FontSize', 10);

    % 3. Avg Charger Power per EV (kW)
    uicontrol(pIn, 'Style', 'text', 'String', 'Avg. Charger Power (kW):', ...
              'Units', 'normalized', 'Position', [lblX 0.73 lblW rowH], ...
              'BackgroundColor', [1 1 1], 'HorizontalAlignment', 'left', 'FontSize', 10);
    hPev = uicontrol(pIn, 'Style', 'edit', 'String', '9.2', ...
                     'Units', 'normalized', 'Position', [edtX 0.735 edtW rowH], ...
                     'FontSize', 10);

    % 4. Daily Charging Hours (Scenario B)
    uicontrol(pIn, 'Style', 'text', 'String', 'Evening Charge Hours:', ...
              'Units', 'normalized', 'Position', [lblX 0.65 lblW rowH], ...
              'BackgroundColor', [1 1 1], 'HorizontalAlignment', 'left', 'FontSize', 10);
    hHrsEV = uicontrol(pIn, 'Style', 'edit', 'String', '4', ...
                       'Units', 'normalized', 'Position', [edtX 0.655 edtW rowH], ...
                       'FontSize', 10);

    % 5. Peak Ambient Temp (C)
    uicontrol(pIn, 'Style', 'text', 'String', 'Peak Ambient Temp (°C):', ...
              'Units', 'normalized', 'Position', [lblX 0.57 lblW rowH], ...
              'BackgroundColor', [1 1 1], 'HorizontalAlignment', 'left', 'FontSize', 10);
    hTamb = uicontrol(pIn, 'Style', 'edit', 'String', '38', ...
                      'Units', 'normalized', 'Position', [edtX 0.575 edtW rowH], ...
                      'FontSize', 10);

    % 6. Plot Selection Dropdown
    uicontrol(pIn, 'Style', 'text', 'String', 'Select Output Graph:', ...
              'Units', 'normalized', 'Position', [lblX 0.47 0.88 rowH], ...
              'BackgroundColor', [1 1 1], 'HorizontalAlignment', 'left', ...
              'FontSize', 10, 'FontWeight', 'bold');
    hPlotSel = uicontrol(pIn, 'Style', 'popupmenu', ...
                         'String', {'1. 24-Hour Load Profile (kVA)', ...
                                    '2. 24-Hour Total Power Losses (kW)', ...
                                    '3. Winding Hot-Spot Temperature (°C)', ...
                                    '4. Estimated Insulation Lifetime (Years)'}, ...
                         'Units', 'normalized', 'Position', [lblX 0.415 0.88 0.06], ...
                         'FontSize', 10, 'Callback', @(~,~) runSimulation());

    % Run & Reset Buttons
    uicontrol(pIn, 'Style', 'pushbutton', 'String', 'Run Simulation', ...
              'Units', 'normalized', 'Position', [lblX 0.31 0.88 0.075], ...
              'FontSize', 11, 'FontWeight', 'bold', ...
              'BackgroundColor', [0.11 0.31 0.45], 'ForegroundColor', [1 1 1], ...
              'Callback', @(~,~) runSimulation());

    uicontrol(pIn, 'Style', 'pushbutton', 'String', 'Reset Default Values', ...
              'Units', 'normalized', 'Position', [lblX 0.22 0.88 0.065], ...
              'FontSize', 10, ...
              'BackgroundColor', [0.88 0.90 0.93], ...
              'Callback', @(~,~) resetDefaults());

    % Equivalent Circuit Info Box
    hEqBox = uicontrol(pIn, 'Style', 'text', ...
                       'String', '', ...
                       'Units', 'normalized', 'Position', [lblX 0.03 0.88 0.165], ...
                       'BackgroundColor', [0.96 0.97 0.99], ...
                       'HorizontalAlignment', 'left', ...
                       'FontSize', 9, 'FontName', 'FixedWidth');

    %% Right Top: Interactive Plot Area
    axPos = [0.35 0.43 0.62 0.46];
    ax = axes('Parent', fig, 'Units', 'normalized', ...
              'Position', axPos, ...
              'Box', 'on', 'Color', [1 1 1]);

    %% Right Bottom: Results Summary Table & Thermal Status
    hStatus = uicontrol(fig, 'Style', 'text', ...
                        'String', 'Status: Ready', ...
                        'Units', 'normalized', 'Position', [0.31 0.315 0.67 0.045], ...
                        'FontSize', 10.5, 'FontWeight', 'bold', ...
                        'BackgroundColor', [0.95 0.96 0.98], ...
                        'HorizontalAlignment', 'center');

    hTable = uitable(fig, 'Units', 'normalized', ...
                     'Position', [0.31 0.04 0.67 0.265], ...
                     'FontSize', 10, ...
                     'ColumnName', {'Metric', 'Scenario A (No EV)', ...
                                    'Scenario B (Uncontrolled EV)', 'Scenario C (Smart EV)'}, ...
                     'ColumnWidth', {220, 165, 195, 165}, ...
                     'RowName', []);

    % Run once on startup with default report values
    runSimulation();

    %% Nested Callback: Reset Defaults
    function resetDefaults()
        set(hSrated, 'String', '400');
        set(hNumEV,  'String', '20');
        set(hPev,    'String', '9.2');
        set(hHrsEV,  'String', '4');
        set(hTamb,   'String', '38');
        set(hPlotSel,'Value',  1);
        runSimulation();
    end

    %% Nested Callback: Core Simulation & GUI Update
    function runSimulation()
        % Read user inputs safely
        S_rated = str2double(get(hSrated, 'String'));
        N_ev    = str2double(get(hNumEV,  'String'));
        P_perEV = str2double(get(hPev,    'String'));
        hrs_ev  = round(str2double(get(hHrsEV, 'String')));
        T_peak  = str2double(get(hTamb,   'String'));

        if any(isnan([S_rated, N_ev, P_perEV, hrs_ev, T_peak])) || ...
                S_rated <= 0 || N_ev < 0 || P_perEV < 0 || hrs_ev < 1 || hrs_ev > 6
            errordlg('Please enter valid positive numbers (Evening Charge Hours: 1 to 6).', 'Input Error');
            return;
        end

        % 1. Transformer Nameplate & OC/SC Test Parameters (scaled with S_rated)
        V_HV = 34500;
        V_LV = 400;
        a_LL = V_HV / V_LV;

        I_HV_rated = (S_rated * 1e3) / (sqrt(3) * V_HV);
        I_LV_rated = (S_rated * 1e3) / (sqrt(3) * V_LV);

        scale_S = S_rated / 400.0;
        P_oc    = 750.0 * scale_S;
        I_oc_L  = 0.012 * I_LV_rated;
        u_k     = 0.045;
        V_sc_L  = u_k * V_HV;
        P_sc    = 4600.0 * scale_S;
        I_sc_L  = I_HV_rated;

        % Chapman Equivalent Circuit
        V_oc_ph = V_LV / sqrt(3);
        Y_e     = I_oc_L / V_oc_ph;
        G_c     = (P_oc / 3) / (V_oc_ph^2);
        B_m     = sqrt(max(Y_e^2 - G_c^2, 1e-12));
        R_c_LV  = 1 / G_c;
        X_m_LV  = 1 / B_m;

        V_sc_ph = V_sc_L / sqrt(3);
        Z_eq_HV = V_sc_ph / I_sc_L;
        R_eq_HV = (P_sc / 3) / (I_sc_L^2);
        X_eq_HV = sqrt(max(Z_eq_HV^2 - R_eq_HV^2, 1e-12));

        R_eq_LV = R_eq_HV / (a_LL^2);
        X_eq_LV = X_eq_HV / (a_LL^2);

        eqText = sprintf(['Equivalent Circuit (LV Side):\n' ...
                          ' R_eq = %.2f mOhm  (HV: %.2f Ohm)\n' ...
                          ' X_eq = %.2f mOhm  (HV: %.2f Ohm)\n' ...
                          ' R_c  = %.2f Ohm   | X_m = %.2f Ohm\n' ...
                          ' P_oc = %.0f W | P_sc = %.0f W'], ...
                          R_eq_LV*1e3, R_eq_HV, X_eq_LV*1e3, X_eq_HV, ...
                          R_c_LV, X_m_LV, P_oc, P_sc);
        set(hEqBox, 'String', eqText);

        % 2. 24-Hour Load & Ambient Profiles
        S_base = [156 140 128 122 124 136 ...
                  168 212 238 228 220 232 ...
                  248 244 240 256 288 328 ...
                  356 364 360 344 284 208];
        PF_base = 0.90;
        P_base  = S_base * PF_base;
        Q_base  = S_base * sin(acos(PF_base));

        PF_ev   = 0.98;
        P_ev_tot = N_ev * P_perEV;
        E_ev_day = P_ev_tot * hrs_ev;

        % Scenario B: Uncontrolled evening starting at 18:00 (index 19)
        P_ev_B = zeros(1, 24);
        end_idx = min(24, 19 + hrs_ev - 1);
        P_ev_B(19:end_idx) = P_ev_tot;
        Q_ev_B = P_ev_B * tan(acos(PF_ev));

        % Scenario C: Smart off-peak shifted to 00:00-06:00 (indices 1:6)
        P_ev_C = zeros(1, 24);
        P_ev_C(1:6) = E_ev_day / 6.0;
        Q_ev_C = P_ev_C * tan(acos(PF_ev));

        % Diurnal Ambient Temperature shifted by user's Peak Ambient Temp
        theta_A_base = [27.0 26.5 26.0 26.0 26.0 26.5 ...
                        27.5 29.0 31.0 33.0 35.0 36.5 ...
                        37.5 38.0 38.0 38.0 37.5 37.0 ...
                        36.0 35.0 33.5 32.0 30.0 28.5];
        theta_A_hr = theta_A_base + (T_peak - 38.0);

        P_all = {P_base, P_base + P_ev_B, P_base + P_ev_C};
        Q_all = {Q_base, Q_base + Q_ev_B, Q_base + Q_ev_C};

        % 3. IEEE Std C57.91-2011 Thermal Model
        dTheta_TO_R  = 55.0;
        dTheta_H_R   = 25.0;
        R_loss       = P_sc / P_oc;
        n_exp        = 0.8;
        m_exp        = 0.8;
        tau_TO       = 2.5;
        tau_W        = 0.1;
        L_normal_yrs = 180000 / 8760;

        steps_per_hr = 12;
        dt           = 1 / steps_per_hr;
        n_cycles     = 5;

        S_mat      = zeros(3, 24);
        Ploss_mat  = zeros(3, 24);
        thetaH_mat = zeros(3, 24 * steps_per_hr);

        S_pk_v  = zeros(1, 3);
        K_pk_v  = zeros(1, 3);
        E_cu_v  = zeros(1, 3);
        eff_v   = zeros(1, 3);
        vr_v    = zeros(1, 3);
        tHmax_v = zeros(1, 3);
        feqa_v  = zeros(1, 3);
        life_v  = zeros(1, 3);

        for sc = 1:3
            P_hr  = P_all{sc};
            Q_hr  = Q_all{sc};
            S_hr  = sqrt(P_hr.^2 + Q_hr.^2);
            PF_hr = P_hr ./ S_hr;
            K_hr  = S_hr / S_rated;

            P_fe_hr  = (P_oc / 1000) * ones(1, 24);
            P_cu_hr  = (K_hr.^2) * (P_sc / 1000);
            P_tot_hr = P_fe_hr + P_cu_hr;

            E_out  = sum(P_hr);
            E_cu   = sum(P_cu_hr);
            E_loss = sum(P_tot_hr);
            eta_ad = (E_out / (E_out + E_loss)) * 100;

            [S_peak, idx_pk] = max(S_hr);
            PF_peak = PF_hr(idx_pk);
            I_s_mag = (S_peak * 1e3) / (sqrt(3) * V_LV);
            phi_pk  = acos(PF_peak);
            I_s_ph  = I_s_mag * (cos(-phi_pk) + 1i * sin(-phi_pk));
            V_s_ph  = V_LV / sqrt(3);
            V_p_ref = V_s_ph + I_s_ph * (R_eq_LV + 1i * X_eq_LV);
            VR_peak = ((abs(V_p_ref) - abs(V_s_ph)) / abs(V_s_ph)) * 100;

            % Thermal ODE
            dTheta_TO = dTheta_TO_R * ((K_hr(1)^2 * R_loss + 1) / (R_loss + 1))^n_exp;
            dTheta_H  = dTheta_H_R * (K_hr(1)^(2 * m_exp));
            theta_H_day = zeros(1, 24 * steps_per_hr);
            F_AA_day    = zeros(1, 24 * steps_per_hr);

            for cyc = 1:n_cycles
                idx_s = 0;
                for h = 1:24
                    K     = K_hr(h);
                    t_amb = theta_A_hr(h);
                    dTO_u = dTheta_TO_R * ((K^2 * R_loss + 1) / (R_loss + 1))^n_exp;
                    dH_u  = dTheta_H_R * (K^(2 * m_exp));
                    for s = 1:steps_per_hr
                        dTheta_TO = dTheta_TO + (dTO_u - dTheta_TO) * (1 - exp(-dt / tau_TO));
                        dTheta_H  = dTheta_H  + (dH_u  - dTheta_H)  * (1 - exp(-dt / tau_W));
                        t_H = t_amb + dTheta_TO + dTheta_H;
                        f_aa = exp((15000 / 383) - (15000 / (t_H + 273)));
                        if cyc == n_cycles
                            idx_s = idx_s + 1;
                            theta_H_day(idx_s) = t_H;
                            F_AA_day(idx_s)    = f_aa;
                        end
                    end
                end
            end

            F_EQA    = mean(F_AA_day);
            life_yrs = L_normal_yrs / F_EQA;

            S_mat(sc, :)      = S_hr;
            Ploss_mat(sc, :)  = P_tot_hr;
            thetaH_mat(sc, :) = theta_H_day;

            S_pk_v(sc)  = S_peak;
            K_pk_v(sc)  = (S_peak / S_rated) * 100;
            E_cu_v(sc)  = E_cu;
            eff_v(sc)   = eta_ad;
            vr_v(sc)    = VR_peak;
            tHmax_v(sc) = max(theta_H_day);
            feqa_v(sc)  = F_EQA;
            life_v(sc)  = life_yrs;
        end

        % 4. Update Summary Table
        lifeStr = cell(1, 3);
        for sc = 1:3
            if life_v(sc) > 20.55
                lifeStr{sc} = '>20.55 (Normal)';
            else
                lifeStr{sc} = sprintf('%.1f yrs', life_v(sc));
            end
        end

        tableData = {
            'Peak Load (kVA)',            sprintf('%.1f', S_pk_v(1)),  sprintf('%.1f', S_pk_v(2)),  sprintf('%.1f', S_pk_v(3));
            'Peak Loading (%)',           sprintf('%.1f%%', K_pk_v(1)),sprintf('%.1f%%', K_pk_v(2)),sprintf('%.1f%%', K_pk_v(3));
            'Daily Copper Loss (kWh)',    sprintf('%.2f', E_cu_v(1)),  sprintf('%.2f', E_cu_v(2)),  sprintf('%.2f', E_cu_v(3));
            'All-Day Efficiency (%)',     sprintf('%.2f%%', eff_v(1)), sprintf('%.2f%%', eff_v(2)), sprintf('%.2f%%', eff_v(3));
            'Peak Voltage Reg. (VR%)',    sprintf('%.2f%%', vr_v(1)),  sprintf('%.2f%%', vr_v(2)),  sprintf('%.2f%%', vr_v(3));
            'Peak Hot-Spot Temp (°C)',    sprintf('%.1f', tHmax_v(1)), sprintf('%.1f', tHmax_v(2)), sprintf('%.1f', tHmax_v(3));
            'Daily Aging Factor (F_EQA)', sprintf('%.3f', feqa_v(1)),  sprintf('%.3f', feqa_v(2)),  sprintf('%.3f', feqa_v(3));
            'Estimated Insulation Life',  lifeStr{1},                  lifeStr{2},                  lifeStr{3};
        };
        set(hTable, 'Data', tableData);

        % Update Thermal Status Indicator
        if tHmax_v(2) > 140
            set(hStatus, 'String', sprintf('WARNING (Scenario B): Overload %.1f%% | Hot-Spot %.1f °C (>140 °C Risk!) | Smart EV Restores %.1f °C', ...
                K_pk_v(2), tHmax_v(2), tHmax_v(3)), 'ForegroundColor', [0.75 0.1 0.1]);
        elseif tHmax_v(2) > 110
            set(hStatus, 'String', sprintf('CAUTION (Scenario B): Hot-Spot %.1f °C (>110 °C IEEE Limit) | Smart EV Reduces to %.1f °C', ...
                tHmax_v(2), tHmax_v(3)), 'ForegroundColor', [0.8 0.4 0.0]);
        else
            set(hStatus, 'String', sprintf('SAFE OPERATION: All scenarios stay below 110 °C IEEE reference limit (Max: %.1f °C)', ...
                tHmax_v(2)), 'ForegroundColor', [0.1 0.5 0.2]);
        end

        % 5. Update Plot (clean axes & legends completely)
        plotChoice = get(hPlotSel, 'Value');
        delete(findall(fig, 'Type', 'Legend'));
        if isgraphics(ax)
            delete(ax);
        end
        ax = axes('Parent', fig, 'Units', 'normalized', ...
                  'Position', axPos, ...
                  'Box', 'on', 'Color', [1 1 1]);
        hold(ax, 'on');
        t_hr  = 0:24;
        t_sub = linspace(0, 24, 24 * steps_per_hr);

        switch plotChoice
            case 1 % 24-Hour Load Profile
                stairs(ax, t_hr, [S_mat(1,:) S_mat(1,end)], 'b-',  'LineWidth', 1.8);
                stairs(ax, t_hr, [S_mat(2,:) S_mat(2,end)], 'r-',  'LineWidth', 2.0);
                stairs(ax, t_hr, [S_mat(3,:) S_mat(3,end)], 'g--', 'LineWidth', 1.8);
                plot(ax, [0 24], [S_rated S_rated], 'k:', 'LineWidth', 1.5);
                xlim(ax, [0 24]); set(ax, 'XTick', 0:3:24, 'XTickLabelMode', 'auto');
                xlabel(ax, 'Time of Day (Hours)');
                ylabel(ax, 'Apparent Power Demand (kVA)');
                title(ax, '24-Hour Transformer Load Profile');
                legend(ax, {'Scenario A (No EV)', 'Scenario B (Uncontrolled EV)', ...
                            'Scenario C (Smart EV)', sprintf('Rated Capacity (%.0f kVA)', S_rated)}, ...
                       'Location', 'northwest');

            case 2 % 24-Hour Power Losses
                stairs(ax, t_hr, [Ploss_mat(1,:) Ploss_mat(1,end)], 'b-',  'LineWidth', 1.8);
                stairs(ax, t_hr, [Ploss_mat(2,:) Ploss_mat(2,end)], 'r-',  'LineWidth', 2.0);
                stairs(ax, t_hr, [Ploss_mat(3,:) Ploss_mat(3,end)], 'g--', 'LineWidth', 1.8);
                rated_loss = (P_oc + P_sc) / 1000;
                plot(ax, [0 24], [rated_loss rated_loss], 'k:', 'LineWidth', 1.5);
                xlim(ax, [0 24]); set(ax, 'XTick', 0:3:24, 'XTickLabelMode', 'auto');
                xlabel(ax, 'Time of Day (Hours)');
                ylabel(ax, 'Total Power Loss (kW)');
                title(ax, '24-Hour Transformer Power Losses (Core + Copper)');
                legend(ax, {'Scenario A (No EV)', 'Scenario B (Uncontrolled EV)', ...
                            'Scenario C (Smart EV)', sprintf('Rated Loss (%.2f kW)', rated_loss)}, ...
                       'Location', 'northwest');

            case 3 % Winding Hot-Spot Temperature
                plot(ax, t_sub, thetaH_mat(1,:), 'b-',  'LineWidth', 1.8);
                plot(ax, t_sub, thetaH_mat(2,:), 'r-',  'LineWidth', 2.0);
                plot(ax, t_sub, thetaH_mat(3,:), 'g--', 'LineWidth', 1.8);
                plot(ax, [0 24], [110 110], 'k:', 'LineWidth', 1.5);
                xlim(ax, [0 24]); set(ax, 'XTick', 0:3:24, 'XTickLabelMode', 'auto');
                xlabel(ax, 'Time of Day (Hours)');
                ylabel(ax, 'Winding Hot-Spot Temperature (°C)');
                title(ax, '24-Hour Winding Hot-Spot Temperature (IEEE Std C57.91)');
                legend(ax, {'Scenario A (No EV)', 'Scenario B (Uncontrolled EV)', ...
                            'Scenario C (Smart EV)', 'IEEE Reference Limit (110 °C)'}, ...
                       'Location', 'northwest');

            case 4 % Estimated Insulation Life
                disp_life = min(life_v, 30);
                bar(ax, 1:3, disp_life, 0.48, 'FaceColor', [0.16 0.45 0.65]);
                plot(ax, [0.4 3.6], [L_normal_yrs L_normal_yrs], 'r--', 'LineWidth', 1.8);
                xlim(ax, [0.4 3.6]); ylim(ax, [0 36]);
                set(ax, 'XTick', 1:3, 'XTickLabel', {'Scenario A (No EV)', ...
                    'Scenario B (Uncontrolled EV)', 'Scenario C (Smart EV)'});
                ylabel(ax, 'Estimated Insulation Life (Years)');
                title(ax, 'Estimated Transformer Insulation Lifetime');
                legend(ax, {'Estimated Life (Capped at 30 yrs)', 'IEEE Normal Life (20.55 yrs)'}, ...
                       'Location', 'northeast');
        end
        grid(ax, 'on');
        hold(ax, 'off');
    end
end