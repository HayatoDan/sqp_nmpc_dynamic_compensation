function value=key(s)
    wire=[s.rhoADMM,s.admmIterations,s.tauS,s.alpha];
    prefix=['alpha-realization-v1|',s.kind,'|',nmpc.model_key(s),'|'];
    value=qp.hash_bytes([uint8(prefix),typecast(wire,'uint8')]);
end
