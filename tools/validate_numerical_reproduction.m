function report = validate_numerical_reproduction(runDir, mode)
% Compare a completed release run against the fixed paper records.
root = fileparts(fileparts(mfilename('fullpath')));
referenceDir = fullfile(root,'reference','paper_run');
reference = load(fullfile(referenceDir,'linear_analysis.mat'),'linear');
actual = load(fullfile(runDir,'linear_analysis.mat'),'linear');
origin = load(fullfile(referenceDir,'context.mat'),'c');
referenceDesign = load(fullfile(referenceDir,'resolved_configuration.mat'),'entries');
actualDesign = load(fullfile(runDir,'resolved_configuration.mat'),'entries');
report = struct('mode',mode,'caseResults',[],'checks',[]);
checks = struct('name',{},'pass',{},'maxAbsError',{});
ids = {'NONE','OPT_STATIC','OPT'};
assert(isequal({actual.linear.name},ids));
assert(isequal({actualDesign.entries.name},ids));
caseResults = cell(1,3);
for i = 1:numel(ids)
    name = ids{i};
    prior = load(fullfile(referenceDir,'cases',[name '_P01.mat']),'q');
    fresh = load(fullfile(runDir,'cases',[name '_P01.mat']),'q');
    r = prior.q;
    q = fresh.q;
    l = actual.linear(i);
    lr = reference.linear(i);
    tag = [name '/'];
    check([tag 'complete'],strcmp(q.integrationStatus,'COMPLETED_WINDOW') && ...
        numel(q.time)==201 && numel(q.fineTime)==801 && q.time(1)==0 && q.time(end)==5);
    check([tag 'spectrum status'],strcmp(l.status,'COMPLETE') && ...
        strcmp(l.classification,lr.classification));
    reportCase.radius = l.radius;
    reportCase.referenceRadius = lr.radius;
    reportCase.alpha = q.spec.alpha;
    reportCase.referenceAlpha = r.spec.alpha;
    reportCase.alphaBitEqual = isequal(num2hex(q.spec.alpha(:)),num2hex(r.spec.alpha(:)));
    reportCase.alphaDC = l.frequency.dcGain;
    reportCase.referenceAlphaDC = lr.frequency.dcGain;
    if i == 3 && strcmp(mode,'REDESIGN')
        reportCase.alphaDC = actualDesign.entries(i).search.alpha(3);
        reportCase.referenceAlphaDC = referenceDesign.entries(i).search.alpha(3);
    end
    reportCase.coefficientsBitEqual = reportCase.alphaBitEqual && ...
        isequal(num2hex(reportCase.alphaDC),num2hex(reportCase.referenceAlphaDC));
    reportCase.coefficientsMatch = reportCase.coefficientsBitEqual;
    if strcmp(mode,'REDESIGN')
        check([tag 'simulation settings'],isequaln(rmfield(q.spec,'alpha'),rmfield(r.spec,'alpha')));
        reportCase.coefficientsMatch = within(q.spec.alpha,r.spec.alpha,1e-7,1e-7) && ...
            within(reportCase.alphaDC,reportCase.referenceAlphaDC,1e-7,1e-7);
        closeEnough([tag 'redesign radius'],l.radius,lr.radius,1e-6,0);
        if i > 1
            search = actualDesign.entries(i).search;
            rs = referenceDesign.entries(i).search;
            reportCase.searchEvaluations = height(search.history);
            reportCase.referenceSearchEvaluations = height(rs.history);
            budget = search.options.MaxEvaluations;
            check([tag 'design budget'],reportCase.searchEvaluations<=budget && ...
                isequaln(search.options,rs.options));
        else
            reportCase.searchEvaluations = 0;
            reportCase.referenceSearchEvaluations = 0;
        end
    else
        check([tag 'simulation settings and coefficients'],isequaln(q.spec,r.spec));
        check([tag 'bit-exact realization'],reportCase.alphaBitEqual);
        closeEnough([tag 'radius'],l.radius,lr.radius,1e-8,0);
        closeEnough([tag 'lifted matrix'],l.matrix,lr.matrix,1e-8,0);
        for key = {'frequencyHz','sigma'}
            field = key{1};
            closeEnough([tag 'modal ' field],[l.modes.oscillatory.(field)], ...
                [lr.modes.oscillatory.(field)],1e-7,1e-7);
        end
        check([tag 'compensator family'],strcmp(l.frequency.family,lr.frequency.family));
        for key = {'pole','zero','dcGain','highFrequencyGain','omegaExtremum', ...
                'phaseExtremumDeg','targetOmega','targetGainDB','targetPhaseDeg','omega','gainDB','phaseDeg'}
            field = key{1};
            closeEnough([tag 'frequency ' field],l.frequency.(field),lr.frequency.(field),1e-7,1e-7);
        end
    end
    reportCase.oscillatoryFrequencyHz = [l.modes.oscillatory.frequencyHz];
    reportCase.oscillatorySigma = [l.modes.oscillatory.sigma];
    reportCase.phaseExtremumDeg = l.frequency.phaseExtremumDeg;
    reportCase.family = l.frequency.family;
    closeEnough([tag 'update times'],q.time,r.time,1e-12,0);
    closeEnough([tag 'observation times'],q.fineTime,r.fineTime,1e-12,0);
    for key = {'x','p','w','held','chi'}
        field = key{1};
        closeEnough([tag 'initial ' field],q.initializer.(field),r.initializer.(field),1e-10,0);
    end
    first = physical(q.physical(:,1),q.spec,origin.c);
    firstRef = physical(r.physical(:,1),r.spec,origin.c);
    reportCase.initialThetaRad = first(1);
    reportCase.initialOmegaRadPerSecond = first(2);
    reportCase.initialTorqueNm = first(3);
    closeEnough([tag 'initial torque'],first(3),firstRef(3),1e-10,0);

    closeEnough([tag 'sample clock'],q.sampleTime,q.time(1:end-1),1e-12,0);
    closeEnough([tag 'one-period release clock'],q.releaseTime,q.time(2:end),1e-12,0);
    check([tag 'delayed readout/warm inheritance'],numel(q.released)==200 && all(q.released) && ...
        all(q.held(:,1)==0) && isequal(q.held(:,2:end),q.pending) && ...
        isequal(q.warm(:,2:end),q.terminal));
    [expectedP,expectedChi] = heldUpdate(q,origin.c.p);
    pRows = 2+(1:origin.c.p);
    closeEnough([tag 'p update from old direction'],q.physical(pRows,2:end),expectedP,1e-9,1e-8);
    if strcmp(q.spec.kind,'DYNAMIC')
        chiRows = pRows+origin.c.p;
        closeEnough([tag 'chi update from old direction'],q.physical(chiRows,2:end),expectedChi,1e-9,1e-8);
    end
    states = physical(q.finePhysical,q.spec,origin.c);
    refStates = physical(r.finePhysical,r.spec,origin.c);
    sampled = physical(q.physical,q.spec,origin.c);
    refSampled = physical(r.physical,r.spec,origin.c);
    bounds = [q.spec.physicalStateLimits;q.spec.physicalInputLimit];
    margins = min(bounds-abs([states,physical(q.odeState,q.spec,origin.c)]),[],2);
    refMargins = min(bounds-abs([refStates,physical(r.odeState,r.spec,origin.c)]),[],2);
    reportCase.minPhysicalMargins = margins;
    reportCase.referenceMinPhysicalMargins = refMargins;
    [eventKeys,eventTimes] = eventSignature(q.eventRecords);
    [refKeys,refTimes] = eventSignature(r.eventRecords);
    reportCase.eventCount = numel(eventKeys);
    reportCase.referenceEventCount = numel(refKeys);
    reportCase.eventTypes = q.eventTypes;
    if i==1
        check([tag 'observed violations of each limit'],all(margins<0) && ...
            all(ismember({'angle','angularVelocity','torque'}, ...
            {q.eventRecords(strcmp({q.eventRecords.type},'PHYSICAL_EXCEEDANCE')).quantity})));
    else
        check([tag 'inside all observed limits'],all(margins>0) && ...
            ~any(ismember(q.eventTypes,{'PHYSICAL_CONTACT','PHYSICAL_EXCEEDANCE'})));
    end
    if strcmp(mode,'FIXED')
        labels = {'theta rad','omega rad/s','torque N m'};
        for j=1:3
            closeEnough([tag 'fine ' labels{j}],states(j,:),refStates(j,:),1e-7,1e-5);
            closeEnough([tag 'sampled ' labels{j}],sampled(j,:),refSampled(j,:),1e-7,1e-5);
        end
        closeEnough([tag 'min physical margins'],margins,refMargins,1e-7,1e-5);
        check([tag 'event identities and counts'],isequal(eventKeys,refKeys));
        if isequal(eventKeys,refKeys)
            closeEnough([tag 'event times'],eventTimes,refTimes,0.00625,0);
        end
    end
    v = distance(q,l.transform,origin.c);
    vr = distance(r,lr.transform,origin.c);
    reportCase.decaySlope = decaySlope(q.time,v);
    reportCase.referenceDecaySlope = decaySlope(r.time,vr);
    reportCase.distanceInitial = v(1);
    reportCase.distanceFinal = v(end);
    reportCase.referenceDistanceFinal = vr(end);
    if strcmp(mode,'FIXED')
        closeEnough([tag 'equilibrium distance'],v,vr,1e-7,1e-4);
        closeEnough([tag 'fitted log decay'],reportCase.decaySlope,reportCase.referenceDecaySlope,1e-4,0);
        paperRadii = [1.051487,0.974836,0.949799];
        check([tag 'published rounded radius'],round(l.radius,6)==paperRadii(i));
    end
    caseResults{i} = reportCase;
end
radii = cellfun(@(x)x.radius,caseResults);
rates = cellfun(@(x)x.decaySlope,caseResults);
check('Published spectral order',radii(1)>1 && radii(2)<1 && radii(3)<radii(2));
check('Published decay ordering',rates(3)<rates(2) && rates(2)<0 && ...
    caseResults{1}.distanceFinal>=caseResults{1}.distanceInitial);
report.caseResults = [caseResults{:}];
report.checks = checks;
report.passed = all([checks.pass]);
report.coefficientsMatch = all([report.caseResults.coefficientsMatch]);
report.coefficientsBitEqual = all([report.caseResults.coefficientsBitEqual]);

    function check(label,passed)
        checks(end+1) = struct('name',label,'pass',logical(passed),'maxAbsError',[]); %#ok<AGROW>
    end

    function closeEnough(label,x,y,absolute,relative)
        check(label,within(x,y,absolute,relative));
        if isequal(size(x),size(y)) && ~isempty(x)
            checks(end).maxAbsError = max(abs(x-y),[],'all');
        end
    end
end

function ok = within(x,y,absolute,relative)
ok = isequal(size(x),size(y)) && all(isfinite(x),'all') && all(isfinite(y),'all') && ...
    all(abs(x-y)<=absolute+relative*abs(y),'all');
end

function value = physical(z,s,c)
value = [s.Sx*z(1:2,:);s.su*c.Cu*z(2+(1:c.p),:)];
end

function [pNext,chiNext] = heldUpdate(q,np)
s = q.spec;
p = q.physical(2+(1:np),1:end-1);
d = q.held(:,1:end-1);
t = s.delta/s.tauS;
chiNext = [];
if strcmp(s.kind,'STATIC')
    pNext = p+t*s.alpha(end)*d;
else
    chi = q.physical(2+np+(1:np),1:end-1);
    alpha = s.alpha;
    integral = -expm1(-alpha(1)*t)/alpha(1);
    equilibrium = (alpha(2)/alpha(1))*d;
    chiNext = exp(-alpha(1)*t)*chi + (1-exp(-alpha(1)*t))*equilibrium;
    pNext = p + alpha(3)*(integral*chi+(t-integral)*equilibrium) + t*alpha(4)*d;
end
end

function [keys,times] = eventSignature(events)
keys = arrayfun(@(e)sprintf('%s|%s|%d|%s',e.type,e.quantity,e.episode,e.transition), ...
    events,'UniformOutput',false);
[keys,order] = sort(keys);
times = [events(order).detectedTime];
end

function value = distance(q,transform,c)
z = q.physical;
z(2+(1:c.p),:) = z(2+(1:c.p),:)-c.q0.p;
value = vecnorm(transform*[z;q.warm-c.wstar;q.held]);
end

function value = decaySlope(t,d)
window = t>=2 & t<=5;
fit = polyfit(t(window),log(d(window)),1);
value = fit(1);
end
