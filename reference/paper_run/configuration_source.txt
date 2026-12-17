function cfg=configuration()
    %CONFIGURATION Public experiment defaults. State values use rad and rad/s.
    % Experiment name (output grouping only).
    cfg.experimentName = "three_comp";
    root=fileparts(mfilename('fullpath'));

    % delta is both the prediction interval and the controller update period [s].
    cfg.delta=.025;
    cfg.N=5;
    cfg.physical=struct('m',.5,'l',.5,'b',.05,'g',9.81);
    cfg.Sx=diag([.2,1]);
    cfg.su=1;
    % Pfは保存係数を渡さず、OCP構築のたびに現在のモデルからidareで再設計する。
    cfg.Q=diag([20,2]);
    cfg.R=.1;
    cfg.physicalStateLimits=[deg2rad(10);deg2rad(50)];
    cfg.physicalInputLimit=4;
    cfg.referenceTolerance=1e-10;
    cfg.rootTolerance=5e-14;
    % Fixed-iteration ADMM and common SQP time scale.
    cfg.rhoADMM=.175;
    cfg.admmIterations=16;
    cfg.tauS=.06; % SQP common time scale [s].

    %% Compensators
    % name: unique label (case-insensitive). kind controls the state dimension.
    % mode selects explicit coefficients, a derived gain, or a numerical search.
    cfg.compensators = struct([]);
    
    id = 1;
    % STATIC/MANUAL: alphaD is the positive gain. No internal state.
    cfg.compensators(id).name = "NONE";
    cfg.compensators(id).mode = "MANUAL";
    cfg.compensators(id).kind = "STATIC";
    cfg.compensators(id).alpha = struct( ...
        'alphaA', [], 'alphaB', [], 'alphaC', [], 'alphaD', 1);
    cfg.compensators(id).auto = struct();

    % STATIC/AUTO: the log grids select intervals for fminbnd.
    % LogTolerance sets TolX. MaxEvaluations caps all true evaluations.
    id = id+1;
    cfg.compensators(id).name = "OPT_STATIC";
    cfg.compensators(id).kind = "STATIC";
    cfg.compensators(id).mode = "AUTO";
    cfg.compensators(id).auto = struct( ...
        'alphaD_range',[.01,10], 'GridSize',101, 'CheckGridSize',201, ...
        'LogTolerance',1e-5, 'MaxEvaluations',1000, 'cacheMode','AUTO');

    id = id+1;
    % DYNAMIC/AUTO: search alphaA, alphaD and alphaDC (the DC gain, distinct from alphaC).
    % Log grids select up to Starts initial points per grid for patternsearch.
    % LogTolerance sets MeshTolerance. MaxEvaluations caps all true evaluations.
    cfg.compensators(id).name = "OPT";
    cfg.compensators(id).mode = "AUTO";
    cfg.compensators(id).kind = "DYNAMIC";
    cfg.compensators(id).alpha = struct( ...
        'alphaA', [], 'alphaB', [], 'alphaC', [], 'alphaD', []);
    cfg.compensators(id).auto = struct( ...
        'alphaA_range', [.05,50], 'alphaD_range', [0.01,10], ...
        'alphaDC_range', [.01,10], ...
        'GridSize', 11, 'CheckGridSize', 9, 'Starts', 4, ...
        'LogTolerance', 1e-5, 'MaxEvaluations', 6000, 'cacheMode', 'AUTO');


    % % STATIC/DERIVED: use the resolved alphaD of a named DYNAMIC entry.
    % % HIGH_FREQUENCY works with either a MANUAL or an AUTO source.
    % id = id+1;
    % cfg.compensators(id).name = "GAIN_HF";
    % cfg.compensators(id).kind = "STATIC";
    % cfg.compensators(id).mode = "DERIVED";
    % cfg.compensators(id).derived = struct('source',"OPT",'method','HIGH_FREQUENCY');

    id = id+1;
    % DYNAMIC/MANUAL: specify all four finite Alpha coefficients.
    % Require alphaA > 0, alphaB ~= 0, alphaD > 0 and positive DC gain.
    % cfg.compensators(id).name = "manual_lead";
    % cfg.compensators(id).kind = "DYNAMIC";
    % cfg.compensators(id).mode = "MANUAL";
    % cfg.compensators(id).alpha = struct('alphaA',0.14667389222663013, ...
    %     'alphaB',0.14667389222663013,'alphaC',-0.26295261164610384, ...
    %     'alphaD',1.2629526116461038);

    cfg.duration=5;                 % seconds, integer multiple of delta
    cfg.scenarios=[];               % all columns of the 2-by-k physical initial states
    cfg.initialConditions=[deg2rad(2);0];
    cfg.integration=struct('RelTol',2e-12,'AbsTol',2e-14,'maxStepFraction',.25);
    cfg.fullValidation=true;        % independent finite-difference and held-map checks
    cfg.plot=struct('visible','off','font','Arial','fontSize',9,'lineWidth',1.3, ...
        'widthCm',19,'dpi',300,'formats',{{'fig','pdf','png'}});

    cfg.certificate=struct('mode','AUTO','schurMargin',0,'maximumDimension',512);
    cfg.analysis=struct('LinearComparisonSeconds',.2,'SettlingStateNorm',1e-3, ...
        'FitStart',.5,'PeakFloorRad',1e-9,'MinPeaks',3,'MaxPeriodCV',.03, ...
        'MaxLogRMS',.06,'MaxFrequencyCrossError',.02,'MaxRateCrossError',.15);
    cfg.figures=struct('types',{{'physical','errors','sum','spectrum','bode','contours', ...
        'linear','sweep','modes','envelope'}},'scenarios',[],'designs',{{}},'timeWindow',[]);
    cfg.storage=struct('resultRoot',fullfile(root,'outputs','results'),'cacheRoot',fullfile(root,'cache'));
end
