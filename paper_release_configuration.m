function cfg=paper_release_configuration(mode,outputRoot,certificateMode)
% Saved input and saved four-coefficient realization are the primary records.
root=fileparts(mfilename('fullpath'));
if nargin<2||isempty(outputRoot), outputRoot=fullfile(root,'outputs',lower(mode)); end
if nargin<3, certificateMode='OFF'; end
release_output_guard(outputRoot);
a=load(fullfile(root,'reference','paper_run','configuration.mat'),'input'); cfg=a.input;
cfg.storage=struct('resultRoot',fullfile(outputRoot,'results'),'cacheRoot',fullfile(outputRoot,'cache'));
cfg.certificate.mode=validatestring(certificateMode,{'OFF','AUTO','FORCE'});
if strcmpi(mode,'FIXED')
 a=load(fullfile(root,'reference','paper_run','resolved_configuration.mat'),'entries');
 for k=1:numel(cfg.compensators)
  assert(strcmp(cfg.compensators(k).name,a.entries(k).name),'release:Order','Saved design order differs');
  cfg.compensators(k).mode='MANUAL'; cfg.compensators(k).alpha=a.entries(k).alpha;
 end
 cfg.certificate.mode='OFF';
elseif ~strcmpi(mode,'REDESIGN')
 error('release:Mode','Use FIXED or REDESIGN');
end
% OPT is the saved identifier corresponding to OPT_DYNAMIC in the paper.
end
