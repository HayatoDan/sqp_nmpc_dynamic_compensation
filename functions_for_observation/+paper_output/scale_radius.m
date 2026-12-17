function r=scale_radius(r,T,t)
    if ~isfield(r,'evidence')
        return;
    end
    % Supported T is positive diagonal. Its smallest represented entry
    % is exactly its smallest singular value for the stored coefficients.
    s=diag(T);
    assert(isequal(T,diag(s))&&all(isfinite(s)&s>0),'paperOutput:Scale','Unsupported radius transform');
    % BigDecimal(double) represents the exact binary64 value. Verify both
    % the stored double and its printable decimal against the rational bound.
    % This also works on a verified cache hit without Symbolic Toolbox.
    exact=@(x)javaObject('java.math.BigDecimal',x);
    primalScales=[diag(t.x);diag(t.w)];
    maxResidualScale=max([diag(t.g);diag(t.h)]);
    r.sigmaLower=min([primalScales;1/maxResidualScale]);
    % Reciprocals in the mathematical multiplier transform are exact.
    if exact(r.sigmaLower).multiply(exact(maxResidualScale)).compareTo(exact(1))>0
        r.sigmaLower=r.sigmaLower-eps(r.sigmaLower);
    end
    assert(r.sigmaLower>0&&r.sigmaLower<=min(s)&& ...
        exact(r.sigmaLower).multiply(exact(maxResidualScale)).compareTo(exact(1))<=0, ...
        'paperOutput:ScaleRounding','Singular-value lower bound failed its exact check');
    inner=r.evidence.innerRadius;
    numerator=exact(inner.numerator);
    denominator=exact(inner.denominator);
    bound=exact(r.sigmaLower).multiply(numerator);
    trial=r.sigmaLower*inner.approx;
    r.rv=trial-2*eps(trial);
    displayValue=sprintf('%.16e',r.rv);
    assert(r.rv>0&&exact(r.rv).multiply(denominator).compareTo(bound)<=0&& ...
        exact(displayValue).multiply(denominator).compareTo(bound)<=0, ...
        'paperOutput:RadiusRounding','Physical radius failed exact product check');
    r.rvDisplay=displayValue;
    r.radiusStatus='ESTABLISHED';
    r.exactProductChecked=true;
end
