function out=modes(lambda,delta)
    radius=max(abs(lambda));
    tolerance=1e-7*max(1,radius);
    % Positive imaginary representatives; snap the real-axis tolerance.
    lambda=lambda(imag(lambda)>=-1e-10);
    lambda(abs(imag(lambda))<=1e-10)=real(lambda(abs(imag(lambda))<=1e-10));
    [~,order]=sort(abs(lambda),'descend');
    lambda=lambda(order);
    keep=true(size(lambda));
    for k=2:numel(lambda)
        keep(k)=all(abs(lambda(k)-lambda(keep&(1:numel(lambda)).'<k))>1e-9);
    end
    active=lambda(keep&abs(lambda)>=radius-tolerance);
    nonreal=lambda(keep&imag(lambda)>0);
    if ~isempty(nonreal)
        nonreal=nonreal(abs(nonreal)>=max(abs(nonreal))-tolerance);
    end
    out=struct('dominant',make_rows(active),'oscillatory',make_rows(nonreal), ...
        'dominanceTolerance',tolerance,'nyquistRadPerSecond',pi/delta);
    function rows=make_rows(values)
        rows=struct('real',{},'imag',{},'modulus',{},'kind',{},'omega',{},'frequencyHz',{},'sigma',{});
        for j=1:numel(values)
            z=values(j);
            kind='REAL';
            if imag(z)>0, kind='COMPLEX_PAIR'; end
            if imag(z)==0&&real(z)<0, kind='NYQUIST_ALTERNATING'; end
            om=abs(angle(z))/delta;
            rows(j)=struct('real',real(z),'imag',imag(z),'modulus',abs(z),'kind',kind, ...
                'omega',om,'frequencyHz',om/(2*pi),'sigma',log(abs(z))/delta);
        end
    end
end
