function save_mat(file,data)
    file=portable.guard(file,'save-mat');
    save(file,'-struct','data','-v7');
end
