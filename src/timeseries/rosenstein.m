function result = rosenstein(points,dt,theiler,horizon,fit_steps)
  validateattributes(points,{'numeric'},{'2d','real','finite','nonempty'});
  validateattributes(dt,{'numeric'},{'scalar','real','finite','positive'});
  validateattributes(theiler,{'numeric'},{'scalar','integer','nonnegative','finite'});
  validateattributes(horizon,{'numeric'},{'scalar','integer','positive','<',size(points,1)});
  validateattributes(fit_steps,{'numeric'},{'vector','integer','nonnegative','<=',horizon});
  count = size(points,1)-horizon;
  if count>6000 || numel(unique(fit_steps))<2 || count<=theiler+1
    error('ChaosLab:Rosenstein','Use a bounded search, eligible neighbors and two or more fit steps.');
  end
  base = points(1:count,:);
  indices = (1:count)';
  neighbors = zeros(count,1);
  for index = 1:count
    distances = sum((base-base(index,:)).^2,2);
    distances(abs(indices-index)<=theiler | distances==0) = Inf;
    [distance,neighbor] = min(distances);
    if isfinite(distance), neighbors(index) = neighbor; end
  end
  present = neighbors>0;
  origins = indices(present);
  partners = neighbors(present);
  growth = NaN(horizon+1,1);
  counts = zeros(horizon+1,1);
  for step = 0:horizon
    distance = sqrt(sum((points(origins+step,:)-points(partners+step,:)).^2,2));
    valid = distance>0 & isfinite(distance);
    counts(step+1) = sum(valid);
    if any(valid), growth(step+1) = mean(log(distance(valid))); end
  end
  time = (0:horizon)'*dt;
  indices = fit_steps+1;
  fit = [NaN,NaN];
  status = 'insufficient_pairs';
  if all(isfinite(growth(indices))) && all(counts(indices)>=2)
    fit = polyfit(time(indices),growth(indices),1);
    status = 'success';
  end
  result = struct('values',fit(1),'history',[time,growth],'status',status,'units','per time unit', ...
                  'diagnostics',struct('fit_steps',fit_steps,'coefficients',fit,'counts',counts,'theiler',theiler));
end
