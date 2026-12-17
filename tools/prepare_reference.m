function prepare_reference(sourceRun,destination)
% Packaging only. Original files are never written. All numeric values retained.
names={'context.mat','linear_analysis.mat','result.mat','configuration.mat', ...
 'resolved_configuration.mat','compensator_design.mat', ...
 'cases/NONE_P01.mat','cases/OPT_STATIC_P01.mat','cases/OPT_P01.mat','manifest.json','configuration_source.txt'};
records=struct('path',{},'originalSHA256',{},'packagedSHA256',{},'redactedFields',{});
for k=1:numel(names)
 src=fullfile(sourceRun,names{k}); dst=fullfile(destination,'reference','paper_run',names{k});
 changes={};
 if endsWith(src,'.mat')
  a=load(src); a=scrub(a,''); save(dst,'-struct','a','-v7');
 elseif endsWith(src,'.json')
  a=jsondecode(fileread(src)); a=scrub(a,''); fid=fopen(dst,'w'); fprintf(fid,'%s',jsonencode(a)); fclose(fid);
 else
  text=fileread(src); assert(isempty(regexp(text,'[A-Za-z]:[\\/]','once')),'Unexpected path in source snapshot');
  copyfile(src,dst);
 end
 records(end+1)=struct('path',names{k},'originalSHA256',digest(src),'packagedSHA256',digest(dst),'redactedFields',{changes}); %#ok<AGROW>
end
fid=fopen(fullfile(destination,'reference','provenance','data_manifest.json'),'w'); fprintf(fid,'%s',jsonencode(records)); fclose(fid);
 % Preserve historical manual legend placement without bundling FIG objects.
 figs=dir(fullfile(sourceRun,'fig_for_paper_large','*.fig'));
 layout=struct('file',{},'location',{},'position',{},'units',{});
 for fi=1:numel(figs)
  fig=openfig(fullfile(figs(fi).folder,figs(fi).name),'invisible'); lg=findobj(fig,'Type','legend');
  if isempty(lg), loc=''; pos=[]; un=''; else, loc=lg.Location; pos=lg.Position; un=lg.Units; end
  [~,name]=fileparts(figs(fi).name); layout(end+1)=struct('file',name,'location',loc,'position',pos,'units',un); close(fig);
 end
 save(fullfile(destination,'reference','provenance','paper_figure_layout.mat'),'layout','-v7');
 function v=scrub(v,key)
  if isstruct(v)
   fields=fieldnames(v); for n=1:numel(v), for j=1:numel(fields), f=fields{j}; v(n).(f)=scrub(v(n).(f),[key '.' f]); end; end
  elseif iscell(v)
   for n=1:numel(v), v{n}=scrub(v{n},[key '{' num2str(n) '}']); end
  elseif istable(v)
   for j=1:width(v), f=v.Properties.VariableNames{j}; v.(f)=scrub(v.(f),[key '.' f]); end
  elseif isstring(v)
   for n=1:numel(v), if ~ismissing(v(n)), v(n)=string(scrub(char(v(n)),key)); end; end
  elseif ischar(v)&&isrow(v)&&~isempty(regexp(v,'^[A-Za-z]:[\\/]|^\\\\','once'))
   marker=regexp(v,'[\\/]experiments[\\/]paper_demonstration[\\/]','end','once');
   if ~isempty(marker), v=['<SOURCE_PACKAGE>/' strrep(v(marker+1:end),'\','/')]; else, [~,base,ext]=fileparts(v); v=['<LOCAL_PATH>/' base ext]; end
   changes{end+1}=key;
  end
 end
end
function h=digest(file)
fid=fopen(file,'rb'); clean=onCleanup(@()fclose(fid)); b=fread(fid,Inf,'*uint8');
md=java.security.MessageDigest.getInstance('SHA-256'); md.update(b);
h=lower(reshape(dec2hex(typecast(md.digest(),'uint8'),2).',1,[]));
end
