function check_options(o)
    for key={'AlphaABounds','AlphaDBounds','AlphaDCBounds'}
        validateattributes(o.(key{1}),{'double'},{'row','numel',2,'real','finite','positive','increasing'});
    end
    for key={'GridSize','CheckGridSize','Starts','MaxEvaluations'}
        validateattributes(o.(key{1}),{'double'},{'scalar','integer','>=',1,'finite'});
    end
    assert(min(o.GridSize,o.CheckGridSize)>=3,'compDesign:Grid','Each grid must have at least three points per axis');
    validateattributes(o.ReferencePoints,{'double'},{'2d','ncols',3,'real','finite','positive'});
    assert(o.MaxEvaluations>=o.GridSize^3+o.CheckGridSize^3+size(o.ReferencePoints,1)+3,'compDesign:Budget','Budget is too small');
    validateattributes(o.LogTolerance,{'double'},{'scalar','real','finite','positive'});
end
