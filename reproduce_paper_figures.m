function outputDir=reproduce_paper_figures(referenceDir,outputDir)
% MODE 1. Replot saved trajectories; no solver or certificate execution.
root=fileparts(mfilename('fullpath'));
if nargin<1||isempty(referenceDir), referenceDir=fullfile(root,'reference','paper_run'); end
if nargin<2||isempty(outputDir), outputDir=fullfile(root,'outputs','paper_figures'); end
release_output_guard(outputDir);
inputPath=char(java.io.File(char(referenceDir)).getCanonicalPath());
outputPath=char(java.io.File(char(outputDir)).getCanonicalPath());
assert(~strcmpi(inputPath,outputPath)&&~startsWith(lower(outputPath),[lower(inputPath) filesep])&& ...
 ~startsWith(lower(inputPath),[lower(outputPath) filesep]),'release:InputWrite','Output must not overlap input');
my_plot_overlap(referenceDir,outputDir,'off');
end
