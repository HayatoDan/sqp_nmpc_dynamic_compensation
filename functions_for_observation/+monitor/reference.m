function [star,available,valid,margin,reason]=reference(z,c,latched)
    % root availabilityと同一local枝のverified状態は別。喪失は自動回復しない。
    star=nan(c.p,1);
    available=false;
    valid=false;
    margin=NaN;
    reason='';
    try
        [point,ri]=pendulum.solve_branch(z(1:2),c.m,c.P.'*c.S*z(1:2));
        available=true;
        if ~latched
            star=c.P*point;
            valid=true;
            margin=ri.inactiveMargin;
        else
            reason='monitor:BranchContinuityUnverified';
        end
    catch err
        if ~ismember(err.identifier,{'pendulum:BranchExit','pendulum:RootFailure'})
            rethrow(err);
        end
        reason=err.identifier;
    end
end
