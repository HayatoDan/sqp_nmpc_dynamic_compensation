function o=analysis_options(defaults,overrides)
    o=experiment.merge_options(defaults,overrides);
    for name={'LinearComparisonSeconds','SettlingStateNorm','PeakFloorRad','MaxPeriodCV', ...
            'MaxLogRMS','MaxFrequencyCrossError','MaxRateCrossError'}
        validateattributes(o.(name{1}),{'double'},{'scalar','real','finite','positive'});
    end
    validateattributes(o.FitStart,{'double'},{'scalar','real','finite','nonnegative'});
    validateattributes(o.MinPeaks,{'double'},{'scalar','integer','>=',3,'finite'});
end
