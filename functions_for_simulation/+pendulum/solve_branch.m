function [p,info] = solve_branch(xi,model,seed)
    %SOLVE_BRANCH Oracle B: residual-Newton continuation on the inactive branch.
    if nargin<3
        seed=zeros(model.np,1);
    end
    p = seed;
    p(model.inequalityIndex) = 0;
    info.exitFlag = 0;
    for iteration = 0:15
        [R,~,data] = pendulum.kkt(p,xi,model);
        residual = norm(R,inf);
        if residual<=model.cfg.rootTolerance
            info.exitFlag = 1;
            break
        end
        core = [data.H,data.C';data.C,sparse(model.nc,model.nc)];
        step = -(core\R(1:model.nz+model.nc));
        alpha = 1;
        for backtrack = 0:12
            trial = p;
            trial(1:model.nz+model.nc) = trial(1:model.nz+model.nc)+alpha*step;
            trialR = pendulum.kkt(trial,xi,model);
            if norm(trialR,inf)<residual
                break;
            end
            alpha = alpha/2;
        end
        p = trial;
    end
    [R,~,data] = pendulum.kkt(p,xi,model);
    info.iterations = iteration;
    info.residual = norm(R,inf);
    info.inactiveMargin = min(-data.h);
    info.activeSet = find(data.h>=-1e-9);
    assert(info.exitFlag==1 && info.residual<model.cfg.referenceTolerance, ...
        'pendulum:RootFailure','Fixed-branch residual root did not converge.');
    assert(info.inactiveMargin>0,'pendulum:BranchExit','Inactive branch constraint activated.');
end
