function result = false_nearest_neighbors(series,delay,max_dimension,theiler,ratio_threshold,absolute_threshold)
  if nargin < 4, theiler = delay; end
  if nargin < 5, ratio_threshold = 10; end
  if nargin < 6, absolute_threshold = 2; end
  validateattributes(max_dimension,{'numeric'},{'scalar','integer','positive','<=',20});
  validateattributes(theiler,{'numeric'},{'scalar','integer','nonnegative','finite'});
  validateattributes(ratio_threshold,{'numeric'},{'scalar','real','finite','positive'});
  validateattributes(absolute_threshold,{'numeric'},{'scalar','real','finite','positive'});
  if numel(series)>6000, error('ChaosLab:FNN','Subsample explicitly before quadratic neighbor search.'); end
  scale = std(series);
  fractions = NaN(max_dimension,1);
  counts = zeros(max_dimension,1);
  usable = delay_embedding(series,delay,max_dimension+1);
  count = size(usable,1);
  indices = (1:count)';
  for dimension = 1:max_dimension
    points = usable(:,1:dimension);
    extension = usable(:,dimension+1);
    failures = 0;
    for index = 1:count
      distances = sum((points-points(index,:)).^2,2);
      distances(abs(indices-index)<=theiler) = Inf;
      [squared,neighbor] = min(distances);
      if ~isfinite(squared), continue; end
      extra = abs(extension(index)-extension(neighbor));
      failures = failures+(extra>ratio_threshold*sqrt(squared) || hypot(sqrt(squared),extra)>absolute_threshold*scale);
      counts(dimension) = counts(dimension)+1;
    end
    if counts(dimension)>0, fractions(dimension) = failures/counts(dimension); end
  end
  result = struct('dimensions',(1:max_dimension)','values',fractions,'comparisons',counts,'theiler',theiler);
end
