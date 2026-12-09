function result = equilibrium(model,guess,parameters,tolerance)
  if ischar(model), model = model_registry(model); end
  if nargin < 2, guess = model.x0; end
  if nargin < 3, parameters = model.params; end
  if nargin < 4, tolerance = 1e-10; end
  validateattributes(tolerance,{'numeric'},{'scalar','real','finite','positive'});
  config = validate_config(model,struct('x0',guess,'params',parameters));
  state = config.x0;
  if strcmp(model.type,'continuous')
    if ~model.autonomous, error('ChaosLab:Equilibrium','Equilibria require an autonomous flow.'); end
    fun = @(x) model.f(0,x,parameters);
    jacobian = @(x) model.jacobian(0,x,parameters);
  else
    fun = @(x) model.map(x,parameters)-x;
    jacobian = @(x) model.jacobian(x,parameters)-eye(model.dimension);
  end
  status = 'nonconverged';
  for iteration = 0:40
    value = norm(fun(state),inf);
    if value <= tolerance, status = 'success'; break; end
    if ~isfinite(value) || iteration==40, break; end
    matrix = jacobian(state);
    if any(~isfinite(matrix(:))) || rcond(matrix)<=eps, break; end
    delta = matrix\fun(state);
    for damping = 2.^-(0:12)
      candidate = state-damping*delta;
      if model.valid_state(candidate) && norm(fun(candidate),inf)<value, break; end
    end
    if ~model.valid_state(candidate) || ~(norm(fun(candidate),inf)<value), break; end
    state = candidate;
  end
  result = struct('state',state,'residual',value,'iterations',iteration,'status',status);
  if strcmp(status,'success'), result.stability = stability(model,state,parameters); end
end
