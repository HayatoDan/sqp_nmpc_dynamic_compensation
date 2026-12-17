function o=observation_options
    % Continue calculable observations; the initial previously held direction is zero.
    o=struct('Policy','record-and-continue','InitialHeld',[]);
end
