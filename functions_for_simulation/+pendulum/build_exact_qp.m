function qp = build_exact_qp(p,xi,model)
    %BUILD_EXACT_QP PDF E-QP, exact Hessian and complete box inequalities.
    [~,~,d] = pendulum.kkt(p,xi,model);
    qp = struct('H',d.H,'g',d.g,'C',d.C,'c',d.c,'G',d.G,'h',d.h);
end
