function cleanup=environment(previous)
    %ENVIRONMENT 自分のpackageだけを追加。呼出側のpath/thread設定を復元する。
    if nargin<1
        previous=path;
    end
    root=portable.root;
    threads=maxNumCompThreads(1);
    cleanup=onCleanup(@()restore(previous,threads));
    addpath(root,fullfile(root,'functions_for_simulation'),fullfile(root,'functions_for_certificate'), ...
        fullfile(root,'functions_for_env_validation'),'-begin');
    for name={'nmpc.context','pendulum.prediction_derivatives','monitor.simulate','certification.origin'}
        assert(startsWith(lower(which(name{1})),lower([root,filesep])),'portable:Dependency','Foreign source');
    end
end
function restore(previous,threads)
    path(previous);
    maxNumCompThreads(threads);
end
