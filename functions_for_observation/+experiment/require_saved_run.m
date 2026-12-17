function require_saved_run(folder,files)
    present=cellfun(@(file)isfile(fullfile(folder,file)),files);
    assert(all(present),'experiment:SavedRunFolder', ...
        'Select an experiment_* folder. Missing from %s: %s',folder,strjoin(files(~present),', '));
end
