function check_config(cfg)
    %CHECK_CONFIG モデル族の型/寸法/範囲のみを検査。証明の成立は別問題。
    % Fixed model schema shared by the simulator, producer and independent reader.
    fields={'delta';'N';'physical';'Sx';'su';'Q';'R';'physicalStateLimits'; ...
        'physicalInputLimit';'referenceTolerance';'rootTolerance';'rhoADMM'; ...
        'admmIterations';'tauS';'duration';'scenarios'; ...
        'initialConditions';'integration';'fullValidation';'plot'};
    assert(isstruct(cfg)&&isscalar(cfg)&&isequal(sort(fieldnames(cfg)),sort(fields)), ...
        'paper:UnsupportedField','Use the documented configuration schema;unknown/obsolete fields are rejected');
    positive={'delta','su','R','rhoADMM','tauS','referenceTolerance','rootTolerance','physicalInputLimit','duration'};
    for name=positive
        validateattributes(cfg.(name{1}),{'double'},{'scalar','real','finite','positive'},'configuration',name{1});
    end
    validateattributes(cfg.N,{'double'},{'scalar','integer','>=',1,'<=',20},'configuration','N');
    validateattributes(cfg.admmIterations,{'double'},{'scalar','integer','>=',1,'<=',128},'configuration','admmIterations');
    assert(isequal(sort(fieldnames(cfg.physical)),{'b';'g';'l';'m'}),'paper:PhysicalFields','Physical model fields must be m,l,b,g');
    for name={'m','l','g'}
        validateattributes(cfg.physical.(name{1}),{'double'},{'scalar','real','finite','positive'});
    end
    validateattributes(cfg.physical.b,{'double'},{'scalar','real','finite','nonnegative'});
    validateattributes(cfg.Sx,{'double'},{'size',[2,2],'real','finite'});
    assert(isequal(cfg.Sx,diag(diag(cfg.Sx)))&&all(diag(cfg.Sx)>0),'paper:Normalization','Only positive diagonal state normalization is supported');
    for name={'Q'}
        value=cfg.(name{1});
        validateattributes(value,{'double'},{'size',[2,2],'real','finite'});
        [~,flag]=chol(value);
        assert(isequal(value,value.')&&flag==0,'paper:Cost','Q must be symmetric positive definite');
    end
    validateattributes(cfg.physicalStateLimits,{'double'},{'size',[2,1],'real','finite','positive'});
    validateattributes(cfg.initialConditions,{'double'},{'2d','nrows',2,'real','finite','nonempty'});
    assert(isempty(cfg.scenarios)||(isrow(cfg.scenarios)&&all(isfinite(cfg.scenarios))&& ...
        all(cfg.scenarios==fix(cfg.scenarios))&&all(ismember(cfg.scenarios,1:size(cfg.initialConditions,2)))), ...
        'paper:Scenarios','scenarios must be empty (all columns) or valid column indices');
    assert(abs(cfg.duration/cfg.delta-round(cfg.duration/cfg.delta))<=1e-10,'paper:Duration','duration must be an integer multiple of delta');
    assert(isequal(sort(fieldnames(cfg.integration)),{'AbsTol';'RelTol';'maxStepFraction'}),'paper:IntegrationFields','Unexpected integration option');
    for name={'RelTol','AbsTol','maxStepFraction'}
        validateattributes(cfg.integration.(name{1}),{'double'},{'scalar','real','finite','positive'});
    end
    assert(cfg.integration.maxStepFraction<=1&&cfg.rootTolerance<cfg.referenceTolerance);
    assert(islogical(cfg.fullValidation)&&isscalar(cfg.fullValidation));
end
