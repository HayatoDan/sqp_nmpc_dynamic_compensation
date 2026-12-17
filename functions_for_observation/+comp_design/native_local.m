function entry=native_local(kind,policy,start,lo,hi,mesh,limit,evaluate,count)
    name='fminbnd';
    if strcmp(kind,'DYNAMIC'), name='patternsearch'; end

    entry=struct('solver',name,'start',start,'interval',[lo;hi],'finish',[], ...
        'rho',NaN,'exitflag',NaN,'output',struct,'options',struct,'stop','INSUFFICIENT_BUDGET', ...
        'allowance',limit,'evaluations',0,'calls',0,'reused',0,'denied',0,'seconds',0);
    if limit<1, return; end

    before=count();
    elapsed=tic;

    if strcmp(kind,'DYNAMIC')
        policy.InitialMeshSize=mesh;
        policy.MaxFunctionEvaluations=limit;
        opts=optimoptions('patternsearch');
        for key=fieldnames(policy).'
            opts.(key{1})=policy.(key{1});
        end
        for key=reshape(properties(opts),1,[])
            policy.(key{1})=opts.(key{1});
        end
        [x,f,flag,out]=patternsearch(@objective,start,[],[],[],[],lo,hi,[],opts);
    else
        policy.MaxFunEvals=limit;
        opts=optimset(optimset('fminbnd'),policy);
        policy=opts;
        [x,f,flag,out]=fminbnd(@objective,lo,hi,opts);
    end

    entry.finish=x;
    entry.rho=f;
    entry.exitflag=flag;
    if isfield(out,'function')&&isa(out.function,'function_handle')
        out.function=func2str(out.function);
    end

    entry.output=out;
    entry.options=policy;
    entry.stop=out.message;
    entry.evaluations=count()-before;
    entry.seconds=toc(elapsed);

    function value=objective(x)
        entry.calls=entry.calls+1;
        if count()-before>=limit
            entry.denied=entry.denied+1;
            value=Inf;
            return
        end
        previous=count();
        value=evaluate(x);
        entry.reused=entry.reused+(count()==previous);
        if ~isfinite(value), value=Inf; end
    end
end
