function yes=is_interruption(err)
    yes=ismember(err.identifier,{'MATLAB:OperationTerminatedByUser','MATLAB:ExecutionInterrupted','MATLAB:OperationCanceled'});
end
