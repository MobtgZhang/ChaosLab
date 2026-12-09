function handle = plot_bifurcation(scan,target,component)
  if nargin < 2, target = axes('parent',figure('color','w')); end
  if nargin < 3, component = 1; end
  parameter = repmat(scan.parameters(:)',size(scan.states,1),1);
  points = scan.states(:,:,component);
  handle = plot(target,parameter(:),points(:),'.','markersize',1);
  xlabel(target,'Parameter'); ylabel(target,'Retained state');
  title(target,'Bifurcation diagram');
end
