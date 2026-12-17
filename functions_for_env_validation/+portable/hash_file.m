function value=hash_file(file)
    file=portable.guard(file,'hash-read');
    fid=fopen(file,'rb');
    assert(fid>=0,'portable:IO','Cannot open %s',file);
    c=onCleanup(@()fclose(fid));
    md=javaMethod('getInstance','java.security.MessageDigest','SHA-256');
    while ~feof(fid)
        bytes=fread(fid,1024*1024,'*uint8');
        if ~isempty(bytes)
            md.update(bytes);
        end;
    end
    value=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2).',1,[]));
end
