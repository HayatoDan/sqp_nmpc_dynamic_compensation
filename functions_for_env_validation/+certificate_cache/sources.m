function [protected,implementation]=sources
    %SOURCES Hash current proof dependencies and cache implementation with package-relative names.
    root=portable.root;
    files=dir(fullfile(root,'**','*.m'));
    protected=struct('path',{},'sha256',{});
    implementation=protected;
    for k=1:numel(files)
        file=fullfile(files(k).folder,files(k).name);
        name=strrep(file(numel(root)+2:end),'\','/');
        math=startsWith(name,'functions_for_simulation/')||startsWith(name,'functions_for_certificate/')|| ...
            startsWith(name,'functions_for_observation/+monitor/')|| ...
            (startsWith(name,'functions_for_env_validation/')&&~contains(name,'/+certificate_cache/'))|| ...
            startsWith(name,'+paper_demonstration_proof/')|| ...
            strcmp(name,'functions_for_observation/+experiment/configuration.m');
        cacheCode=contains(name,'/+certificate_cache/')||contains(name,'/+assessment/')|| ...
            strcmp(name,'functions_for_observation/observation_options.m');
        % User configuration is captured in source_info as provenance.
        if math||cacheCode
            entry=struct('path',name,'sha256',portable.hash_file(file));
            if math
                protected(end+1)=entry; %#ok<AGROW>
            else
                implementation(end+1)=entry; %#ok<AGROW>
            end
        end
    end
    [~,order]=sort({protected.path});
    protected=protected(order);
    [~,order]=sort({implementation.path});
    implementation=implementation(order);
end
