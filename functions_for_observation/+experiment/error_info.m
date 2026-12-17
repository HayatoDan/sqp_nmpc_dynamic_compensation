function data=error_info(err)
    data=struct('identifier',err.identifier,'message',err.message,'stack',err.stack);
end
