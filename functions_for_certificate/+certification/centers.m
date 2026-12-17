function centers=centers(candidate,folder,digitsCount,bits)
    D=nmpc.dimensions(candidate.cfg.N);
    %CENTERS 高精度中心は任意のdyadic候補。正しさは後の厳密残差で検証する。
    if nargin<3

        digitsCount=250;
        bits=768;
    end
    previous=digits(digitsCount);
    guard=onCleanup(@()digits(previous)); %#ok<NASGU>
    ex=certification.origin(candidate.cfg,candidate.Hobjective,candidate.G);
    A=vpa(ex.A.exact,digitsCount);
    H=vpa(ex.H.exact,digitsCount);
    G=vpa(ex.G.exact,digitsCount);
    rho=certification.f(candidate.rho);
    gram=ex.G.'*ex.G+ex.A.'*ex.A;
    K=ex.H+gram.scale(rho);
    inverse=vpa(K.exact,digitsCount)\vpa(sym(eye(D.n)),digitsCount);
    saddle=[H,A.';A,sym(zeros(D.e))];
    rhs=sym(zeros((D.n+D.e),2));
    rhs((D.n+(1:2)),:)=sym(eye(2));
    sol=vpa(saddle\rhs,digitsCount);
    S=quantize([sol(1:D.n,:);sym(zeros(D.g,2));sol((D.n+(1:D.e)),:)],bits);
    Z=sym(zeros(D.n,D.q));
    Z(:,1:D.n)=sym(eye(D.n));
    EX=sym(zeros(D.e,D.q));
    EX(1:2,(D.p+(1:2)))=-sym(eye(2));
    W=sym(zeros(D.w,D.q));
    W(:,(D.p+2+(1:D.w)))=sym(eye(D.w));
    states=cell(1,candidate.cfg.admmIterations);
    GZ=G*Z;
    AZ=A*Z+EX;
    for j=1:candidate.cfg.admmIterations
        slack=W((D.n+(1:D.g)),:);
        ug=W((D.n+D.g+(1:D.g)),:);
        uh=W((D.n+2*D.g+(1:D.e)),:);
        V=-inverse*(H*Z+rho*G.'*(GZ+slack+ug)+rho*A.'*(AZ+uh));
        next=[V;-G*V-GZ-ug;sym(zeros(D.g,D.q));uh+A*V+AZ];
        states{j}=quantize(next,bits);
        W=vpa(states{j}.exact,digitsCount);
        fprintf('Candidate derivative centers:%d/%d\n',j,candidate.cfg.admmIterations);
        if nargin>=2&&mod(j,8)==0
            checkpoint=struct('S',S,'W',{states(1:j)},'digits',digitsCount,'bits',bits);
            portable.save_mat(fullfile(folder,sprintf('centers_checkpoint_%02d.mat',j)),struct('checkpoint',checkpoint));
        end
    end
    centers=struct('S',S,'W',{states},'digits',digitsCount,'bits',bits,'accuracy','Validated by exact residuals,not assumed from precision');
end
function result=quantize(values,bits)
    denominator=sym(2)^bits;
    integers=floor(values*denominator);
    result=certification.Mat(integers,denominator);
end
