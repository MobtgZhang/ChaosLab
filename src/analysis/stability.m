function result = stability(model,state,parameters,tolerance)
  if ischar(model), model = model_registry(model); end
  if nargin < 3, parameters = model.params; end
  if nargin < 4, tolerance = 1e-8; end
  validateattributes(tolerance,{'numeric'},{'scalar','real','finite','nonnegative'});
  config = validate_config(model,struct('x0',state,'params',parameters));
  if strcmp(model.type,'continuous')
    if ~model.autonomous, error('ChaosLab:Stability','Use a stroboscopic map for forced systems.'); end
    eigenvalues = eig(model.jacobian(0,config.x0,config.params));
    margin = real(eigenvalues);
  else
    eigenvalues = eig(model.jacobian(config.x0,config.params));
    margin = abs(eigenvalues)-1;
  end
  if any(margin>tolerance), classification = 'unstable';
  elseif all(margin < -tolerance), classification = 'asymptotically_stable';
  else, classification = 'inconclusive'; end
  result = struct('eigenvalues',eigenvalues,'classification',classification,'margin',margin);
end
