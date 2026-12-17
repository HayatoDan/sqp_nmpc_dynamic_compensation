function f=frequency(s,target)
    % Transfer data use the direct realization even if a pole cancels.
    alpha=s.alpha;
    direct=alpha(end);
    dc=direct;
    pole=[];
    zero=[];
    extremum=[];
    family='PROPORTIONAL';
    scales=[1/s.tauS,target];
    phase=0;
    H=@(w) direct+zeros(size(w));
    if strcmp(s.kind,'DYNAMIC')
        poleRate=alpha(1)/s.tauS;
        dc=direct+(alpha(2)/alpha(1))*alpha(3);
        H=@(w) direct+alpha(2)*alpha(3)./(s.tauS*1i*w+alpha(1));
        if alpha(3)~=0
            zeroRate=poleRate*(dc/direct);
            scales=[poleRate,zeroRate,target];
            pole=-poleRate;
            zero=-zeroRate;
            extremum=sqrt(poleRate)*sqrt(zeroRate);
            phase=rad2deg(asin((direct-dc)/(direct+dc)));
            family='PHASE_LAG';
            if sign(alpha(2))~=sign(alpha(3)), family='PHASE_LEAD'; end
        end
    end
    omega=logspace(log10(min(scales)/20),log10(max(scales)*20),500);
    f=struct('family',family,'dcGain',dc,'highFrequencyGain',direct,'pole',pole,'zero',zero, ...
        'omegaExtremum',extremum,'phaseExtremumDeg',phase, ...
        'targetOmega',target,'targetGainDB',20*log10(abs(H(target))),'targetPhaseDeg',rad2deg(angle(H(target))), ...
        'omega',omega,'gainDB',20*log10(abs(H(omega))),'phaseDeg',rad2deg(angle(H(omega))));
end
