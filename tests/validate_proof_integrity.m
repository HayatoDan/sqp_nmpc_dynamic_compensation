function results=validate_proof_integrity(out,entry,c,cfg,J)
    %VALIDATE_PROOF_INTEGRITY 破損は隔離copyだけで作る。正規証拠はreadonly。
    identity=certificate_cache.identity(c,cfg,J);
    kinds={'manifest','proof','certificate','review','missing','absentPassed','producerOnly','source','derived'};
    rows=cell(size(kinds));
    for k=1:numel(kinds)
        base=fullfile(out,['tamper_',kinds{k},'_',char(java.util.UUID.randomUUID)]);
        destination=fullfile(base,identity.key,'entry_copy');
        mkdir(fullfile(base,identity.key));
        copyfile(entry.folder,destination);
        alternative=identity;
        switch kinds{k}
        case 'manifest'
            write(fullfile(destination,'manifest.json'),'{broken');
        case 'proof'
            write(fullfile(destination,'evidence','proof_evidence.mat'),'truncated');
        case 'certificate'
            write(fullfile(destination,'evidence','certificate.json'),'{}');
        case 'review'
            write(fullfile(destination,'evidence','independent_review.json'),'{"passed":false}');
        case 'missing'
            % 消すのはtest fixtureのreviewだけ。元cache/historical証拠に触れない。
            delete(fullfile(destination,'evidence','independent_review.json'));
        case 'absentPassed'
            write(fullfile(destination,'evidence','independent_review.json'),'{}');
            reseal(destination);
        case 'producerOnly'
            manifest=jsondecode(fileread(fullfile(destination,'manifest.json')));
            manifest.provenance.readerRan=false;
            write(fullfile(destination,'manifest.json'),jsonencode(manifest));
            reseal(destination);
        case 'source'
            alternative.protected(1).sha256=repmat('0',1,64);
        case 'derived'
            alternative.data.Pf(1)=alternative.data.Pf(1)+eps(alternative.data.Pf(1));
        end
        [found,decision,reason]=certificate_cache.lookup(base,c,cfg,J,alternative);
        assert(isempty(found)&&strcmp(decision,'REJECTED'),'cache:Test','Tampered entry accepted');
        rows{k}=struct('kind',kinds{k},'decision',decision,'reason',reason,'folder',base);
    end
    pendingRoot=fullfile(out,['interrupted_',char(java.util.UUID.randomUUID)]);
    mkdir(fullfile(pendingRoot,identity.key,'.pending_not_complete'));
    [found,decision,reason]=certificate_cache.lookup(pendingRoot,c,cfg,J,identity);
    assert(isempty(found)&&strcmp(decision,'MISS')&&strcmp(reason,'ONLY_INCOMPLETE_PENDING_ENTRIES'));
    changed=cfg;
    changed.alpha(1)=changed.alpha(1)+eps(changed.alpha(1));
    changedIdentity=certificate_cache.identity(c,changed,nmpc.jacobian(c,changed));
    [found,changedDecision]=certificate_cache.lookup(fileparts(fileparts(entry.folder)),c,changed,changedIdentity.data.J,changedIdentity);
    assert(isempty(found)&&strcmp(changedDecision,'MISS')&&~strcmp(changedIdentity.key,identity.key));
    invalidRoot=fullfile(out,'not_a_cache_directory.txt');
    write(invalidRoot,'Intentional fixture file');
    ioRejected=false;
    try
        certificate_cache.register(invalidRoot,entry.evidenceFolder,c,cfg,J,identity,entry.manifest.provenance);
    catch err
        ioRejected=true;
        ioIdentifier=err.identifier;
    end
    assert(ioRejected);
    original=certificate_cache.inventory(entry.folder);
    duplicate=certificate_cache.register(fileparts(fileparts(entry.folder)),entry.evidenceFolder,c,cfg,J,identity,entry.manifest.provenance);
    assert(~strcmp(duplicate.folder,entry.folder)&&isequal(original,certificate_cache.inventory(entry.folder)));
    results=struct('passed',true,'tampering',{rows},'interruptedDecision',decision,'interruptedReason',reason, ...
        'otherMathematicalChange',changedDecision,'cacheIORejected',ioRejected,'cacheIOIdentifier',ioIdentifier, ...
        'conflictPublishedDistinctEntries',true,'originalEntryUnchanged',true, ...
        'scope','Isolated corruption/negative copies;no mathematical producer or independent reader');
end
function reseal(folder)
    % integrityだけでなく論理的成功条件も検査するfixture。攻撃耐性の主張ではない。
    scope=portable.data_scope(folder); %#ok<NASGU>
    manifest=jsondecode(fileread(fullfile(folder,'manifest.json')));
    manifest.files=certificate_cache.inventory(fullfile(folder,'evidence'));
    write(fullfile(folder,'manifest.json'),jsonencode(manifest));
    write(fullfile(folder,'manifest.sha256'),portable.hash_file(fullfile(folder,'manifest.json')));
end
function write(file,value)
    fid=fopen(file,'w');
    assert(fid>=0);
    cleanup=onCleanup(@()fclose(fid)); %#ok<NASGU>
    fwrite(fid,value,'char');
end
