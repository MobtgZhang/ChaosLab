function handle = plot_phase_space(points,target,components,style)
  if nargin < 2, target = axes('parent',figure('color','w')); end
  if nargin < 3, components = [1,2]; end
  if nargin < 4, style = '.'; end
  validateattributes(components,{'numeric'},{'vector','numel',2,'integer','positive','<=',size(points,2)});
  handle = plot(target,points(:,components(1)),points(:,components(2)),style,'markersize',3);
  if ~strcmp(get(handle,'linestyle'),'none'), set(handle,'linewidth',1.3); end
  xlabel(target,sprintf('State %d',components(1)));
  ylabel(target,sprintf('State %d',components(2)));
  grid(target,'on');
end
