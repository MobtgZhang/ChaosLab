function points = delay_embedding(series,delay,dimension)
  validateattributes(series,{'numeric'},{'vector','real','finite','nonempty'});
  validateattributes(delay,{'numeric'},{'scalar','integer','positive','finite'});
  validateattributes(dimension,{'numeric'},{'scalar','integer','positive','finite'});
  count = numel(series)-(dimension-1)*delay;
  if count<=0 || count*dimension>1e7, error('ChaosLab:Embedding','Invalid delay, dimension, or sample budget.'); end
  series = double(series(:));
  indices = (1:count)'+(0:dimension-1)*delay;
  points = reshape(series(indices),count,dimension);
end
