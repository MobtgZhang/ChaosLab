function result = burning_ship(bounds,resolution,max_iter,options)
  if nargin < 1, bounds = [-2.2,1.5,-2,0.5]; end
  if nargin < 2, resolution = 512; end
  if nargin < 3, max_iter = 150; end
  if nargin < 4, options = struct(); end
  options.kind = 'burning_ship';
  result = mandelbrot(bounds,resolution,max_iter,options);
end
