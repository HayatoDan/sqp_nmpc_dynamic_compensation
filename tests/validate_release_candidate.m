function summary=validate_release_candidate
root=fileparts(fileparts(mfilename('fullpath'))); scope=release_environment; %#ok<NASGU>
cfg=paper_release_configuration('FIXED',fullfile(root,'outputs','test_fixed'));
assert(all(strcmp({cfg.compensators.mode},'MANUAL'))&&strcmp(cfg.certificate.mode,'OFF'));
a=load(fullfile(root,'reference','paper_run','resolved_configuration.mat'));
for k=1:3, assert(isequaln(cfg.compensators(k).alpha,a.entries(k).alpha)); end
auto=paper_release_configuration('REDESIGN',fullfile(root,'outputs','test_auto'));
assert(strcmp(auto.compensators(2).mode,'AUTO')&&strcmp(auto.compensators(3).mode,'AUTO'));
saved=load(fullfile(root,'reference','paper_run','configuration.mat'));
assert(isequaln(auto.compensators,saved.input.compensators));
for mode={cfg,auto}, [~,~]=experiment.configuration(mode{1}); end
for name={'nmpc.context','monitor.load_cases','tuneFigure','saveFigure'}
 assert(startsWith(which(name{1}),[root filesep],'IgnoreCase',ispc));
end
try, release_output_guard(fullfile(root,'reference','bad')); error('test:Unexpected','Allowed reference output');
catch err, assert(strcmp(err.identifier,'release:ReferenceWrite')); end
validate_compensator_configuration; validate_experiment_name;
summary=struct('passed',true,'searchExecuted',false,'simulationExecuted',false);
end
