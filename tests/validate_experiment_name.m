function validate_experiment_name()
    scope=paper_demonstration_proof.environment; %#ok<NASGU>
    start=configuration;
    assert(isequal(start.experimentName,"three_comp"));
    [baseline,defaults]=experiment.configuration(start);
    assert(isequal(defaults.experimentName,'three_comp')&&~isfield(baseline,'experimentName'));

    valid={'pattern_c',"pattern_A",'paper_three_comparison',"delta_20ms",'a-B_09',repmat('x',1,40)};
    for k=1:numel(valid)
        cfg=start;
        cfg.experimentName=valid{k};
        [flat,public]=experiment.configuration(cfg);
        assert(isequal(public.experimentName,char(valid{k}))&&isequaln(flat,baseline));
        assert(isequaln(rmfield(public,'experimentName'),rmfield(defaults,'experimentName')));
        parent=fullfile(public.storage.resultRoot,public.experimentName);
        canonical=portable.explicit_path(parent);
        assert(strcmp(canonical,parent)||(ispc&&strcmpi(canonical,parent)));
        assert(strcmp(fileparts(parent),defaults.storage.resultRoot));
    end

    invalid={'',"",'..','.','../out','a/b','a\b','C:\path','\\server\share','-a','a.','a b','NUL','com1', ...
        'LPT9','a:ads',sprintf('a\n'),repmat('z',1,41),42,["a","b"],string(missing)};
    for k=1:numel(invalid)
        cfg=start;
        cfg.experimentName=invalid{k};
        assert_rejected(@()experiment.configuration(cfg));
    end
    missingName=rmfield(start,'experimentName');
    assert_rejected(@()experiment.configuration(missingName));

    root=tempname;
    start.storage.resultRoot=root;
    assert_rejected(@()run_experiment(rmfield(start,'experimentName')));
    start.experimentName="";
    assert_rejected(@()run_experiment(start));
    assert(~isfolder(root));
end

function cfg=missingNameFor(cfg)
    cfg=rmfield(cfg,'experimentName');
end

function assert_rejected(action)
    try
        action();
    catch err
        assert(strcmp(err.identifier,'experiment:Name'),'%s',err.message);
        return
    end
    error('experiment:NameTest','Expected experiment:Name');
end
