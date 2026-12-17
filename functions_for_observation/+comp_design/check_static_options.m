function check_static_options(o)
    validateattributes(o.AlphaDBounds,{'double'},{'row','numel',2,'real','finite','positive','increasing'});
    for field={'GridSize','CheckGridSize'}
        validateattributes(o.(field{1}),{'double'},{'scalar','integer','>=',3,'finite'});
    end
    validateattributes(o.LogTolerance,{'double'},{'scalar','real','finite','positive'});
    validateattributes(o.MaxEvaluations,{'double'},{'scalar','integer','>=',3,'finite'});
end
