function figures(folder,a,design,o,style,analysisDir)
    timer=tic;
    labels={a.linear.name};
    palette=lines(numel(labels));
    if isempty(o.designs), o.designs=labels; end
    assert(all(ismember(o.designs,labels)),'experiment:Figures','Unknown saved compensator name');
    kinds=find(ismember(labels,o.designs));
    columns=o.scenarios;
    if isempty(columns), columns=1:size(a.cases,2); end
    assert(all(columns<=size(a.cases,2)),'experiment:Figures','Scenario selection exceeds saved initial conditions');
    cases=a.cases(kinds,columns);
    skip=struct('figure',{},'reason',{});
    exported={};
    for type=unique(o.types,'stable')
        label=type{1};
        switch label
            case 'spectrum'
                l=a.linear(ismember({a.linear.name},o.designs)&strcmp({a.linear.status},'COMPLETE'));
                if isempty(l), skipped(label,'No saved complete spectrum'); continue; end
                f=canvas(12);
                ax=axes(f);
                hold(ax,'on');
                q=linspace(0,2*pi,500);
                plot(ax,cos(q),sin(q),'k:','DisplayName','Unit circle');
                for k=1:numel(l)
                    color=palette(strcmp(labels,l(k).name),:);
                    z=l(k).lambda;
                    plot(ax,real(z),imag(z),'.','Color',color,'DisplayName',l(k).name);
                    m=l(k).modes.dominant;
                    d=complex([m.real],[m.imag]);
                    d=[d,conj(d(imag(d)~=0))];
                    plot(ax,real(d),imag(d),'o','Color',color,'HandleVisibility','off');
                end
                axis(ax,'equal'); grid(ax,'on'); legend(ax,'Location','best','Interpreter','none');
                xlabel(ax,'Real part'); ylabel(ax,'Imaginary part');
                export(f,'eigenvalue_distribution');
            case 'bode'
                selected=a.linear(kinds);
                selected=selected(arrayfun(@(x)~isempty(fieldnames(x.frequency)),selected));
                if isempty(selected), skipped(label,'No saved frequency response'); continue; end
                [f,lay]=panels(2,12);
                units={'Gain (dB)','Phase (deg)'};
                for row=1:2
                    ax=nexttile(lay);
                    hold(ax,'on');
                    for k=1:numel(selected)
                        d=selected(k).frequency;
                        values={d.gainDB,d.phaseDeg};
                        color=palette(strcmp(labels,selected(k).name),:);
                        plot(ax,d.omega,values{row},'Color',color,'DisplayName',selected(k).name);
                    end
                    set(ax,'XScale','log');
                    ylabel(ax,units{row}); grid(ax,'on');
                    legend(ax,'Location','best','Interpreter','none');
                end
                xlabel(lay,'Angular frequency (rad/s)');
                export(f,'bode_compensator');
            case 'contours'
                selected=design(ismember({design.name},o.designs));
                used=false;
                for item=selected
                    if isempty(item.search)||~any(isfinite(item.search.main.scores),'all'), continue; end
                    if ismember('alpha_DC',item.search.history.Properties.VariableNames)
                        search_cloud(item);
                    elseif isfield(item.search.main,'a')
                        contours(item);
                    else
                        static_curve(item);
                    end
                    used=true;
                end
                if ~used, skipped(label,'No usable AUTO search grid for selected compensators'); end
            case 'sweep'
                if nnz(any(~cellfun(@isempty,cases),1))<2
                    skipped(label,'At least two initial conditions with saved analysis are required'); continue;
                end
                sweep;
            otherwise
                for j=1:numel(columns)
                    id=sprintf('P%02d',columns(j));
                    name=[id,'_',label];
                    if all(cellfun(@isempty,cases(:,j)))
                        skipped(name,'No saved analysis for this scenario'); continue;
                    end
                    time_series(label,name,j);
                end
        end
    end
    portable.write_json(fullfile(folder,'figure_manifest.json'),struct('exported',{exported},'skipped',skip, ...
        'options',o,'style',style,'analysisDir',analysisDir,'experimentSHA256',a.experimentSHA256,'elapsedSeconds',toc(timer)));

    function search_cloud(item)
        f=canvas(12);
        ax=axes(f);
        hold(ax,'on');
        h=item.search.history;
        keep=h.eligible&isfinite(h.rho);
        scatter3(ax,h.alpha_A(keep),h.alpha_D(keep),h.alpha_DC(keep),12,h.rho(keep),'filled');
        theta=item.search.alpha;
        if ~isempty(theta), plot3(ax,theta(1),theta(2),theta(3),'kp','MarkerSize',12); end
        set(ax,'XScale','log','YScale','log','ZScale','log');
        view(ax,3); grid(ax,'on');
        xlabel(ax,'\alpha_A'); ylabel(ax,'\alpha_D'); zlabel(ax,'\alpha_{DC}');
        cb=colorbar(ax); cb.Label.String='Spectral radius';
        title(ax,item.name,'Interpreter','none');
        export(f,['spectral_radius_search_',item.name]);
    end

    function static_curve(item)
        f=canvas(12);
        ax=axes(f);
        hold(ax,'on');
        search=item.search;
        plot(ax,search.main.d,search.main.scores,'-','DisplayName','Main grid');
        plot(ax,search.repeat.d,search.repeat.scores,'.','DisplayName','Check grid');
        h=search.history;
        keep=h.stage=="refine";
        if any(keep), plot(ax,h.gain(keep),h.rho(keep),'.','DisplayName','Refinement'); end
        plot(ax,search.alpha,search.rho,'kp','MarkerSize',10,'DisplayName','Selected');
        yline(ax,1,'k:','DisplayName','Schur boundary');
        set(ax,'XScale','log');
        xlabel(ax,'Static gain'); ylabel(ax,'Spectral radius');
        title(ax,item.name,'Interpreter','none');
        grid(ax,'on'); legend(ax,'Location','best','Interpreter','none');
        export(f,['spectral_radius_static_',item.name]);
    end

    function contours(item)
        f=canvas(12);
        ax=axes(f);
        hold(ax,'on');
        g=item.search.main;
        contourf(ax,g.a,g.d,g.scores,24,'LineColor','none','HandleVisibility','off');
        cb=colorbar(ax); cb.Label.String='Spectral radius';
        if min(g.scores,[],'all')<1&&max(g.scores,[],'all')>1
            contour(ax,g.a,g.d,g.scores,[1,1],'k-','DisplayName','Schur boundary');
        end
        if g.d(1)<=1&&g.d(end)>=1, yline(ax,1,'k--','DisplayName','Unit-gain line'); end
        if ~isempty(item.search.alpha)
            plot(ax,item.search.alpha(1),item.search.alpha(2),'wp','MarkerSize',12,'DisplayName','Selected');
        end
        set(ax,'XScale','log','YScale','log');
        xlim(ax,g.a([1,end])); ylim(ax,g.d([1,end]));
        xlabel(ax,'\alpha_A'); ylabel(ax,'\alpha_D');
        title(ax,item.name,'Interpreter','none');
        legend(ax,'Location','best','Interpreter','none');
        export(f,['spectral_radius_contours_',item.name]);
    end

    function time_series(type,name,j)
        units=labels_for(type);
        [f,lay]=panels(numel(units),max(9,4.2*numel(units)));
        limits=[a.config.physicalStateLimits;a.config.physicalInputLimit];
        fitStatus={};
        for row=1:numel(units)
            ax=nexttile(lay);
            hold(ax,'on');
            for k=1:numel(kinds)
                r=cases{k,j};
                if isempty(r), continue; end
                color=palette(kinds(k),:);
                [time,values,useLog]=series(r,type,row);
                lineStyle='-';
                if strcmp(type,'modes')&&row==2, lineStyle='o'; end
                plot(ax,time,values,lineStyle,'Color',color,'DisplayName',r.label);
                if useLog, set(ax,'YScale','log'); end
                if strcmp(type,'linear')
                    w=r.linear(row,:);
                    if row==3, w=positive(r.linearNorm); end
                    plot(ax,time,w,'--','Color',color,'DisplayName',[r.label,' linear']);
                elseif strcmp(type,'envelope')&&strcmp(r.envelope.status,'OBSERVED_ENVELOPE')
                    plot(ax,r.envelope.time,positive(r.envelope.bound),'--','Color',color, ...
                        'DisplayName',[r.label,' observed envelope']);
                elseif strcmp(type,'modes')
                    m=r.fitted;
                    if row==1
                        plot(ax,m.peakTimes,m.peakValues,'o','Color',color,'HandleVisibility','off');
                        fitStatus{end+1}=[r.label,' ',strrep(m.status,'_',' ')]; %#ok<AGROW>
                    elseif isfinite(m.peakSigma)
                        t=linspace(m.window(1),m.window(2));
                        fitLabel=' rejected fit';
                        if strcmp(m.status,'IDENTIFIED'), fitLabel=' fitted peaks'; end
                        plot(ax,t,m.logOffset+m.peakSigma*t,'--','Color',color,'DisplayName',[r.label,fitLabel]);
                    end
                end
                if isfinite(r.referenceLoss)
                    xline(ax,r.referenceLoss,'--','Color',color,'HandleVisibility','off');
                end
            end
            if strcmp(type,'physical')
                yline(ax,[-limits(row),limits(row)],'k:','HandleVisibility','off');
            end
            if ~isempty(o.timeWindow), xlim(ax,o.timeWindow); end
            if row==1||strcmp(type,'modes'), legend(ax,'Location','best','Interpreter','none'); end
            if strcmp(type,'modes')&&row==1, subtitle(ax,strjoin(fitStatus,' | ')); end
            ylabel(ax,units{row}); grid(ax,'on');
        end
        xlabel(lay,'Time (s)');
        export(f,name);
    end

    function sweep
        [f,lay]=panels(5,19);
        units={'Peak angle (rad)','Peak velocity (rad/s)','Peak torque (N m)', ...
            'KKT branch loss time (s)','Final physical state norm'};
        initials=a.config.initialConditions(:,columns);
        x=rad2deg(initials(1,:));
        xName='Initial angle (deg)';
        useAngle=all(initials(2,:)==0)&&all(x>0)&&numel(unique(x))==numel(x);
        if ~useAngle, x=columns; xName='Initial-condition column'; end
        limits=[a.config.physicalStateLimits;a.config.physicalInputLimit];
        for row=1:numel(units)
            ax=nexttile(lay);
            hold(ax,'on');
            for k=1:numel(kinds)
                color=palette(kinds(k),:);
                values=nan(size(x));
                maintained=false(size(x));
                for j=1:numel(x)
                    r=cases{k,j};
                    if isempty(r), continue; end
                    stats=[r.physicalPeak;r.referenceLoss;r.finalStateNorm];
                    values(j)=stats(row);
                    maintained(j)=r.referenceMaintained;
                end
                plot(ax,x,values,'o-','Color',color,'DisplayName',labels{kinds(k)});
                if row==4&&any(maintained)
                    plot(ax,x(maintained),repmat(a.config.duration,1,nnz(maintained)),'^','Color',color, ...
                        'DisplayName',[labels{kinds(k)},' maintained']);
                end
            end
            if row<=3, yline(ax,limits(row),'k:','DisplayName','Limit'); end
            if useAngle, set(ax,'XScale','log'); end
            if row==5&&any(initials(:)~=0), set(ax,'YScale','log'); end
            grid(ax,'on'); ylabel(ax,units{row});
            if ismember(row,[1,4]), legend(ax,'Location','best','Interpreter','none'); end
        end
        xlabel(lay,xName);
        export(f,'initial_condition_sweep');
    end

    function f=canvas(height)
        f=figure('Color','white','Visible',style.visible,'Units','centimeters', ...
            'Position',[1,1,style.widthCm,height],'DefaultLineLineWidth',style.lineWidth);
    end

    function [f,lay]=panels(n,height)
        f=canvas(height);
        lay=tiledlayout(f,n,1,'TileSpacing','compact','Padding','compact');
    end

    function export(f,name)
        if strcmp(style.visible,'off'), cleanup=onCleanup(@()close(f)); end %#ok<NASGU>
        set(findall(f,'Type','axes'),'FontName',style.font,'FontSize',style.fontSize,'LineWidth',.65,'TickDir','out');
        for extension=unique(style.formats,'stable')
            file=fullfile(folder,[name,'.',extension{1}]);
            switch extension{1}
                case 'fig', savefig(f,file);
                case 'pdf', exportgraphics(f,file,'ContentType','vector');
                case 'png', exportgraphics(f,file,'Resolution',style.dpi);
            end
        end
        exported{end+1}=name;
    end

    function skipped(name,reason)
        skip(end+1)=struct('figure',name,'reason',reason);
    end
end

function units=labels_for(type)
    switch type
        case 'physical', units={'Angle (rad)','Angular velocity (rad/s)','Torque (N m)'};
        case 'errors', units={'||y||_2','||e_w||_2','||d||_2'};
        case 'linear', units={'Angle (rad)','Angular velocity (rad/s)','||v||_2'};
        case 'modes', units={'Angle (rad)','Log peak amplitude'};
        otherwise, units={'E_k'};
    end
end

function [time,values,useLog]=series(r,type,row)
    time=r.sampleTime;
    useLog=false;
    switch type
        case 'physical'
            time=r.trace.time;
            values=r.trace.physical(row,:);
        case 'errors'
            values=positive(r.E(row,:));
            useLog=true;
        case 'linear'
            values=r.V(row,:);
            if row==3, values=positive(r.vNorm); useLog=true; end
        case 'modes'
            if row==1
                admissible=r.trace.time<r.fitted.availableUntil;
                time=r.trace.time(admissible);
                values=r.trace.physical(1,admissible);
            else
                time=r.fitted.peakTimes;
                values=log(r.fitted.peakValues);
            end
        otherwise
            values=positive(r.E(4,:));
            useLog=true;
    end
end

function values=positive(values)
    values(values<=0)=NaN;
end
