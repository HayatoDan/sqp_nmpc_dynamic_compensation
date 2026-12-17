function v=mode_row(a)
    m=a.fitted;
    omega=NaN;
    sigma=NaN;
    if isscalar(a.theory)
        omega=a.theory.omega;
        sigma=a.theory.sigma;
    end
    [eOmega,omegaType]=error_metric(m.omega,omega);
    [eSigma,sigmaType]=error_metric(m.sigma,sigma);
    v=struct('caseID',a.caseID,'angleDeg',a.angleDeg,'design',a.label, ...
        'omegaLinear',omega,'fLinear',omega/(2*pi),'sigmaLinear',sigma,'omegaObserved',m.omega,'fObserved',m.frequencyHz, ...
        'sigmaObserved',m.sigma,'omegaError',eOmega,'omegaErrorType',omegaType,'sigmaError',eSigma,'sigmaErrorType',sigmaType, ...
        'status',m.status,'availableUntil',m.availableUntil,'start',m.window(1),'end',m.window(2),'peaks',numel(m.peakTimes), ...
        'samples',m.sampleCount,'logRMS',m.logRMS,'periodCV',m.periodCV,'arOmega',m.arOmega,'arSigma',m.arSigma,'arRMS',m.arRelativeRMS);
end

function [e,label]=error_metric(value,truth)
    if abs(truth)>1e-12
        e=abs(value-truth)/abs(truth);
        label='relative';
    else
        e=abs(value-truth);
        label='absolute';
    end
end
