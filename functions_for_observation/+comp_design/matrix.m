function [J,s]=matrix(c,s,lin,alpha)
    % Same complete block map as nmpc.jacobian, with the fixed ADMM derivative.
    if nargin==4
        s.alpha=alpha;
    end
    h=nmpc.held(c,s,'primary');
    J=[h.Psi,zeros(h.ny,c.w),h.Gamma; ...
        lin.Wq*h.Sy,lin.Ww,zeros(c.w,c.p); ...
        lin.Dq*h.Sy,lin.Dw,zeros(c.p)];
end
