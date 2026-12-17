function indices=directions(c,s)
    ny=2+c.p*(1+strcmp(s.kind,'DYNAMIC'));
    indices=[1,2,2+c.m.inputIndex(1),2+c.n+1,2+c.p];
    if strcmp(s.kind,'DYNAMIC')
        indices=[indices,3+c.p,ny];
    end
    indices=unique([indices,ny+c.is(1),ny+c.ig(1),ny+c.ih(end),ny+c.w+c.m.inputIndex(1),ny+c.w+c.p],'stable');
end
