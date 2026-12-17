function data=load_mat(file)
    file=portable.guard(file,'load-mat');
    data=load(file,'-mat');
end
