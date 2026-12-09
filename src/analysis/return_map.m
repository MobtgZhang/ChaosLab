function pairs = return_map(section,component,lag)
  if nargin < 2, component = 1; end
  if nargin < 3, lag = 1; end
  validateattributes(lag,{'numeric'},{'scalar','integer','positive','finite'});
  if isstruct(section), points = section.states; else, points = section; end
  validateattributes(component,{'numeric'},{'scalar','integer','positive','<=',size(points,2)});
  values = points(:,component);
  if numel(values)<=lag, pairs = zeros(0,2);
  else, pairs = [values(1:end-lag),values(1+lag:end)]; end
end
