function digest=hash_file(file)
    %HASH_FILE 保存runはpackage外も選べる。読取り専用のSHA256。
    fid=fopen(file,'rb');
    assert(fid>=0,'monitor:File','Cannot read saved file');
    guard=onCleanup(@()fclose(fid)); %#ok<NASGU>
    bytes=fread(fid,Inf,'*uint8');
    md=java.security.MessageDigest.getInstance('SHA-256');
    md.update(bytes);
    digest=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2).',1,[]));
end
