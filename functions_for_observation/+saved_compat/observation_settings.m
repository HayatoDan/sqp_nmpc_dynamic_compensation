function common=observation_settings(spec)
    % Legacy static and dynamic outputs carried shared canonical coefficients.
    fields=intersect(fieldnames(spec),{'alpha','kind','design','pole','gain','beta','Tp','r','designs'});
    common=rmfield(spec,fields);
end
