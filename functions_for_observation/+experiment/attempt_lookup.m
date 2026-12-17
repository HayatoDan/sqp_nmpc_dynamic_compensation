function [hit,reason]=attempt_lookup(root,key,identity)
    hit=[];
    reason='NO_REUSABLE_ATTEMPT';
    entries=dir(fullfile(root,key(1:24),'a_*'));
    entries=entries([entries.isdir]);
    [~,order]=sort([entries.datenum],'descend');
    order=reshape(order,1,[]);
    for k=order
        folder=fullfile(entries(k).folder,entries(k).name);
        file=fullfile(folder,'receipt.mat');
        if ~isfile(file)
            reason='INCOMPLETE_OR_INTERRUPTED_ATTEMPT';
            continue;
        end
        try
            scope=portable.data_scope(folder);
            assert(strcmp(strtrim(fileread(fullfile(folder,'receipt.sha256'))),portable.hash_file(file)), ...
                'experiment:AttemptIntegrity','Receipt checksum mismatch');
            saved=load(file,'record');
            r=saved.record;
            if ~r.reusable
                clear scope
                continue;
            end
            assert(strcmp(r.key,key)&&isequal(r.identity,identity),'experiment:AttemptIdentity','Attempt identity mismatch');
            current=certificate_cache.inventory(folder);
            current=current(~ismember({current.path},{'receipt.mat','receipt.sha256'}));
            assert(isequal(current,r.files),'experiment:AttemptIntegrity','Attempt artifact inventory mismatch');
            if isfield(r,'artifactFolder')
                assert(isfolder(r.artifactFolder)&&isequal(certificate_cache.inventory(r.artifactFolder),r.artifacts), ...
                    'experiment:AttemptIntegrity','Proof attempt artifact inventory mismatch');
            end
            if isempty(hit)||r.priority>hit.priority|| ...
                    r.priority==hit.priority&&is_later(r.completedUTC,hit.completedUTC)
                hit=r;
                hit.attemptFolder=folder;
            end
        catch err
            reason=[err.identifier,': ',err.message];
        end
        clear scope
    end
    if ~isempty(hit)&&strcmp(reason,'NO_REUSABLE_ATTEMPT')
        reason='CURRENT_IDENTITY_AND_COMPLETE_PREVIOUS_RECEIPT';
    end
end

function yes=is_later(a,b)
    ordered=sort({a,b});
    yes=strcmp(ordered{end},a);
end
