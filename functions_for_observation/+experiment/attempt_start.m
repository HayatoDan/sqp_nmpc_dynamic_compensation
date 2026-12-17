function [folder,started]=attempt_start(root,key,request)
    % Independent append-only attempts. No completed receipt means no hit.
    token=erase(char(java.util.UUID.randomUUID),'-');
    folder=fullfile(root,key(1:24),['a_',token(1:16)]);
    assert(~isfolder(folder),'experiment:AttemptCollision','Attempt directory already exists');
    [ok,message]=mkdir(folder);
    assert(ok,'experiment:Storage','%s',message);
    started=struct('request',request,'utc',experiment.utc,'status','STARTED');
    save(fullfile(folder,'started.mat'),'started','-v7');
end
