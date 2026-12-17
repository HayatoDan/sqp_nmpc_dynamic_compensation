function attempt_finish(folder,record)
    scope=portable.data_scope(folder); %#ok<NASGU>
    assert(~isfile(fullfile(folder,'receipt.mat')),'experiment:Storage','Attempt already finalized');
    record.completedUTC=experiment.utc;
    record.files=certificate_cache.inventory(folder);
    save(fullfile(folder,'pending.mat'),'record','-v7');
    checksum=portable.hash_file(fullfile(folder,'pending.mat'));
    fid=fopen(fullfile(folder,'receipt.sha256'),'w');
    assert(fid>=0,'experiment:Storage','Cannot write attempt checksum');
    cleanup=onCleanup(@()fclose(fid));
    assert(fprintf(fid,'%s\n',checksum)>0,'experiment:Storage','Cannot write attempt checksum');
    clear cleanup
    % Publish inside the private UUID directory using an atomic rename.
    source=java.io.File(fullfile(folder,'pending.mat'));
    destination=java.io.File(fullfile(folder,'receipt.mat'));
    options=javaArray('java.nio.file.CopyOption',1);
    options(1)=java.nio.file.StandardCopyOption.ATOMIC_MOVE;
    % A Windows file watcher may briefly hold a just-written receipt open.
    % Retry the same atomic publication in its private directory.
    delays=[.05,.1,.2,.4,.8];
    for attempt=1:numel(delays)+1
        try
            javaMethod('move','java.nio.file.Files',source.toPath(),destination.toPath(),options);
            return;
        catch err
            transient=ispc&&contains(err.message,'java.nio.file.FileSystemException:')&& ...
                isfile(fullfile(folder,'pending.mat'))&&~isfile(fullfile(folder,'receipt.mat'));
            if ~transient||attempt>numel(delays)
                rethrow(err);
            end
            pause(delays(attempt));
        end
    end
end
