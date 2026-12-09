function points = ifs(matrices,offsets,weights,count,seed,burn_in)
  if nargin < 5, seed = 0; end
  if nargin < 6, burn_in = 32; end
  validateattributes(matrices,{'numeric'},{'real','finite','nonempty'});
  validateattributes(offsets,{'numeric'},{'2d','real','finite','nonempty'});
  validateattributes(weights,{'numeric'},{'vector','real','finite','nonnegative','nonempty'});
  validateattributes(count,{'numeric'},{'scalar','integer','positive','<=',1e6});
  validateattributes(burn_in,{'numeric'},{'scalar','integer','nonnegative','<=',1e6});
  validateattributes(seed,{'numeric'},{'scalar','integer','>=',0,'<',2^32});
  dimension = size(matrices,1);
  transforms = size(matrices,3);
  if ndims(matrices)>3 || size(matrices,2)~=dimension || ~isequal(size(offsets),[dimension,transforms]) ...
      || numel(weights)~=transforms || sum(weights)<=0 || ~isfinite(sum(weights)) || dimension*count>1e7
    error('ChaosLab:IFS','Incompatible dimensions, probabilities or sample budget.');
  end
  keep = rng();
  restore = onCleanup(@() rng(keep));
  rng(seed,'twister');
  thresholds = cumsum(weights(:)/sum(weights));
  thresholds(end) = 1;
  draws = rand(count+burn_in,1);
  state = zeros(dimension,1);
  points = zeros(count,dimension);
  for index = 1:numel(draws)
    transform = find(draws(index)<thresholds,1);
    state = matrices(:,:,transform)*state+offsets(:,transform);
    if any(~isfinite(state)), error('ChaosLab:IFS','Nonfinite orbit.'); end
    if index>burn_in, points(index-burn_in,:) = state'; end
  end
end
