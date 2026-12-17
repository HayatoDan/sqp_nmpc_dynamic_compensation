function [entry,decision,reason]=lookup(root,c,cfg,J,identity)
    %LOOKUP 過去reports/archiveは検索しない。指定cacheの完成entryだけを検査。
    entry=[];
    decision='MISS';
    reason='NO_MATCHING_ENTRY';
    if ~isfolder(root)
        return;
    end
    folders=dir(fullfile(root,identity.key,'entry_*'));
    folders=folders([folders.isdir]);
    if isempty(folders)&&~isempty(dir(fullfile(root,identity.key,'.pending_*')))
        reason='ONLY_INCOMPLETE_PENDING_ENTRIES';
    end
    for k=1:numel(folders)
        try
            entry=certificate_cache.validate(fullfile(folders(k).folder,folders(k).name),c,cfg,J,identity);
            decision='HIT';
            reason='PREVIOUS_READER_AND_CURRENT_EXACT_APPLICABILITY';
            return;
        catch err
            decision='REJECTED';
            reason=[err.identifier,': ',err.message];
        end
    end
end
