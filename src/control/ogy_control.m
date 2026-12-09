function result = ogy_control(model,config,target,index,radius,max_change,closed_multiplier)
  if ischar(model), model = model_registry(model); end
  if nargin < 7, closed_multiplier = 0; end
  if ~strcmp(model.type,'discrete') || model.dimension~=1
    error('ChaosLab:OGY','This OGY controller is for scalar maps and fixed points.');
  end
  config = validate_config(model,config);
  validateattributes(target,{'numeric'},{'scalar','real','finite'});
  validateattributes(index,{'numeric'},{'scalar','integer','positive','<=',numel(model.params)});
  validateattributes(radius,{'numeric'},{'scalar','real','finite','positive'});
  validateattributes(max_change,{'numeric'},{'scalar','real','finite','positive'});
  validateattributes(closed_multiplier,{'numeric'},{'scalar','real','>',-1,'<',1});
  parameters = config.params;
  if ~model.valid_state(target) || abs(model.map(target,parameters)-target)>1e-8
    error('ChaosLab:OGY','The target must be a fixed point at the nominal parameters.');
  end
  multiplier = model.jacobian(target,parameters);
  sensitivity = numerical_jacobian(@(p) model.map(target,p),parameters);
  if ~isfinite(multiplier) || ~isfinite(sensitivity(index)) || abs(sensitivity(index))<sqrt(eps)
    error('ChaosLab:OGY','No finite, effective linear control channel.');
  end
  gain = (closed_multiplier-multiplier)/sensitivity(index);
  input = zeros(config.n_iter,1);
  step = 0;
  [time,states,stats] = iterate_map(@controlled,config.x0,config.n_iter);
  result = struct('time',time,'states',states,'input',input(1:stats.accepted), ...
                  'target',target,'gain',gain,'status',stats.status);

  function next = controlled(state)
    step = step+1;
    current = parameters;
    if abs(state-target)<=radius
      change = max(-max_change,min(max_change,gain*(state-target)));
      current(index) = current(index)+change;
      if model.valid(current), input(step) = change; else, current = parameters; end
    end
    next = model.map(state,current);
  end
end
