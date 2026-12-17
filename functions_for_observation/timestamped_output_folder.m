function folder=timestamped_output_folder(parent,label)
    %TIMESTAMPED_OUTPUT_FOLDER 日本時間の日時と8桁IDで、新規保存先を作る。
    % 保存先の整理だけを担当し、制御器・証明cacheの同一性には関与しない。
    if isempty(parent)
        parent=fullfile(portable.root,'outputs');
    end
    if ~isfolder(parent)
        [ok,message]=mkdir(parent);
        assert(ok,'monitor:OutputDirectory','Cannot create output parent: %s',message);
    end
    timestamp=char(datetime('now','TimeZone','Asia/Tokyo','Format','yyyyMMdd_HHmmss'));
    suffixLength=8;
    maxAttempts=10;
    for attempt=1:maxAttempts
        token=strrep(char(java.util.UUID.randomUUID),'-','');
        folder=fullfile(parent,[label,'_',timestamp,'_',token(1:suffixLength)]);
        if isfolder(folder)||isfile(folder)
            continue;
        end
        [ok,message,messageID]=mkdir(folder);
        assert(ok,'monitor:OutputDirectory','Cannot create output directory: %s',message);
        % 存在確認後に別processが同名を作った場合は次のIDで再試行する。
        if isempty(messageID)
            return;
        end
    end
    error('monitor:OutputCollision','Could not allocate a unique output directory');
end
