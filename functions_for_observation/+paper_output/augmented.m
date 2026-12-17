function T=augmented(t,isLead)
    chi=zeros(0);
    if isLead
        chi=t.p; % The componentwise realization has chi in direction units.
    end
    T=blkdiag(t.x,t.p,chi,t.w,t.p);
end
