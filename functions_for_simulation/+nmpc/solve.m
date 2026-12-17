function [terminal,tr]=solve(q,w,c,s)
    %SOLVE 同じE-QPに対する二ブロックADMMを固定m回実行する。
    % qp: min .5*v'*H*v+c'*v, G*v+g<=0, A*v+h=0。
    % w=[v(17);slack(34);ug(34);uh(12)]。ug/uhはscaled dual。
    % mは物理質量ではなく反復数。rho固定、収束判定による早期停止なし。
    % Kは各sampleで1回Cholesky分解。正則化や別ソルバへのfallbackなし。
    % resは残差の記録用であり、反復数の決定には使わない。
    %SOLVE Exact201two-blockslackADMM;no controller timing instrumentation.
    assert(isequal(size(w),[c.w,1])&&isreal(w)&&all(isfinite(w)),'nmpc:State','Invalid raw warm state');
    assert(isreal(q.H)&&isreal(q.A)&&all(isfinite([nonzeros(q.H);nonzeros(q.A);q.c;q.g;q.h])),'nmpc:QP','Invalid QP coefficients');
    % Hは元NLPのLagrangian Hessian。ここにADMM penaltyを加えてprimal solve。
    K=full(q.H+s.rhoADMM*(q.G.'*q.G+q.A.'*q.A));
    assert(isequal(K,K.'),'nmpc:QP','Nonsymmetric primal matrix');
    [R,flag]=chol(K);
    if flag~=0

        error('nmpc:NotSPD','Primal Cholesky failed;no fallback');
    end
    condition=rcond(K);
    assert(condition>1e-14,'nmpc:Condition','Ill-conditioned primal subproblem');
    % 最初のwarmから最終反復まで全raw状態を残す（slack/dualも省略しない）。
    states=zeros(c.w,s.admmIterations+1);
    states(:,1)=w;
    pre=zeros(c.g,s.admmIterations);
    res=zeros(6,s.admmIterations);
    % ===== 実際のADMM反復。primal/slackの二ブロック =====
    for j=1:s.admmIterations
        % 第1ブロックvの最小化: 前回slack/dualを固定。
        oldSlack=w(c.is);
        ug=w(c.ig);
        uh=w(c.ih);
        rhs=-q.c-s.rhoADMM*q.G.'*(q.g+oldSlack+ug)-s.rhoADMM*q.A.'*(q.h+uh);
        v=R\(R.'\rhs);
        % 第2ブロックslackの非負直交射影。その後にscaled dualを更新。
        a=-q.G*v-q.g-ug;
        slack=max(0,a);
        w=[v;slack;ug+q.G*v+q.g+slack;uh+q.A*v+q.h];
        assert(all(isfinite(w)),'nmpc:Nonfinite','NonfiniteADMM state');
        % 全KKT残差を記録するためscaled dualを通常の乗数へ戻す。
        lam=s.rhoADMM*w(c.ig);
        mu=s.rhoADMM*w(c.ih);
        gv=q.G*v+q.g;
        res(:,j)=[norm(q.H*v+q.c+q.G.'*lam+q.A.'*mu,inf);norm(q.A*v+q.h,inf);max([0;gv]);norm(gv+slack,inf);norm(lam.*gv,inf);norm(lam.*slack,inf)];
        states(:,j+1)=w;
        pre(:,j)=a;
    end
    terminal=w;
    % 残差は診断用。収束判定で反復を止めたりパラメータを変更したりしない。
    tr=struct('states',states,'preprojection',pre,'residuals',res,'updates',s.admmIterations,'factorizations',1,'R',R,'K',K,'rcond',condition);
end
