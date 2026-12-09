function result = mutual_information(series,max_lag,bins)
  if nargin < 3, bins = 16; end
  validateattributes(series,{'numeric'},{'vector','real','finite','nonempty'});
  validateattributes(max_lag,{'numeric'},{'scalar','integer','positive','<=',numel(series)-2});
  validateattributes(bins,{'numeric'},{'scalar','integer','>=',2,'<=',512});
  series = double(series(:));
  span = max(series)-min(series);
  indices = ones(size(series));
  if span>0, indices = min(bins,1+floor(bins*(series-min(series))/span)); end
  information = zeros(max_lag,1);
  for lag = 1:max_lag
    joint = accumarray([indices(1:end-lag),indices(1+lag:end)],1,[bins,bins])/(numel(series)-lag);
    independent = sum(joint,2)*sum(joint,1);
    take = joint>0;
    information(lag) = sum(joint(take).*log(joint(take)./independent(take)));
  end
  minimum = find(information(2:end-1)<information(1:end-2) & information(2:end-1)<=information(3:end),1)+1;
  if isempty(minimum), minimum = NaN; end
  result = struct('lags',(1:max_lag)','values',information,'first_minimum',minimum,'units','nats');
end
