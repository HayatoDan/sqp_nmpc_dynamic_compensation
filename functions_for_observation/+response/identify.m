function m=identify(time,theta,stop,o)
    % Fixed prefix, positive peaks and a same-support independent AR(2) fit.
    m=struct('status','INSUFFICIENT_PEAKS','window',[NaN,NaN],'availableUntil',stop, ...
        'sampleCount',0,'peakTimes',[],'peakValues',[],'omega',NaN,'frequencyHz',NaN,'sigma',NaN, ...
        'peakOmega',NaN,'peakSigma',NaN,'logOffset',NaN,'periodCV',NaN,'logRMS',NaN, ...
        'arOmega',NaN,'arSigma',NaN,'arRelativeRMS',NaN,'absoluteFloor',o.PeakFloorRad);
    selected=time>=o.FitStart&time<stop;
    t=time(selected);
    y=theta(selected);
    if numel(t)<3
        return;
    end
    dt=t(2)-t(1);
    if any(~isfinite(y))||dt<=0||max(abs(diff(t)-dt))>1e-10*max(1,dt)
        m.status='INVALID_GRID';
        return;
    end
    peaks=find(y(2:end-1)>y(1:end-2)&y(2:end-1)>=y(3:end)&y(2:end-1)>0)+1;
    shift=.5*(y(peaks-1)-y(peaks+1))./(y(peaks-1)-2*y(peaks)+y(peaks+1));
    pt=t(peaks)+dt*shift;
    pa=y(peaks)-.25*(y(peaks-1)-y(peaks+1)).*shift;
    low=find(pa<o.PeakFloorRad,1);
    if ~isempty(low)
        pt=pt(1:low-1);
        pa=pa(1:low-1);
        m.status='INSUFFICIENT_PEAKS_ABOVE_FLOOR';
    end
    m.peakTimes=pt;
    m.peakValues=pa;
    if numel(pt)<o.MinPeaks
        return;
    end
    period=diff(pt);
    sample=t>=pt(1)&t<=pt(end);
    yy=y(sample);
    m.window=[pt(1),pt(end)];
    m.sampleCount=nnz(sample);
    fit=polyfit(pt,log(pa),1);
    m.logOffset=fit(2);
    m.peakSigma=fit(1);
    m.peakOmega=2*pi/median(period);
    m.periodCV=std(period)/mean(period);
    m.logRMS=sqrt(mean((log(pa)-polyval(fit,pt)).^2));
    if m.periodCV>o.MaxPeriodCV||m.logRMS>o.MaxLogRMS
        m.status='NONSTATIONARY_PEAK_PATTERN';
        return;
    end
    if numel(yy)<4
        m.status='INSUFFICIENT_AR_SAMPLES';
        return;
    end
    B=[yy(2:end-1).',yy(1:end-2).'];
    v=yy(3:end).';
    if rcond(B.'*B)<1e-12
        m.status='AR_ILL_CONDITIONED';
        return;
    end
    coeff=B\v;
    mode=roots([1;-coeff]);
    m.arRelativeRMS=norm(B*coeff-v)/norm(v);
    if all(abs(imag(mode))<=1e-8)||any(abs(mode)==0)
        m.status='AR_NONOSCILLATORY';
        return;
    end
    m.arOmega=abs(angle(mode(1)))/dt;
    m.arSigma=log(abs(mode(1)))/dt;
    if abs(m.arOmega-m.peakOmega)/m.peakOmega>o.MaxFrequencyCrossError|| ...
            abs(m.arSigma-m.peakSigma)>o.MaxRateCrossError
        m.status='METHOD_DISAGREEMENT';
        return;
    end
    m.status='IDENTIFIED';
    m.omega=m.peakOmega;
    m.frequencyHz=m.omega/(2*pi);
    m.sigma=m.peakSigma;
end
