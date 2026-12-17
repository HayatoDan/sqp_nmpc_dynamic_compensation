function write_json(file,data)
    file=portable.guard(file,'write-json');
    text=jsonencode(data);
    fid=fopen(file,'w','n','UTF-8');
    assert(fid>=0,'portable:IO','Cannot write file');
    c=onCleanup(@()fclose(fid));
    fprintf(fid,'%s\n',text);
end
