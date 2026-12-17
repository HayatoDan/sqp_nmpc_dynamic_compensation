function alpha=alpha_realization(theta)
    % theta contains the positive physical gains [alphaA, alphaD, alphaDC].
    alphaA=theta(1);
    alphaD=theta(2);
    alphaDC=theta(3);
    alpha=[alphaA,1,alphaA*(alphaDC-alphaD),alphaD];
end
