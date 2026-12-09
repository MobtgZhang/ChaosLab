function result = correlation_dimension(points,radii,theiler,fit_indices)
  if nargin < 3, theiler = 0; end
  if nargin < 4, fit_indices = 1:numel(radii); end
  validateattributes(points,{'numeric'},{'2d','real','finite','nonempty'});
  validateattributes(radii,{'numeric'},{'vector','positive','real','finite','nonempty','<=',sqrt(realmax)});
  validateattributes(theiler,{'numeric'},{'scalar','integer','nonnegative','finite'});
  validateattributes(fit_indices,{'numeric'},{'vector','integer','positive','<=',numel(radii)});
  count = size(points,1);
  if count>10000 || theiler>=count-1, error('ChaosLab:Dimension','No admissible pairs or sample budget exceeded.'); end
  matches = zeros(numel(radii),1);
  pairs = 0;
  for index = 1:count-theiler-1
    differences = points(index+theiler+1:end,:)-points(index,:);
    distances = sum(differences.^2,2);
    for scale = 1:numel(radii), matches(scale) = matches(scale)+sum(distances<=radii(scale)^2); end
    pairs = pairs+numel(distances);
  end
  correlation = matches/pairs;
  fit = [NaN,NaN];
  status = 'insufficient_scaling_range';
  if numel(unique(radii(fit_indices)))>=2 && all(correlation(fit_indices)>0 & correlation(fit_indices)<1)
    fit = polyfit(log(radii(fit_indices)),log(correlation(fit_indices)),1);
    status = 'success';
  end
  result = struct('values',fit(1),'history',[radii(:),correlation], ...
                  'diagnostics',struct('pairs',pairs,'theiler',theiler,'coefficients',fit,'fit_indices',fit_indices), ...
                  'units','dimensionless','status',status);
end
