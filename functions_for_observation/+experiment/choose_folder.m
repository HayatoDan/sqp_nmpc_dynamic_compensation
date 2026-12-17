function folder=choose_folder(prompt,startDir)
    if nargin<2, startDir=fullfile(portable.root,'outputs','results'); end
    while ~isfolder(startDir), startDir=fileparts(startDir); end
    message='A folder dialog requires a GUI. Pass the saved folder paths explicitly.';
    assert(usejava('awt'),'experiment:FolderDialog',message);
    try
        folder=uigetdir(startDir,prompt);
    catch cause
        failure=MException('experiment:FolderDialog','%s',message);
        throwAsCaller(addCause(failure,cause));
    end
end
