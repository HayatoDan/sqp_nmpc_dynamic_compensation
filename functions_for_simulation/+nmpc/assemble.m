function q=assemble(sample,c)
    %ASSEMBLE 現在のsampleから正確なLagrangian HessianのE-QPを作る。
    % sample.pは論文順(z,不等式乗数,等式乗数)。P.''で旧source順へ変換。
    % q.c=目的勾配、q.g=不等式残差、q.h=等式残差。
    % pendulum側のdata.g/data.h/data.cとは名称が異なる点に注意。
    %ASSEMBLE Canonical exactHessian E-QP,dimension-dependentpaper crosswalk.
    assert(isstruct(sample)&&all(isfield(sample,{'p','x'})),'nmpc:Sample','Missing sample fields');
    assert(isequal(size(sample.p),[c.p,1])&&isequal(size(sample.x),[2,1])&&all(isfinite([sample.p;sample.x])),'nmpc:Sample','Invalid source sample');
    a=pendulum.build_exact_qp(c.P.'*sample.p,sample.x,c.m);
    q=struct('H',a.H,'c',a.g,'G',a.G,'g',a.h,'A',a.C,'h',a.c,'sample',sample);
end
