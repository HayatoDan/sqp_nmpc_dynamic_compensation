function [v,residual,condition,issue]=score(A)
    % Common numerical screening for both AUTO objectives.
    v=NaN;
    issue="";
    assert(all(isfinite(A),'all'),'compDesign:NonfiniteMap','Nonfinite map');
    [V,D,W]=eig(A,'vector');
    assert(all(isfinite(D)),'compDesign:NonfiniteSpectrum','Nonfinite eigensolution');
    r=max(abs(D));
    active=find(abs(D)>=r-1e-9);
    B=V(:,active);
    residual=norm(A*B-B.*D(active).','fro')/max(1,norm(A,'fro')*norm(B,'fro'));
    conditioning=1./abs(sum(conj(W(:,active)).*B,1));
    condition=max(conditioning);
    errorScale=eps*norm(A,'fro')*max(conditioning);
    if residual>1e-10||~isfinite(errorScale)||errorScale>1e-6
        issue=sprintf('Unresolved numerical spectrum: residual %.3g, error scale %.3g',residual,errorScale);
    else
        v=r;
    end
end
