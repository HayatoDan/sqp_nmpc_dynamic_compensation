function release_output_guard(folder)
% Refuse outputs that overlap immutable reference data (including ancestors).
root=fileparts(mfilename('fullpath'));
target=char(java.io.File(char(folder)).getCanonicalPath());
ref=char(java.io.File(fullfile(root,'reference')).getCanonicalPath());
if ispc, target=lower(target); ref=lower(ref); end
assert(~strcmp(target,ref)&&~startsWith(target,[ref filesep])&&~startsWith(ref,[target filesep]), ...
 'release:ReferenceWrite','Output must not overlap reference data');
end
