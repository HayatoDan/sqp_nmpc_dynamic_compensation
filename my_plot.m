clear all
close all

for_paper = true;

runFolder = uigetdir("./outputs/", 'cases/が入った保存runを選択');
if isequal(runFolder, 0)
    return;
end
%% ファイル読み込み
context = load(fullfile(runFolder,"context.mat"));
cases = read_cases(runFolder);
caseIDs = cellfun(@(item)item.id,cases,'UniformOutput',false);
spectra_file = load(fullfile(runFolder,'linear_analysis.mat'));

%% 物理量プロット
if for_paper
    savefolder = fullfile(runFolder, "fig_for_paper");
    if ~exist(savefolder, "dir")
        mkdir(savefolder);
    end
    autosave = "yes";
    for i=1:numel(caseIDs)

        %%

        q = cases{i}.q;

        %% スペクトル半径調査
        record = spectra_file.linear(strcmp({spectra_file.linear.name},q.name));
        if isscalar(record)
            fprintf("%s: rho=%f\n",q.name,record.radius)
        end

        if record.radius<1
            convergence = true;
        else
            convergence = false;
        end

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

        ylim_c = 1.3;

        firstInputInP = n_ph_state*(N+1)+1;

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

        figure("Name",sprintf("theta value for %s",caseIDs{i}))
        plot(odetime, rad2deg(odex(1,:)))
        yline(rad2deg(ph_state_limit(1)),"r--",...
            "DisplayName","Limit","LineWidth",3)
        yline(-rad2deg(ph_state_limit(1)),"r--",...
            "LineWidth",3)
        xlabel("time[s]")
        ylabel("Angle $$\theta$$ [deg]")
        xlim(timerange)
        if convergence
            ylim(ylim_c*rad2deg([-ph_state_limit(1),ph_state_limit(1)]))
        else
            maxvalue = max(abs(odex(1,:)),[],"all");
            ylim(ylim_c*rad2deg([-maxvalue, maxvalue]))
        end
        grid on
        show_legend
        style_figure
        save_plot(savefolder,sprintf("%s_theta",caseIDs{i}),autosave)

        figure("Name",sprintf("omega value for %s",caseIDs{i}))
        plot(odetime, rad2deg(odex(2,:)))
        yline(-rad2deg(ph_state_limit(2)),"r--",...
            "DisplayName","Limit","LineWidth",3)
        yline(rad2deg(ph_state_limit(2)),"r--",...
            "LineWidth",3)
        xlabel("time[s]")
        ylabel("Angular vel. $$\omega$$ [deg/s]")
        xlim(timerange)
        if convergence
            ylim(ylim_c*rad2deg([-ph_state_limit(2),ph_state_limit(2)]))
        else
            maxvalue = max(abs(odex(2,:)),[],"all");
            ylim(ylim_c*rad2deg([-maxvalue, maxvalue]))
        end
        grid on
        show_legend
        style_figure
        save_plot(savefolder,sprintf("%s_omega",caseIDs{i}),autosave)

        figure("Name",sprintf("torque value for %s",caseIDs{i}))
        plot(odetime, odeu)
        yline(ph_input_limit,"r--",...
            "DisplayName","Limit","LineWidth",3)
        yline(-ph_input_limit,"r--",...
            "LineWidth",3)
        xlabel("time[s]")
        ylabel("Torque $$\tau$$ [Nm]")
        xlim(timerange)
        if convergence
            ylim(ylim_c*[-ph_input_limit,ph_input_limit])
        else
            maxvalue = max(abs(odeu),[],"all");
            ylim(ylim_c*[-maxvalue, maxvalue])
        end
        grid on
        show_legend
        style_figure
        save_plot(savefolder,sprintf("%s_tau",caseIDs{i}),autosave)


        %% 全変数減衰確認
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

        normsum_xpchiwd = vecnorm(xpchiwd);

        figure("Name",sprintf("convergence check for %s",caseIDs{i}))
        semilogy(discrete_time,normsum_xpchiwd)
        xlabel("time[s]")
        ylabel("$$d_\mathrm{eq}$$")
        xlim(timerange)
        if convergence
            ylim([10^(-4) 10^(1)])
        else
            ylim([10^(0) 10^(3)])
        end

        grid on

        style_figure
        save_plot(savefolder,sprintf("%s_conv",caseIDs{i}),autosave)

        % metric = D.metric;           % この1ケースの集計済み評価値



    end
else
    for i=1:numel(caseIDs)


        
        q = cases{i}.q;
        %% スペクトル半径調査
        record = spectra_file.linear(strcmp({spectra_file.linear.name},q.name));
        if isscalar(record)
            fprintf("%s: rho=%f\n",q.name,record.radius)
        end

        if record.radius<1
            convergence = true;
        else
            convergence = false;
        end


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

        figure("Name",sprintf("Physical value for %s",caseIDs{i}))
        tiledlayout("flow","TileSpacing","compact")
        nexttile
        plot(odetime, rad2deg(odex(1,:)))
        yline([-rad2deg(ph_state_limit(1)),rad2deg(ph_state_limit(1))],"r",...
            "DisplayName","Limit")
        xlabel("time[s]")
        ylabel("$$\theta$$ [deg]")
        xlim(timerange)
        grid on

        nexttile
        plot(odetime, rad2deg(odex(2,:)))
        yline([-rad2deg(ph_state_limit(2)),rad2deg(ph_state_limit(2))],"r",...
            "DisplayName","Limit")
        xlabel("time[s]")
        ylabel("$$\omega$$ [deg/s]")
        xlim(timerange)
        grid on

        nexttile
        plot(odetime, odeu)
        yline([-(ph_input_limit),(ph_input_limit)],"r",...
            "DisplayName","Limit")
        xlabel("time[s]")
        ylabel("torque [Nm]")
        xlim(timerange)
        grid on

        style_figure
        %% 全変数減衰確認
        pstar_zero = context.c.q0.p;
        wstar_zero = context.c.wstar;


        discrete_time = q.time;



        norm_odex = vecnorm(odex);
        norm_odep = vecnorm(odep-pstar_zero);

        norm_w = vecnorm(q.warm-wstar_zero);
        norm_d = vecnorm(q.held);




        figure("Name",sprintf("convergence check for %s",caseIDs{i}))
        tiledlayout("flow","TileSpacing","compact")

        nexttile
        plot(odetime,norm_odex)
        xlabel("time[s]")
        ylabel("$$\|x\|$$")
        xlim(timerange)
        grid on

        nexttile
        plot(odetime,norm_odep)
        xlabel("time[s]")
        ylabel("$$\|p-p^\star(0)\|$$")
        xlim(timerange)
        grid on

        if dynamic
            norm_odechi = vecnorm(odechi);
            nexttile
            plot(odetime,norm_odechi)
            xlabel("time[s]")
            ylabel("$$\|\chi\|$$")
            xlim(timerange)
            grid on
        end

        nexttile
        plot(discrete_time,norm_w)
        xlabel("time[s]")
        ylabel("$$\|w^{(0)}-w_0^\star\|$$")
        xlim(timerange)
        grid on

        nexttile
        plot(discrete_time,norm_d)
        xlabel("time[s]")
        ylabel("$$\|\overline{d}\|$$")
        xlim(timerange)
        grid on

        style_figure

        % metric = D.metric;           % この1ケースの集計済み評価値


        %% スペクトル半径調査
        record = spectra_file.linear(strcmp({spectra_file.linear.name},q.name));
        if isscalar(record)
            fprintf("%s: rho=%f\n",q.name,record.radius)
        end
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

function save_plot(folder,name,autosave)
    if autosave=="yes"
        savefig(gcf,fullfile(folder,string(name)+".fig"))
        exportgraphics(gcf,fullfile(folder,string(name)+".pdf"))
    end
end

function show_legend
    legend("show","Location","best");
end
