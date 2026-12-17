function apply_paper_layout(fig,name)
% Positions extracted from original saved paper FIGs; numeric plot data untouched.
root=fileparts(mfilename('fullpath'));
a=load(fullfile(root,'reference','provenance','paper_figure_layout.mat'),'layout');
item=a.layout(strcmp({a.layout.file},name));
assert(isscalar(item),'release:Layout','Missing paper layout');
lg=findobj(fig,'Type','legend');
if ~isempty(lg)
 lg.Units=item.units;
 if strcmp(item.location,'none'), lg.Position=item.position; else, lg.Location=item.location; end
end
end
