function [resultDir,result]=redesign_compensators(outputRoot,certificateMode)
% MODE 3: original AUTO search; certificates optional (default OFF).
if nargin<1, outputRoot=[]; end
if nargin<2, certificateMode='OFF'; end
scope=release_environment; %#ok<NASGU>
cfg=paper_release_configuration('REDESIGN',outputRoot,certificateMode);
[resultDir,result]=run_experiment(cfg);
end
