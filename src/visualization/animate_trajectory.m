function handle = animate_trajectory(result,target,options)
  if nargin < 2, target = axes('parent',figure('color','w')); end
  if nargin < 3, options = struct(); end
  if ~isfield(options,'stride'), options.stride = max(1,ceil(numel(result.time)/100)); end
  if ~isfield(options,'delay'), options.delay = 0.025; end
  if ~isfield(options,'cancel'), options.cancel = @() false; end
  if ~isfield(options,'paused'), options.paused = @() false; end
  validateattributes(options.stride,{'numeric'},{'scalar','integer','positive','finite'});
  validateattributes(options.delay,{'numeric'},{'scalar','real','nonnegative','finite'});
  handle = plot_attractor(result,target);
  horizontal = get(handle,'xdata');
  if isempty(horizontal), return; end
  vertical = get(handle,'ydata');
  depth = get(handle,'zdata');
  axis(target,'manual');
  count = numel(horizontal);
  for last = unique([1:options.stride:count,count])
    while ishghandle(handle) && ~options.cancel() && options.paused(), pause(0.05); end
    if ~ishghandle(handle) || options.cancel(), break; end
    set(handle,'xdata',horizontal(1:last),'ydata',vertical(1:last));
    if ~isempty(depth), set(handle,'zdata',depth(1:last)); end
    drawnow();
    if isfield(options,'frame_dir')
      export_figure(ancestor(target,'figure'),fullfile(options.frame_dir,sprintf('frame-%06d.png',last)),100);
    end
    if options.delay>0, pause(options.delay); end
  end
  if ishghandle(target), axis(target,'auto'); end
end
