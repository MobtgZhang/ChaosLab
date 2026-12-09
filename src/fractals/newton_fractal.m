function result = newton_fractal(bounds,resolution,max_iter,tolerance)
  if nargin < 1, bounds = [-2,2,-2,2]; end
  if nargin < 2, resolution = 512; end
  if nargin < 3, max_iter = 50; end
  if nargin < 4, tolerance = 1e-8; end
  validateattributes(bounds,{'numeric'},{'vector','numel',4,'real','finite'});
  validateattributes(resolution,{'numeric'},{'scalar','integer','>=',2,'<=',2048});
  validateattributes(max_iter,{'numeric'},{'scalar','integer','positive','<=',1000});
  validateattributes(tolerance,{'numeric'},{'scalar','positive','real','<',0.5});
  if bounds(1)>=bounds(2) || bounds(3)>=bounds(4), error('ChaosLab:Fractal','Invalid bounds.'); end
  xx = linspace(bounds(1),bounds(2),resolution);
  yy = linspace(bounds(3),bounds(4),resolution);
  roots = exp(2i*pi*(0:2)/3);
  labels = zeros(resolution,resolution,'uint8');
  counts = zeros(resolution,resolution,'uint16');
  for first = 1:64:resolution
    rows = first:min(first+63,resolution);
    state = xx+1i*yy(rows)';
    active = (1:numel(state))';
    state = state(:);
    tile = zeros(numel(state),1,'uint8');
    steps = zeros(numel(state),1,'uint16');
    for iteration = 0:max_iter
      for index = 1:numel(roots)
        found = abs(state-roots(index))<=tolerance;
        tile(active(found)) = index;
        steps(active(found)) = iteration;
      end
      singular = tile(active)==0 & abs(3*state.^2)<1e-14;
      tile(active(singular)) = 4;
      invalid = tile(active)==0 & ~isfinite(state);
      tile(active(invalid)) = 5;
      remaining = tile(active)==0;
      if ~any(remaining) || iteration==max_iter, break; end
      active = active(remaining);
      state = state(remaining);
      state = (2*state+1./state.^2)/3;
    end
    labels(rows,:) = reshape(tile,numel(rows),[]);
    counts(rows,:) = reshape(steps,numel(rows),[]);
  end
  result = struct('x',xx,'y',yy,'labels',labels,'iterations',counts,'roots',roots,'kind','newton');
end
