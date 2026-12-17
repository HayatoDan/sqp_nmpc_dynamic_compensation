function result=validate_map(c,s,J,Jr)
    matrix=norm(J-Jr,'fro')/max(1,norm(Jr,'fro'));
    indices=nmpc.directions(c,s);
    probes={};
    worst=0;
    for width=[3e-6,1e-6]
        for index=indices
            v=zeros(size(J,1),1);
            v(index)=1;
            [plus,ip]=nmpc.map(width*v,c,s,'primary');
            [minus,im]=nmpc.map(-width*v,c,s,'primary');
            fd=norm((plus-minus)/(2*width)-Jr*v)/max(1,norm(Jr*v));
            worst=max(worst,fd);
            probes{end+1}=struct('index',index,'width',width,'error',fd,'plus',plus,'minus',minus,'projectionMinimum',min(ip.projectionMinimum,im.projectionMinimum),'referenceMinimum',min(ip.referenceMargin,im.referenceMargin)); %#ok<AGROW>
        end
    end
    result=struct('matrixError',matrix,'wholeMapError',worst,'passed',matrix<=1e-9&&worst<=2e-5,'probes',{probes});
end
