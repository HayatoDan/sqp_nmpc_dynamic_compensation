function data=movie_data(cases,o)
    %MOVIE_DATA 隣接する有限観測だけを補間。欠損・終了後を横断しない。
    reference=cases{1}.q;
    common=saved_compat.observation_settings(reference.spec);
    for k=2:numel(cases)
        q=cases{k}.q;
        assert(isequal(common,saved_compat.observation_settings(q.spec))&& ...
            isequal(reference.initialX,q.initialX)&&isequal(reference.initialP,q.initialP)&& ...
            isequal(reference.warm(:,1),q.warm(:,1))&&isequal(reference.held(:,1),q.held(:,1)), ...
            'monitor:Unmatched','Saved model, settings and initial conditions must match');
    end
    start=min(cellfun(@(v)v.q.fineTime(1),cases));
    stop=max(cellfun(@(v)v.q.fineTime(end),cases));
    if ~isempty(o.TimeWindow)
        validateattributes(o.TimeWindow,{'double'},{'numel',2,'real','finite','increasing'});
        assert(o.TimeWindow(1)>=start&&o.TimeWindow(2)<=stop,'monitor:MovieWindow','Window outside union of actual observations');
        start=o.TimeWindow(1);
        stop=o.TimeWindow(2);
    end
    step=o.PlaybackSpeed/o.FrameRate;
    assert((stop-start)/step<=18000,'monitor:MovieBudget','At most18001 frames');
    t=start+(0:floor((stop-start)/step))*step;
    if isempty(t)||t(end)<stop-1e-12
        t(end+1)=stop;
    end
    series=cell(size(cases));
    for k=1:numel(cases)
        q=cases{k}.q;
        times=q.fineTime(:).';
        u=q.physicalUnits;
        values=[u.thetaRad(:).';u.omegaRadPerSecond(:).';u.torqueNm(:).'];
        assert(size(values,2)==numel(times)&&all(isfinite(times))&&all(diff(times)>0),'monitor:MovieData','Invalid saved times/physical arrays');
        inputRow=2+2*(q.spec.N+1)+1;
        expected=[q.spec.Sx*q.finePhysical(1:2,:);q.spec.su*q.finePhysical(inputRow,:)];
        assert(isequal(isnan(expected),isnan(values)),'monitor:MovieUnits','Physical missingness differs from raw state');
        mask=isfinite(expected)&isfinite(values);
        assert(max(abs(expected(mask)-values(mask)),[],'all')<=1e-12,'monitor:MovieUnits','Saved physical units inconsistent with raw state');
        frame=nan(3,numel(t));
        finite=all(isfinite(values),1);
        % A missing column or a missing quarter-delta observation splits the interval.
        begins=find(finite&[true,~finite(1:end-1)|diff(times)>q.spec.delta/4+1e-12]);
        for j=begins
            last=j;
            while last<numel(times)&&finite(last+1)&&times(last+1)-times(last)<=q.spec.delta/4+1e-12,last=last+1;
            end
            ix=t>=times(j)&t<=times(last);
            if last>j
                frame(:,ix)=interp1(times(j:last),values(:,j:last).',t(ix),'linear').';
            else
                ix=abs(t-times(j))<=1e-12;
                frame(:,ix)=repmat(values(:,j),1,nnz(ix));
            end
        end
        x=q.spec.physical.l*sin(o.AngleGain*frame(1,:));
        y=q.spec.physical.l*cos(o.AngleGain*frame(1,:));
        series{k}=struct('q',q,'id',cases{k}.id,'time',times,'values',values,'frame',frame,'available',all(isfinite(frame),1), ...
            'bobX',x,'bobY',y,'lengthMetres',q.spec.physical.l);
    end
    data=struct('frameTime',t,'series',{series},'interpolation','Adjacent finite saved observations only;NO DATA across gaps or after endpoints');
end
