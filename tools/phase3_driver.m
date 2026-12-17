function phase3_driver(mode)
% Execute one mode in the dedicated supervised MATLAB process.
root = fileparts(fileparts(mfilename('fullpath')));
restoredefaultpath;
addpath(root,fullfile(root,'tools'));
cd(root);
if strcmp(mode,'FIXED')
    output = fullfile(root,'outputs','p3m2');
    run = @()reproduce_paper_simulation(output);
else
    assert(strcmp(mode,'REDESIGN'));
    output = fullfile(root,'outputs','p3m3');
    run = @()redesign_compensators(output,'OFF');
end
assert(~isfolder(output),'phase3:OutputExists','Use an unused output directory');
started = tic;
fprintf('PHASE3_START %s | %s | %s\n',mode,version,computer('arch'));
resultDir = run();
fprintf('PHASE3_RUN_DIR %s\n',resultDir);
report = validate_numerical_reproduction(resultDir,mode);
report.elapsedSeconds = toc(started);
report.matlabVersion = version;
report.architecture = computer('arch');
[~,report.runID] = fileparts(resultDir);
fid = fopen(fullfile(output,'comparison.json'),'w');
assert(fid>0);
cleanup = onCleanup(@()fclose(fid)); %#ok<NASGU>
fprintf(fid,'%s\n',jsonencode(report,'PrettyPrint',true));
fprintf('PHASE3_PERFORMANCE_PASS %d | COEFFICIENTS_MATCH %d | ELAPSED %.3f s\n', ...
    report.passed,report.coefficientsMatch,report.elapsedSeconds);
assert(report.passed,'phase3:Comparison','Numerical reproduction comparison failed');
end
