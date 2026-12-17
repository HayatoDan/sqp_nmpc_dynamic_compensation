function value=io_log(action,entry)
    %IO_LOG Auditable package-data access records,not an OS-level file monitor.
    persistent rows
    if isempty(rows)
        rows={};
    end
    switch action
    case 'reset'
        rows={};
    case 'append'
        rows{end+1}=entry;
    case 'get'
    otherwise
        error('portable:IO','Unknown I/O log action');
    end
    value=rows;
end
