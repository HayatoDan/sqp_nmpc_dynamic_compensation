function entry=register(root,folder,c,cfg,J,identity,provenance)
    %REGISTER reader成功後だけ、独立した新entryを非上書きで公開する。
    assert(provenance.readerRan&&provenance.reviewPassed,'cache:NotVerified','Reader success required');
    record=certificate_cache.check_evidence(folder,c,cfg,J,identity);
    oldScope=portable.data_scope(folder); %#ok<NASGU>
    provenance.reviewSHA256=portable.hash_file(fullfile(folder,'independent_review.json'));
    % 同じ関数で複数scopeを保持しない。MATLABのlocal破棄順序に依存しない。
    clear oldScope
    provenance.registeredAt=char(datetime('now','TimeZone','UTC','Format','yyyy-MM-dd''T''HH:mm:ss.SSSXXX'));
    if ~isfolder(root)
        [ok,message]=mkdir(root);
        assert(ok,'cache:Storage','Cannot create cache:%s',message);
    end
    keyRoot=fullfile(root,identity.key);
    if ~isfolder(keyRoot)
        [ok,message]=mkdir(keyRoot);
        assert(ok,'cache:Storage','Cannot create key folder:%s',message);
    end
    token=char(java.util.UUID.randomUUID);
    pending=fullfile(keyRoot,['.pending_',token]);
    destination=fullfile(keyRoot,['entry_',token]);
    mkdir(pending);
    pendingScope=portable.data_scope(pending); %#ok<NASGU>
    % 失敗したpendingは診断のため残す。lookupは決して候補にしない。
    copyfile(folder,fullfile(pending,'evidence'));
    assert(isequal(certificate_cache.inventory(folder),certificate_cache.inventory(fullfile(pending,'evidence'))), ...
        'cache:CopyIntegrity','Evidence changed while copying');
    save(fullfile(pending,'identity.mat'),'identity','-v7.3');
    manifest=struct('schema',identity.schema,'kind',identity.kind,'key',identity.key, ...
        'settingsWire',identity.settingsWire,'PfFingerprint',identity.PfFingerprint, ...
        'dataDigest',identity.dataDigest,'terminalMethod','idare/single-classical-RK4', ...
        'protected',identity.protected,'implementation',identity.implementation, ...
        'producerStatus',record.producerStatus,'provenance',provenance,'guarantees',record.guarantees, ...
        'identitySHA256',portable.hash_file(fullfile(pending,'identity.mat')), ...
        'files',certificate_cache.inventory(fullfile(pending,'evidence')));
    writeFile(fullfile(pending,'manifest.json'),jsonencode(manifest));
    writeFile(fullfile(pending,'manifest.sha256'),portable.hash_file(fullfile(pending,'manifest.json')));
    certificate_cache.validate(pending,c,cfg,J,identity);
    % 同じkeyの別writerもUUIDが異なる。既存entryを置換するmoveは使わない。
    assert(~isfolder(destination),'cache:Conflict','Entry already exists');
    [ok,message]=movefile(pending,destination);
    assert(ok,'cache:Storage','Atomic entry promotion failed:%s',message);
    entry=struct('folder',destination,'evidenceFolder',fullfile(destination,'evidence'),'manifest',manifest,'record',record);
end
function writeFile(file,text)
    fid=fopen(file,'w','n','UTF-8');
    assert(fid>=0,'cache:Storage','Cannot write cache file');
    cleanup=onCleanup(@()fclose(fid)); %#ok<NASGU>
    fwrite(fid,text,'char');
end
