function result = mandelbrot(bounds,resolution,max_iter,options)
  if nargin < 1, bounds = [-2.2,0.8,-1.4,1.4]; end
  if nargin < 2, resolution = 512; end
  if nargin < 3, max_iter = 150; end
  if nargin < 4, options = struct(); end
  if ~isfield(options,'kind'), options.kind = 'mandelbrot'; end
  if ~isfield(options,'method'), options.method = 'active'; end
  if ~isfield(options,'block_rows'), options.block_rows = 64; end
  if ~isfield(options,'smooth'), options.smooth = false; end
  validateattributes(bounds,{'numeric'},{'vector','numel',4,'real','finite'});
  validateattributes(resolution,{'numeric'},{'vector','integer','>=',2,'<=',8192});
  validateattributes(max_iter,{'numeric'},{'scalar','integer','positive','<=',65535});
  validateattributes(options.block_rows,{'numeric'},{'scalar','integer','positive','finite'});
  if isscalar(resolution), resolution = [resolution,resolution]; end
  if numel(resolution)~=2 || prod(resolution)>2^24 || bounds(1)>=bounds(2) || bounds(3)>=bounds(4)
    error('ChaosLab:Fractal','Invalid bounds or pixel budget exceeded.');
  end
  xx = linspace(bounds(1),bounds(2),resolution(1));
  yy = linspace(bounds(3),bounds(4),resolution(2));
  iterations = zeros(numel(yy),numel(xx),'uint16');
  smooth = [];
  if options.smooth, smooth = zeros(size(iterations),'single'); end
  radius = 2;
  if strcmp(options.kind,'julia'), radius = max(2,0.5+sqrt(0.25+abs(options.constant))); end
  start = tic();
  switch options.method
    case 'scalar', block = 1;
    case 'vectorized', block = numel(yy);
    case 'active', block = options.block_rows;
    otherwise, error('ChaosLab:Fractal','Unknown escape-time implementation.');
  end
  for first = 1:block:numel(yy)
    rows = first:min(numel(yy),first+block-1);
    pixels = xx+1i*yy(rows)';
    if strcmp(options.method,'scalar')
      for column = 1:numel(xx)
        [count,value] = render(pixels(column));
        iterations(first,column) = count;
        if options.smooth, smooth(first,column) = value; end
      end
    else
      [iterations(rows,:),value] = render(pixels);
      if options.smooth, smooth(rows,:) = value; end
    end
  end
  result = struct('x',xx,'y',yy,'iterations',iterations,'smooth',smooth,'runtime',toc(start), ...
                  'kind',options.kind,'max_iter',max_iter,'method',options.method);

  function [counts,colors] = render(pixels)
    initial = zeros(size(pixels));
    constant = pixels;
    if strcmp(options.kind,'julia'), initial = pixels; constant = repmat(options.constant,size(pixels)); end
    counts = zeros(size(pixels),'uint16');
    colors = [];
    if options.smooth, colors = zeros(size(pixels),'single'); end
    track = strcmp(options.method,'active');
    positions = (1:numel(pixels))';
    state = initial(:);
    forcing = constant(:);
    for iteration = 1:max_iter
      if strcmp(options.kind,'burning_ship'), state = abs(real(state))+1i*abs(imag(state)); end
      state = state.^2+forcing;
      escaped = abs(state)>radius;
      first_escape = escaped & counts(positions)==0;
      hit = positions(first_escape);
      counts(hit) = iteration;
      if options.smooth, colors(hit) = iteration+1-log2(log(abs(state(first_escape)))); end
      if track
        positions = positions(~escaped);
        state = state(~escaped);
        forcing = forcing(~escaped);
        if isempty(state), break; end
      else
        state(escaped) = 0;
        if all(counts(:)>0), break; end
      end
    end
  end
end
