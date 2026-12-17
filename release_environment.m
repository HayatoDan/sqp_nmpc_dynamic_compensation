function scope=release_environment
% Scoped paths: never add tests, reference data, or the dialog stub.
root=fileparts(mfilename('fullpath')); previous=path;
scope=onCleanup(@()path(previous));
addpath(root,fullfile(root,'functions_for_simulation'), ...
 fullfile(root,'functions_for_observation'),fullfile(root,'functions_for_env_validation'), ...
 fullfile(root,'functions_for_certificate'),fullfile(root,'external','figure_tweak'),'-begin');
for name={'nmpc.context','monitor.load_cases','tuneFigure','saveFigure'}
 assert(startsWith(which(name{1}),[root filesep],'IgnoreCase',ispc),'release:ForeignSource','Foreign dependency: %s',name{1});
end
end
