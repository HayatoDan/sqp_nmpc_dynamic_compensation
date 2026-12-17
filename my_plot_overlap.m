function my_plot_overlap(runFolder,savefolder,visible)
% Paper plotting, explicit inputs and standard handle-based legends.
if nargin<1, runFolder=fullfile(fileparts(mfilename('fullpath')),'reference','paper_run'); end
if nargin<2, savefolder=fullfile(fileparts(mfilename('fullpath')),'outputs','paper_figures'); end
if nargin<3, visible='off'; end
scope=release_environment; %#ok<NASGU>
release_output_guard(savefolder);
%% ファイル読み込み
context = load(fullfile(runFolder,"context.mat"));
cases = read_cases(runFolder);
caseIDs = cellfun(@(item)item.id,cases,'UniformOutput',false);
spectra_file = load(fullfile(runFolder,'linear_analysis.mat'));

%% 物理量プロット


if ~exist(savefolder, "dir")
    mkdir(savefolder);
end
autosave = "yes";

disp(caseIDs)


%% for NONE plot

ylim_c = 1.3;

if caseIDs{1}=="NONE_P01"
    disp("----NONE_P01----")

    q = cases{1}.q;
    record = spectra_file.linear(strcmp({spectra_file.linear.name},q.name));
    if isscalar(record)
        fprintf("%s: rho=%f\n",q.name,record.radius)
    end

    data = extract_data_for_plot(q,context,record);
    if record.radius<1
        data.convergence = true;
    else
        data.convergence = false;
    end

    data.ylim_c = ylim_c;

    figure("Visible",visible,"Name",sprintf("theta value for NONE_P01"))
    [~,hl] = plot_theta(data,[],"Limit");
    legend(hl,"Limit","Location","best")
    tuneFigure(gcf,"larger")
    apply_paper_layout(gcf,"NONE_P01_theta");
    saveFigure(savefolder,"NONE_P01_theta","Autosave",autosave)

    figure("Visible",visible,"Name",sprintf("omega value for NONE_P01"))
    [~,hl] = plot_omega(data,[],"Limit");
    legend(hl,"Limit","Location","best")
    tuneFigure(gcf,"larger")
    apply_paper_layout(gcf,"NONE_P01_omega");
    saveFigure(savefolder,"NONE_P01_omega","Autosave",autosave)

    figure("Visible",visible,"Name",sprintf("torque value for NONE_P01"))
    [~,hl] = plot_torque(data,[],"Limit");
    legend(hl,"Limit","Location","best")
    tuneFigure(gcf,"larger")
    apply_paper_layout(gcf,"NONE_P01_torque");
    saveFigure(savefolder,"NONE_P01_torque","Autosave",autosave)

    figure("Visible",visible,"Name",sprintf("decay check for NONE_P01"))
    plot_decay(data,[])
    tuneFigure(gcf,"larger")
    apply_paper_layout(gcf,"NONE_P01_decay");
    saveFigure(savefolder,"NONE_P01_decay","Autosave",autosave)
else
    disp("Not supposed ID order")
    return
end

if (caseIDs{2}=="OPT_STATIC_P01") && (caseIDs{3}=="OPT_P01")
    q_opt_static = cases{2}.q;
    record_opt_static = spectra_file.linear(strcmp({spectra_file.linear.name},q_opt_static.name));
    if isscalar(record_opt_static)
        fprintf("%s: rho=%f\n",q_opt_static.name,record_opt_static.radius)
    end
    data_opt_static = extract_data_for_plot(q_opt_static,context,record_opt_static);
    if record_opt_static.radius<1
        data_opt_static.convergence = true;
    else
        data_opt_static.convergence = false;
    end

    data_opt_static.ylim_c = ylim_c;

    q_opt = cases{3}.q;
    record_opt = spectra_file.linear(strcmp({spectra_file.linear.name},q_opt.name));
    if isscalar(record_opt)
        fprintf("%s: rho=%f\n",q_opt.name,record_opt.radius)
    end
    data_opt = extract_data_for_plot(q_opt,context,record_opt);
    if record_opt.radius<1
        data_opt.convergence = true;
    else
        data_opt.convergence = false;
    end
    data_opt.ylim_c = ylim_c;

    figure("Visible",visible,"Name",sprintf("theta value for OPTs"))
    hs = plot_theta(data_opt_static,"OPT_STATIC",[]);
    hold on
    [hd,hl] = plot_theta(data_opt,"OPT_DYNAMIC","Limit");
    legend([hs,hd,hl],{'OPT_STATIC','OPT_DYNAMIC','Limit'},"Location","best")
    tuneFigure(gcf,"larger")
    apply_paper_layout(gcf,"OPTs_P01_theta");
    saveFigure(savefolder,"OPTs_P01_theta","Autosave",autosave)

    figure("Visible",visible,"Name",sprintf("omega value for OPTs"))
    hs = plot_omega(data_opt_static,"OPT_STATIC",[]);
    hold on
    [hd,hl] = plot_omega(data_opt,"OPT_DYNAMIC","Limit");
    legend([hs,hd,hl],{'OPT_STATIC','OPT_DYNAMIC','Limit'},"Location","best")
    tuneFigure(gcf,"larger")
    apply_paper_layout(gcf,"OPTs_P01_omega");
    saveFigure(savefolder,"OPTs_P01_omega","Autosave",autosave)

    figure("Visible",visible,"Name",sprintf("torque value for OPTs"))
    hs = plot_torque(data_opt_static,"OPT_STATIC",[]);
    hold on
    [hd,hl] = plot_torque(data_opt,"OPT_DYNAMIC","Limit");
    legend([hs,hd,hl],{'OPT_STATIC','OPT_DYNAMIC','Limit'},"Location","best")
    tuneFigure(gcf,"larger")
    apply_paper_layout(gcf,"OPTs_P01_torque");
    saveFigure(savefolder,"OPTs_P01_torque","Autosave",autosave)

    figure("Visible",visible,"Name",sprintf("decay check for OPTs"))
    hs = plot_decay(data_opt_static,"OPT_STATIC");
    hold on
    hd = plot_decay(data_opt,"OPT_DYNAMIC");
    legend([hs,hd],{'OPT_STATIC','OPT_DYNAMIC'},"Location","best")
    tuneFigure(gcf,"larger")
    apply_paper_layout(gcf,"OPTs_P01_decay");
    saveFigure(savefolder,"OPTs_P01_decay","Autosave",autosave)

else
    disp("Not supposed ID order")
    return
end


end

function cases = read_cases(runFolder)
environment = paper_demonstration_proof.environment; %#ok<NASGU>
cases = monitor.load_cases(runFolder);
end

function style_figure
if exist('tuneFigure','file')
    tuneFigure
else
    set(findall(gcf,'-property','Interpreter'),'Interpreter','latex');
    grid on
end
end



function data=extract_data_for_plot(q,context,record)
n_ph_state = size(q.spec.initialConditions,1); % 物理状態次元
n_ph_input = size(q.spec.R,1); % 物理状態次元
N = q.spec.N;       % 予測ホライズン数
nZ = n_ph_state*(N+1) + n_ph_input*N;   % primal: 予測状態と予測入力
nG = 2*size(q.spec.physicalStateLimits,1)*(N+1)+...
    2*size(q.spec.physicalInputLimit,1)*N;          % 不等式数（上下box*(状態数+入力数)*ホライズン）
nE = n_ph_state*(N+1);       % 等式数（初期状態と予測式）
nP = nZ + nG + nE;  % SQP primal-dual次元
ix = 1:2;
ip = ix(end) + (1:nP);
if ip(end)<size(q.physical,1)
    dynamic = true;
    ichi = ip(end) + (1:nP);
else
    dynamic = false;
    ichi = [];
end

firstInputInP = n_ph_state*(N+1)+1;
pstar_zero = context.c.q0.p;
wstar_zero = context.c.wstar;


discrete_time = q.time;

if dynamic
    xpchiwd = [q.physical(ix,:);
        q.physical(ip,:)-pstar_zero;
        q.physical(ichi,:);
        q.warm-wstar_zero;
        q.held
        ];
else
    xpchiwd = [q.physical(ix,:);
        q.physical(ip,:)-pstar_zero;
        q.warm-wstar_zero;
        q.held
        ];
end

normsum_xpchiwd = vecnorm( ...
    record.transform * xpchiwd, 2, 1);

odetime = q.odeTime;
odex_scaled = q.odeState(ix,:);
odex = q.spec.Sx*odex_scaled;
odep = q.odeState(ip,:);
odeu_scaled = odep(firstInputInP,:);
odeu = q.spec.su * odeu_scaled;
if dynamic
    odechi = q.odeState(ichi,:);
end

ph_state_limit = q.spec.physicalStateLimits;
ph_input_limit = q.spec.physicalInputLimit;

timerange = [odetime(1),odetime(end)];

data.odetime = odetime;
data.odex = odex;
data.ph_state_limit = ph_state_limit;
data.ph_input_limit = ph_input_limit;
data.timerange = timerange;
data.odeu = odeu;
data.discrete_time = discrete_time;
data.normsum_xpchiwd = normsum_xpchiwd;

color_mat = orderedcolors("gem");
data.lim_color = color_mat(5,:);


end



function [h,hl] = plot_theta(data,line_legend,limit_legend)
if ~isempty(line_legend)
    h = plot(data.odetime, rad2deg(data.odex(1,:)),"DisplayName",line_legend);
else
    h = plot(data.odetime, rad2deg(data.odex(1,:)));
end

if ~isempty(limit_legend)
    hl = yline(rad2deg(data.ph_state_limit(1)),"--",...
        "Color",data.lim_color,...
        "DisplayName","Limit","LineWidth",3);
else
    hl = yline(rad2deg(data.ph_state_limit(1)),"--",...
        "Color",data.lim_color,...
        "LineWidth",3);
end
yline(-rad2deg(data.ph_state_limit(1)),"--",...
    "Color",data.lim_color,...
    "LineWidth",3)
xlabel("time[s]")
ylabel("Angle $$\theta$$ [deg]")
xlim(data.timerange)
if data.convergence
    ylim(data.ylim_c*rad2deg([-data.ph_state_limit(1),data.ph_state_limit(1)]))
else
    maxvalue = max(abs(data.odex(1,:)),[],"all");
    ylim(data.ylim_c*rad2deg([-maxvalue, maxvalue]))
end
grid on

end

function [h,hl] = plot_omega(data,line_legend,limit_legend)
if ~isempty(line_legend)
    h = plot(data.odetime, rad2deg(data.odex(2,:)),"DisplayName",line_legend);
else
    h = plot(data.odetime, rad2deg(data.odex(2,:)));
end

if ~isempty(limit_legend)
    hl = yline(-rad2deg(data.ph_state_limit(2)),"--",...
        "Color",data.lim_color,...
        "DisplayName","Limit","LineWidth",3);
else
    hl = yline(-rad2deg(data.ph_state_limit(2)),"--",...
        "Color",data.lim_color,...
        "LineWidth",3);
end
yline(rad2deg(data.ph_state_limit(2)),"--",...
    "Color",data.lim_color,...
    "LineWidth",3)
xlabel("time[s]")
ylabel("Ang. v. $$\dot \theta$$ [deg/s]")
xlim(data.timerange)
if data.convergence
    ylim(data.ylim_c*rad2deg([-data.ph_state_limit(2),data.ph_state_limit(2)]))
else
    maxvalue = max(abs(data.odex(2,:)),[],"all");
    ylim(data.ylim_c*rad2deg([-maxvalue, maxvalue]))
end
grid on

end


function [h,hl] = plot_torque(data,line_legend,limit_legend)
if ~isempty(line_legend)
    h = plot(data.odetime, data.odeu,"DisplayName",line_legend);
else
    h = plot(data.odetime, data.odeu);
end

if ~isempty(limit_legend)
    hl = yline(data.ph_input_limit,"--",...
        "Color",data.lim_color,...
        "DisplayName","Limit","LineWidth",3);
else
    hl = yline(data.ph_input_limit,"--",...
        "Color",data.lim_color,...
        "LineWidth",3);
end
yline(-data.ph_input_limit,"--",...
    "Color",data.lim_color,...
    "LineWidth",3)
xlabel("time[s]")
ylabel("Torque $$\tau$$ [Nm]")
xlim(data.timerange)
if data.convergence
    ylim(data.ylim_c*[-data.ph_input_limit,data.ph_input_limit])
else
    maxvalue = max(abs(data.odeu),[],"all");
    ylim(data.ylim_c*[-maxvalue, maxvalue])
end
grid on

end

function h = plot_decay(data,line_legend)
if ~isempty(line_legend)
    h = semilogy(data.discrete_time,data.normsum_xpchiwd,"DisplayName",line_legend);
else
    h = semilogy(data.discrete_time,data.normsum_xpchiwd);
end
xlabel("time[s]")
ylabel("$$d_\mathrm{equ}$$")
xlim(data.timerange)
if data.convergence
    ylim([10^(-4) 10^(1)])
else
    ylim([10^(0) 10^(3)])
end

grid on


end