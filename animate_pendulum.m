function [videoFile,info]=animate_pendulum(savedFolder,options)
    %ANIMATE_PENDULUM 保存済みMATから単独/比較MP4。シミュレーション再実行なし。
    [environment,callerFolder]=paper_demonstration_proof.environment; %#ok<ASGLU>
    if nargin<1||isempty(savedFolder)||(isstring(savedFolder)&&isscalar(savedFolder)&&strlength(savedFolder)==0)
        savedFolder=uigetdir(fullfile(portable.root,'outputs'),'動画を作成する保存runフォルダーを選択');
        if isequal(savedFolder,0)
            videoFile='';
            info=struct('status','CANCELLED','cancelled',true);
            return;
        end
    end

    assert((ischar(savedFolder)&&isrow(savedFolder))||(isstring(savedFolder)&&isscalar(savedFolder)), ...
        'monitor:MovieInput','Pass a saved run folder path.');
    savedFolder=portable.explicit_path(savedFolder,callerFolder);
    assert(isfolder(savedFolder)&&isfile(fullfile(savedFolder,'result.mat'))&&isfolder(fullfile(savedFolder,'cases')), ...
        'monitor:MovieInput','Select a saved run folder containing result.mat and cases/.');

    if nargin<2
        options=struct;
    end
    o=animation_options;
    assert(isstruct(options)&&isscalar(options)&&isempty(setdiff(fieldnames(options),fieldnames(o))),'monitor:MovieOption','Unknown option');
    for key=fieldnames(options).'
        o.(key{1})=options.(key{1});
    end

    for key={'FrameRate','PlaybackSpeed','AngleGain'}
        validateattributes(o.(key{1}),{'double'},{'scalar','positive','finite','real'});
    end
    for key={'Width','Height'}
        validateattributes(o.(key{1}),{'double'},{'scalar','integer','>=',240});
        assert(mod(o.(key{1}),2)==0);
    end
    validateattributes(o.Quality,{'double'},{'scalar','real','finite','>=',0,'<=',100});
    assert(ismember(o.Visible,{'on','off'})&&iscellstr(o.Designs)&&numel(unique(o.Designs))==numel(o.Designs));
    assert(ischar(o.CaseId)&&~isempty(regexp(o.CaseId,'^[A-Za-z0-9_-]+$','once')));

    % 保存状態を読むだけで、plant・QP・参照oracleを計算し直さない。
    [cases,files]=monitor.load_cases(savedFolder,o.CaseId,o.Designs);
    raw=dir(fullfile(savedFolder,'**','*.mat'));
    allFiles=arrayfun(@(a)fullfile(a.folder,a.name),raw,'UniformOutput',false);
    before=cellfun(@monitor.hash_file,allFiles,'UniformOutput',false);
    data=experiment.movie_data(cases,o);

    % 動画は元データと同じrun内へ、日時と短いIDで上書きせず保存する。
    if isempty(o.OutputRoot)
        o.OutputRoot=fullfile(savedFolder,'animations');
    else
        o.OutputRoot=portable.explicit_path(o.OutputRoot,callerFolder);
    end
    folder=timestamped_output_folder(o.OutputRoot,'animation');
    videoFile=fullfile(folder,'pendulum.mp4');

    info=struct('status','WRITING','options',o,'sourceFiles',{files},'allRawFiles',{allFiles},'inputHashes',{before}, ...
        'frameCount',numel(data.frameTime),'frameRate',o.FrameRate,'width',o.Width,'height',o.Height, ...
        'physicalTime',data.frameTime,'videoDurationExpected',numel(data.frameTime)/o.FrameRate, ...
        'interpolation',data.interpolation,'evidence','Saved physical data only;not feasibility or stability proof');
    summaries=cell(size(cases));
    for k=1:numel(cases)
        q=cases{k}.q;
        summaries{k}=struct('caseID',cases{k}.id,'name',q.name,'scenarioID',q.scenarioID,'modelHash',q.modelHash,'settings',q.spec,'initialX',q.initialX,'initialP',q.initialP, ...
            'initialWarm',q.warm(:,1),'initialHeld',q.held(:,1),'observedWindow',[q.fineTime(1),q.fineTime(end)], ...
            'status',q.status,'integrationStatus',q.integrationStatus,'events',q.eventRecords);
        if isfield(q,'testInjection')
            summaries{k}.testInjection=q.testInjection;
        end
    end
    info.caseSummaries=summaries;
    fig=[];
    writer=[];
    try
        profiles=VideoWriter.getProfiles;
        assert(any(strcmp({profiles.Name},'MPEG-4')),'monitor:MPEG4Unavailable','MATLAB MPEG-4 encoder unavailable');
        save(fullfile(folder,'animation_arrays.mat'),'data','o','-v7.3');
        fig=figure('Visible',o.Visible,'Color','w','Units','pixels','Position',[30,30,o.Width,o.Height], ...
            'MenuBar','none','ToolBar','none','Resize','off');
        count=numel(cases);
        columns=max(2,count);
        layout=tiledlayout(fig,2,columns,'TileSpacing','compact','Padding','compact');
        rods=gobjects(1,count);
        bobs=rods;
        readout=rods;
        colors=lines(count);
        for k=1:count
            ax=nexttile(layout,k);
            hold on;
            L=data.series{k}.lengthMetres;
            pivot=-.7*L;
            plot([pivot,pivot],[0,L],'k:');
            plot(pivot,0,'ko','MarkerFaceColor','k');
            rods(k)=plot([pivot,pivot],[0,L],'-','LineWidth',4,'Color',colors(k,:));
            bobs(k)=plot(pivot,L,'o','MarkerSize',15,'MarkerFaceColor',colors(k,:));
            axis equal;
            xlim([-1.8,2.5]*L);
            ylim([-1.35,1.25]*L);
            set(ax,'XTick',[],'YTick',[]);
            box on;
            title(cases{k}.q.name,'Interpreter','none');
            readout(k)=text(.6*L,1.0*L,'','VerticalAlignment','top','Interpreter','none','FontSize',11);
        end
        angleAx=nexttile(layout,columns+1);
        hold on;
        torqueAx=angleAx;
        if count>1,torqueAx=nexttile(layout,columns+2);
            hold on;
        end
        for k=1:count
            v=data.series{k};
            plot(angleAx,v.time,v.values(1,:),'Color',colors(k,:),'DisplayName',[v.q.name,' angle']);
            if count==1
                yyaxis(torqueAx,'right');
            end
            plot(torqueAx,v.time,v.values(3,:),'Color',colors(k,:),'LineStyle','--','DisplayName',[v.q.name,' torque']);
            bounds=v.q.spec.physicalInputLimit;
            yline(torqueAx,bounds,'k:','HandleVisibility','off');
            yline(torqueAx,-bounds,'k:','HandleVisibility','off');
        end
        axesList=angleAx;
        if count>1,axesList=[angleAx,torqueAx];
        end
        for ax=axesList
            grid(ax,'on');
            xlabel(ax,'Physical time (s)');
            xlim(ax,[data.frameTime(1),max(data.frameTime(end),data.frameTime(1)+eps)]);
            legend(ax,'Location','best','Interpreter','none');
        end
        ylabel(angleAx,'Actual angle (rad)');
        ylabel(torqueAx,'Actual torque (N m)');
        cursors=[xline(angleAx,0,':','HandleVisibility','off'),xline(torqueAx,0,':','HandleVisibility','off')];
        heading=sgtitle(layout,'','Interpreter','none');
        writer=VideoWriter(videoFile,'MPEG-4');
        writer.FrameRate=o.FrameRate;
        writer.Quality=o.Quality;
        open(writer);
        frameFlags=cell(count,numel(data.frameTime));
        % 観測済み区間内だけを補間してframeを作る。欠損・終了後はNO DATA。
        for j=1:numel(data.frameTime)
            t=data.frameTime(j);
            for k=1:count
                v=data.series{k};
                set(rods(k),'XData',[-.7*v.lengthMetres,v.bobX(j)-.7*v.lengthMetres],'YData',[0,v.bobY(j)]);
                set(bobs(k),'XData',v.bobX(j)-.7*v.lengthMetres,'YData',v.bobY(j));
                if ~v.available(j)
                    set(rods(k),'XData',[NaN,NaN],'YData',[NaN,NaN]);
                    message=sprintf('NO DATA\nObserved end %.6g s',v.time(end));
                    set(readout(k),'Color',[.8,0,0]);
                    frameFlags{k,j}='NO DATA';
                else
                    records=v.q.eventRecords;
                    types={};
                    if ~isempty(records)
                        types=unique({records([records.detectedTime]<=t).type});
                    end
                    flags=strjoin(types,newline);
                    if isempty(flags),flags='No recorded events';
                    else,flags=['EVENT HISTORY:',newline,flags];
                    end
                    bounds=[v.q.spec.physicalStateLimits;v.q.spec.physicalInputLimit];
                    boxStatus='Frame physical box: INSIDE';
                    if any(bounds-abs(v.frame(:,j))<0),boxStatus='Frame physical box: OUTSIDE';
                    end
                    flags=[boxStatus,newline,flags];
                    message=sprintf('t=%.4f s\ntheta=%.6g rad\nomega=%.6g rad/s\nu=%.6g N m\n%s',t,v.frame(1,j),v.frame(2,j),v.frame(3,j),flags);
                    set(readout(k),'Color',[0,0,0]);
                    if ~isempty(types),set(readout(k),'Color',[.75,.1,0]);
                    end
                    frameFlags{k,j}=flags;
                end
                set(readout(k),'String',message);
            end
            heading.String=sprintf('Physical t=%.4f s | geometric AngleGain=%g | numerical values UN SCALED',t,o.AngleGain);
            for cursor=cursors
                cursor.Value=t;
            end
            drawnow;
            frame=getframe(fig);
            pixels=frame.cdata;
            if size(pixels,1)~=o.Height||size(pixels,2)~=o.Width
                pixels=pixels(round(linspace(1,size(pixels,1),o.Height)),round(linspace(1,size(pixels,2),o.Width)),:);
            end
            writeVideo(writer,pixels);
            if j==1
                imwrite(pixels,fullfile(folder,'preview.png'));
            end
            if any(cellfun(@(x)contains(x,'REFERENCE_VALIDITY_LOSS')||contains(x,'PHYSICAL_EXCEEDANCE')||strcmp(x,'NO DATA'),frameFlags(:,j)))
                imwrite(pixels,fullfile(folder,'event_preview.png'));
            end
        end
        close(writer);
        writer=[];
        close(fig);
        fig=[];
        % エンコード後の動画を読み直してframe数・寸法・fpsを検査する。
        reader=VideoReader(videoFile);
        frames=0;
        while hasFrame(reader),readFrame(reader);
            frames=frames+1;
        end
        assert(frames==numel(data.frameTime)&&reader.Width==o.Width&&reader.Height==o.Height&&abs(reader.FrameRate-o.FrameRate)<1e-6,'monitor:VideoDecode','Encoded video metadata mismatch');
        after=cellfun(@monitor.hash_file,allFiles,'UniformOutput',false);
        assert(isequal(before,after),'monitor:Mutation','Raw MAT changed');
        info.status='ENCODED_AND_DECODED';
        info.decodedFrameCount=frames;
        info.videoDuration=reader.Duration;
        info.frameFlags=frameFlags;
        info.outputHashes=after;
        info.videoSHA256=monitor.hash_file(videoFile);
        info.geometryLengths=cellfun(@(v)v.lengthMetres,data.series);
    catch err
        if ~isempty(writer)
            try
                close(writer);
            catch
            end;
        end
        if ~isempty(fig)&&isgraphics(fig)
            close(fig);
        end
        info.status='VIDEO_EXPORT_FAILED';
        info.identifier=err.identifier;
        info.message=err.message;
        writeInfo;
        rethrow(err);
    end
    writeInfo;
    function writeInfo
        fid=fopen(fullfile(folder,'animation_manifest.json'),'w','n','UTF-8');
        fwrite(fid,jsonencode(info),'char');
        fclose(fid);
    end
end
