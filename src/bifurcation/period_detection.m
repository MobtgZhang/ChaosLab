function period = period_detection(states,max_period,tolerance)
  if nargin < 2, max_period = 64; end
  if nargin < 3, tolerance = 1e-6; end
  validateattributes(max_period,{'numeric'},{'scalar','integer','positive','finite'});
  validateattributes(tolerance,{'numeric'},{'scalar','real','positive','finite'});
  period = NaN;
  for candidate = 1:min(max_period,floor(size(states,1)/4))
    recent = states(end-4*candidate+1:end,:);
    if all(all(abs(recent(candidate+1:end,:)-recent(1:end-candidate,:)) <= tolerance))
      period = candidate;
      return;
    end
  end
end
