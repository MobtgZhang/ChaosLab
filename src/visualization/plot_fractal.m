function handle = plot_fractal(fractal,target)
  if nargin < 2, target = axes('parent',figure('color','w')); end
  if isfield(fractal,'labels'), pixels = fractal.labels;
  elseif isfield(fractal,'smooth') && ~isempty(fractal.smooth), pixels = fractal.smooth;
  else, pixels = fractal.iterations; end
  handle = imagesc(target,fractal.x,fractal.y,pixels);
  axis(target,'image','xy');
  colormap(target,viridis(256));
  colorbar(target);
  xlabel(target,'Real'); ylabel(target,'Imaginary');
  title(target,upper(strrep(fractal.kind,'_',' ')));
end
