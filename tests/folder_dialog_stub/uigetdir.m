function chosen=uigetdir(startDir,prompt)
    % Test-only shadow. Record each request and return scripted responses.
    state=getappdata(0,'paper_dialog_fixture');
    assert(~isempty(state.responses),'paperTest:UnexpectedDialog','Unexpected folder dialog');
    chosen=state.responses{1};
    state.responses(1)=[];
    state.requests{end+1}=struct('start',startDir,'prompt',prompt);
    setappdata(0,'paper_dialog_fixture',state);
end
