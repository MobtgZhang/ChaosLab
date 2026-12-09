function result = box_dimension(points,scales,fit_indices)
  validateattributes(points,{'numeric'},{'2d','real','finite','nonempty'});
  validateattributes(scales,{'numeric'},{'vector','positive','finite','real','nonempty'});
  if nargin < 3, fit_indices = 1:numel(scales); end
  validateattributes(fit_indices,{'numeric'},{'vector','integer','positive','<=',numel(scales)});
  if numel(unique(scales(fit_indices)))<2, error('ChaosLab:Dimension','Choose at least two distinct fit scales.'); end
  counts = zeros(numel(scales),1);
  points = points-min(points,[],1);
  for index = 1:numel(scales), counts(index) = size(unique(floor(points/scales(index)),'rows'),1); end
  horizontal = -log(scales(:));
  fit = polyfit(horizontal(fit_indices),log(counts(fit_indices)),1);
  result = struct('values',fit(1),'history',[scales(:),counts], ...
                  'diagnostics',struct('coefficients',fit,'fit_indices',fit_indices),'units','dimensionless','status','success');
end
