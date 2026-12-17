function [cleanup,callerFolder]=environment
    % Install only this package's runtime paths for the duration of an entry call.
    root=fileparts(fileparts(mfilename('fullpath')));
    previous=path;
    callerFolder=pwd;
    previousThreads=maxNumCompThreads(1);
    cleanup=onCleanup(@()restore(previous,callerFolder,previousThreads));
    % MATLAB gives the current folder precedence over addpath('-begin').
    cd(root);
    addpath(root,fullfile(root,'functions_for_env_validation'), ...
        fullfile(root,'functions_for_simulation'),fullfile(root,'functions_for_observation'), ...
        fullfile(root,'functions_for_certificate'),'-begin');
    for name={'nmpc.context','pendulum.prediction_derivatives','monitor.simulate','certification.origin'}
        assert(startsWith(which(name{1}),[root,filesep],'IgnoreCase',ispc), ...
            'portable:Dependency','Foreign or missing source for %s',name{1});
    end
end

function restore(previous,folder,threads)
    path(previous);
    cd(folder);
    maxNumCompThreads(threads);
end
