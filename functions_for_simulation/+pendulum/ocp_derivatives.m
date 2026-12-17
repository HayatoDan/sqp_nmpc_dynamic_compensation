function data = ocp_derivatives(z,lambda,xi,model)
    %OCP_DERIVATIVES Exact derivatives of F,c,h and the Lagrangian.
    % 【記号の対応】ここでdata.c=等式、data.h=不等式、data.g=grad(F)。
    % 論文のg<=0,h=0とは文字が逆なので、名前ではなく以下の式で読む。
    % data.C=等式Jacobian、data.G=不等式Jacobian。
    % 引数lambdaはsource順の等式乗数（論文のmu）。
    n = model.cfg.N;
    x = reshape(z(model.stateIndex),2,[]);
    u = reshape(z(model.inputIndex),1,[]);
    [next,D,T] = pendulum.prediction_derivatives(x(:,1:n),u,model.cfg);
    data.F = z.'*model.Hobjective*z/2;
    % 目的関数・勾配と、multiple-shooting等式/全箱不等式。
    data.g = model.Hobjective*z;
    data.HF = model.Hobjective;
    data.c = [x(:,1)-xi;reshape(x(:,2:end)-next,[],1)];
    data.h = model.G*z-model.b;
    data.G = model.G;
    data.C = spalloc(model.nc,model.nz,2+8*n);
    data.C(1:2,model.stateIndex(:,1)) = eye(2);
    data.H = model.Hobjective;
    % 非線形予測制約の二階微分×等式乗数を加え、元LagrangianのHを作る。
    % 目的のHだけを使うGauss-Newton近似や、一定QPへの置換ではない。
    for k = 1:n
        rows = 2*k+(1:2);
        ids = [model.stateIndex(:,k);model.inputIndex(k)];
        data.C(rows,ids) = -D(:,:,k);
        data.C(rows,model.stateIndex(:,k+1)) = eye(2);
        block = -lambda(rows(1))*reshape(T(1,:,:,k),3,3) ...
            -lambda(rows(2))*reshape(T(2,:,:,k),3,3);
        data.H(ids,ids) = data.H(ids,ids)+block;
    end
    data.predictionD = D;
    data.predictionT = T;
end
