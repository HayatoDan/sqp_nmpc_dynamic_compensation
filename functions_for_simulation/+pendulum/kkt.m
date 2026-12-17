function [R,J,data] = kkt(p,xi,model)
    %KKT PDF (11),(12) with A0 empty; inactive multipliers retained.
    % 【選択した非活性KKT枝】全箱不等式が原点で厳密に非活性。
    % このsourceのp=[z(17);mu_eq(12);lambda_ineq(34)]。
    % 下のローカル名lambdaは等式、muは不等式。論文とは逆なので注意。
    % Rは[stationarity;等式残差;非活性不等式乗数]。
    % JはRの全微分。solve_branchはこのR=0の選択枝を追う。
    z = p(model.primalIndex);
    lambda = p(model.equalityIndex);
    mu = p(model.inequalityIndex);
    data = pendulum.ocp_derivatives(z,lambda,xi,model);
    R = [data.g+data.C.'*lambda+data.G.'*mu;data.c;mu];
    J = [data.H,data.C.',data.G.'; ...
        data.C,sparse(model.nc,model.nc+model.nh); ...
        sparse(model.nh,model.nz+model.nc),speye(model.nh)];
end
