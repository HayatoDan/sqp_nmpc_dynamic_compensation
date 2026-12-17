function yes=hessian_lower_valid(H,lower,D)
    %HESSIAN_LOWER_VALID 元目的Hの各2x2状態blockと入力blockを厳密検査。
    % Full Q/Pfも扱う。ADMM penaltyの正定性をNLPのSOSCと混同しない。
    yes=isAlways(lower>0);
    for k=1:D.e/2
        ids=2*k+(-1:0);
        B=H(ids,ids)-lower*sym(eye(2));
        yes=yes&&isAlways(B(1,1)>0)&&isAlways(B(1,1)*B(2,2)-B(1,2)^2>0);
    end
    for k=D.e+1:D.n
        yes=yes&&isAlways(H(k,k)>=lower);
    end
end
