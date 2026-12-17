function cleanup=diary_scope(file)
    %DIARY_SCOPE Restore both caller diary filename and on/off state,even on error.
    state=get(0,'Diary');
    previous=get(0,'DiaryFile');
    cleanup=onCleanup(@()restore(previous,state));
    diary('off');
    diary(file);
end
function restore(file,state)
    diary('off');
    set(0,'DiaryFile',file);
    diary(state);
end
