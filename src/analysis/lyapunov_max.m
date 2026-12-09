function result = lyapunov_max(model,config)
  if nargin < 2, config = struct(); end
  result = lyapunov_spectrum(model,config,1);
end
