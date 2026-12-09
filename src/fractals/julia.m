function result = julia(constant,bounds,resolution,max_iter,options)
  if nargin < 1, constant = -0.8+0.156i; end
  if nargin < 2, bounds = [-1.6,1.6,-1.6,1.6]; end
  if nargin < 3, resolution = 512; end
  if nargin < 4, max_iter = 150; end
  if nargin < 5, options = struct(); end
  validateattributes(constant,{'numeric'},{'scalar','finite'});
  options.kind = 'julia';
  options.constant = constant;
  result = mandelbrot(bounds,resolution,max_iter,options);
end
