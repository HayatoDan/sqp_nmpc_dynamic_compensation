function [resultDir,result]=reproduce_paper_simulation(outputRoot)
% MODE 2: fixed saved coefficients, certificates OFF.
if nargin<1, outputRoot=[]; end
certificateMode='OFF';
scope=release_environment; %#ok<NASGU>
cfg=paper_release_configuration('FIXED',outputRoot,certificateMode);
[resultDir,result]=run_experiment(cfg);
end
