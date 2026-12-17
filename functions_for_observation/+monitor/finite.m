function finite(x,name)
    assert(isreal(x)&&all(isfinite(x),'all'),'monitor:Nonfinite','Nonfinite or complex %s',name);
end
