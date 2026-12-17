function summary=validate_packaging(sourceRun,candidate)
% Independent packaging audit. No writes to original data.
manifest=jsondecode(fileread(fullfile(candidate,'reference','provenance','data_manifest.json')));
numericLeaves=0; badPaths={};
for k=1:numel(manifest)
 name=manifest(k).path;
 if endsWith(name,'.mat')
  original=load(fullfile(sourceRun,name)); packaged=load(fullfile(candidate,'reference','paper_run',name));
  compare(original,packaged,name);
 elseif endsWith(name,'.json')
  compare(jsondecode(fileread(fullfile(sourceRun,name))),jsondecode(fileread(fullfile(candidate,'reference','paper_run',name))),name);
 end
end
assert(isempty(badPaths),'release:Metadata','Absolute paths remain');
figs=dir(fullfile(sourceRun,'fig_for_paper_large','*.fig'));

assert(numel(figs)==8,'release:Figures','Expected eight original paper figures');
for k=1:numel(figs)
    figureName=figs(k).name;
    original=openfig(fullfile(figs(k).folder,figureName),'invisible');
    closeOriginal=onCleanup(@()close(original));
    regenerated=openfig(fullfile(candidate,'outputs','paper_figures',figureName),'invisible');
    closeRegenerated=onCleanup(@()close(regenerated));
    a=findobj(original,'Type','axes');
    b=findobj(regenerated,'Type','axes');
    assert(isscalar(a)&&isscalar(b),'release:Axes','Expected one data axes: %s',figureName);
    % Compare axis meaning and displayed data ranges. Geometry is not assessed.
    for field={'XScale','YScale','XDir','YDir','XLim','YLim'}
        name=field{1};
        assert(isequal(a.(name),b.(name)),'release:AxisMeaning','Axis mismatch: %s %s',figureName,name);
    end
    for field={'XLabel','YLabel'}
        name=field{1};
        assert(isequal(a.(name).String,b.(name).String), ...
            'release:Label','Axis quantity or units differ: %s %s',figureName,name);
    end
    assert(isequaln(series(a.Children),series(b.Children)), ...
        'release:Graphics','Plotted data or constraint values differ: %s',figureName);
    aLegend=findobj(original,'Type','legend');
    bLegend=findobj(regenerated,'Type','legend');
    assert(numel(aLegend)==numel(bLegend),'release:Legend','Legend count differs: %s',figureName);
    if ~isempty(aLegend)
        assert(isequal(string(aLegend.String(:)),string(bLegend.String(:))) && ...
            isequaln(series(aLegend.PlotChildren),series(bLegend.PlotChildren)), ...
            'release:Legend','Legend labels or bound graphics differ: %s',figureName);
    end
    clear closeOriginal closeRegenerated
end
summary=struct('numericLeavesEqual',numericLeaves,'absolutePathsRemaining',numel(badPaths), ...
    'scientificFiguresPassed',numel(figs),'decorativeLayoutAssessed',false);
disp(summary);

 function items=series(handles)
    items=cell(numel(handles),1);
    for i=1:numel(handles)
        item=handles(i);
        switch item.Type
            case 'line'
                items{i}={item.Type,item.DisplayName,item.XData,item.YData};
            case 'constantline'
                items{i}={item.Type,item.DisplayName,item.InterceptAxis,item.Value};
            otherwise
                error('release:Graphics','Unexpected graphics object %s',item.Type);
        end
    end
 end
 function compare(a,b,key)
  assert(strcmp(class(a),class(b)),'release:Shape','Class differs');
  if ~ischar(a), assert(isequal(size(a),size(b)),'release:Shape','Shape differs'); end
  if isstruct(a)
   fields=fieldnames(a); assert(isequal(fields,fieldnames(b)));
   for n=1:numel(a), for j=1:numel(fields), f=fields{j}; compare(a(n).(f),b(n).(f),[key '.' f]); end; end
  elseif iscell(a)
   for n=1:numel(a), compare(a{n},b{n},key); end
  elseif istable(a)
   assert(isequal(a.Properties.VariableNames,b.Properties.VariableNames));
   for j=1:width(a), f=a.Properties.VariableNames{j}; compare(a.(f),b.(f),[key '.' f]); end
  elseif isnumeric(a)||islogical(a)
   assert(isequaln(a,b),'release:Numeric','Numeric data changed: %s',key); numericLeaves=numericLeaves+1;
  elseif ischar(a)||isstring(a)
   % Redaction changes string length, so compare only content policy below.
   if ischar(b), text=string(b); else, text=b(:); end
   text(ismissing(text))=[];
   if ~isempty(regexp(char(join(text,newline)),'[A-Za-z]:[\\/]|\\\\[A-Za-z]','once')), badPaths{end+1}=key; end
   if ~isequaln(a,b), assert(any(startsWith(text,{'<SOURCE_PACKAGE>/','<LOCAL_PATH>/'})),'release:Text','Unexpected string change: %s',key); end
  else
   assert(isequaln(a,b),'release:Type','Unrecognized changed value');
  end
 end
end
