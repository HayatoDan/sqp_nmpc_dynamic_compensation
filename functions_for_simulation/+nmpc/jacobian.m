% 全拡大状態を含む1周期写像の微分。保持方向とwarmを独立状態として残す。
function [J,info]=jacobian(c,s,method)
    %JACOBIAN 全225/288状態、一delta旧方向保持を含む補題11の行列。
    % ゼロ遅延・exact-QP・縮約モードへ切り替える入口は持たない。
    if nargin<3
        method='primary';
    end
    if strcmp(method,'independent')
        q=nmpc.assemble(c.q0,c);
        H=full(q.H);
        A=full(q.A);
        U=H\A.';
        B=A*U;
        E=[eye(2);zeros(c.e-2,2)];
        c.S=[U*(B\E);zeros(c.g,2);-(B\E)];
    end
    h=nmpc.held(c,s,method);
    ny=h.ny;
    p=c.p;
    l=nmpc.linear(c,s,method);
    W=l.Wq*h.Sy;
    D=l.Dq*h.Sy;
    J=[h.Psi,zeros(ny,c.w),h.Gamma;W,l.Ww,zeros(c.w,p);D,l.Dw,zeros(p)];
    info=struct('dimension',size(J,1),'modelHash',c.modelHash,'modelKey',nmpc.key(s),'rcondK',l.rcond,'minProjection',l.minProjection, ...
        'matrixHash',qp.hash_bytes(typecast(J(:),'uint8')),'solver',sprintf('ADMM%d',s.admmIterations),'delay','ONE_DELTA','sourceQuality','SINGLE_RK4_SHARED_DELTA');
end
