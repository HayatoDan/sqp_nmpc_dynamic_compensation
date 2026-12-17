function validate_configuration(cfg)
    %VALIDATE_CONFIGURATION 値の型・範囲・寸法を検査。安定性はここでは仮定しない。
    previous=path;
    addpath(fileparts(mfilename('fullpath')));
    env=portable.environment(previous); %#ok<NASGU>
    if isstruct(cfg)&&isscalar(cfg)&&isfield(cfg,'scenarios')&&~isempty(cfg.scenarios)
        validateattributes(cfg.scenarios,{'double'},{'row','integer','finite','positive'},'configuration','scenarios');
    end
    paper.check_config(cfg);
end
