function result = feigenbaum(levels)
  if nargin < 1, levels = 8; end
  validateattributes(levels,{'numeric'},{'scalar','integer','>=',3,'<=',11});
  superstable = zeros(levels,1);
  superstable(1) = fzero(@(r) residual(r,1),[1,3]);
  for level = 2:levels
    period = 2^(level-1);
    if level==2, grid = linspace(3,3.5,64);
    else
      gap = superstable(level-1)-superstable(level-2);
      grid = superstable(level-1)+gap*linspace(0.05,0.45,64);
    end
    left = residual(grid(1),period);
    found = false;
    for index = 2:numel(grid)
      right = residual(grid(index),period);
      if left*right <= 0
        root = fzero(@(r) residual(r,period),grid(index-1:index));
        if abs(residual(root,period/2))>1e-8
          superstable(level) = root;
          found = true;
          break;
        end
      end
      left = right;
    end
    if ~found, error('ChaosLab:Feigenbaum','Could not isolate a primitive superstable orbit.'); end
  end
  critical = zeros(levels-1,1);
  for level = 1:levels-1
    period = 2^(level-1);
    limits = superstable(level:level+1);
    critical(level) = fzero(@(r) multiplier_condition(r,period),limits);
  end
  result = struct('periods',2.^(0:levels-1)','superstable',superstable, ...
                  'ratios',ratios(superstable),'critical',critical,'critical_ratios',ratios(critical));
end

function value = residual(parameter,period)
  [ending,~] = cycle(0.5,parameter,period);
  value = ending-0.5;
end

function value = multiplier_condition(parameter,period)
  state = 0.5;
  for iteration = 1:25
    [ending,multiplier] = cycle(state,parameter,period);
    if abs(ending-state)<5e-14
      if period>1
        [half,~] = cycle(state,parameter,period/2);
        if abs(half-state)<1e-8, error('ChaosLab:Feigenbaum','Multiplier landed on lower-period orbit.'); end
      end
      value = multiplier+1;
      return;
    end
    state = state-(ending-state)/(multiplier-1);
  end
  error('ChaosLab:Feigenbaum','Periodic orbit Newton solve did not converge.');
end

function [state,multiplier] = cycle(state,parameter,period)
  multiplier = 1;
  for iteration = 1:period
    multiplier = multiplier*parameter*(1-2*state);
    state = parameter*state*(1-state);
  end
end

function result = ratios(parameters)
  gaps = diff(parameters);
  result = gaps(1:end-1)./gaps(2:end);
end
