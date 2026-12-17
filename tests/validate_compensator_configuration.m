function checks=validate_compensator_configuration
    cleanup=paper_demonstration_proof.environment; %#ok<NASGU>
    cfg=configuration;
    item=cfg.compensators(1);

    accepted={'NONE','COMP','LEAD','A','a_B-01'};
    for k=1:numel(accepted)
        item.name=accepted{k};
        cfg.compensators(k)=item;
    end

    [flat,public]=experiment.configuration(cfg);
    assert(isequal({public.compensators.name},accepted)&&~isfield(flat,'compensators'));
    assert(all(strcmp({public.compensators.kind},'STATIC')));

    bad={'','../x','NUL','CoM1','a_b-01','no space','a/b'};
    for k=1:numel(bad)
        invalid=cfg;
        invalid.compensators(1).name=bad{k};
        assert_rejected(invalid);
    end

    invalid=cfg;
    invalid.compensators(1).mode='AUTO';
    assert_rejected(invalid);
    invalid=cfg;
    invalid.compensators(1).alpha.alphaD=Inf;
    assert_rejected(invalid);
    invalid=cfg;
    invalid.compensators(1).kind='DYNAMIC';
    assert_rejected(invalid);

    checks=struct('accepted',{accepted},'invalidRejected',numel(bad)+3);
end

function assert_rejected(cfg)
    try
        experiment.configuration(cfg);
    catch err
        assert(~isempty(err.identifier));
        return;
    end
    error('paperTest:ExpectedError','Invalid compensator accepted');
end
