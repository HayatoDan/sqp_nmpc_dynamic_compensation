function check_sources(candidate,identity)
    %CHECK_SOURCES 元のreader/prover/数学依存のbyte同一性を保守的に要求。
    old=candidate.source.files;
    for k=1:numel(old)
        old(k).path=strrep(old(k).path,'\','/');
    end
    for item=identity.protected
        index=find(strcmp({old.path},item.path));
        same=isscalar(index)&&strcmp(old(index).sha256,item.sha256);
        assert(same,'cache:SourceMismatch','Original verified source differs or is missing:%s',item.path);
    end
end
