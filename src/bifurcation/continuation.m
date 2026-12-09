function result = continuation(model,config,index,values,period)
  if ischar(model), model = model_registry(model); end
  config = validate_config(model,config);
  if nargin < 5, period = 1; end
  validateattributes(index,{'numeric'},{'scalar','integer','positive','<=',numel(config.params)});
  validateattributes(values,{'numeric'},{'vector','nonempty','real','finite'});
  validateattributes(period,{'numeric'},{'scalar','integer','positive','finite','<=',4096});
  if strcmp(model.type,'continuous') && period~=1
    error('ChaosLab:Continuation','Continuous continuation supports equilibria, not periodic orbits.');
  end
  states = NaN(numel(values),model.dimension);
  multipliers = NaN(numel(values),model.dimension);
  status = repmat({'not_attempted'},1,numel(values));
  guess = config.x0;
  for point = 1:numel(values)
    parameters = config.params;
    parameters(index) = values(point);
    if period == 1
      root = equilibrium(model,guess,parameters);
    else
      root = equilibrium(lift_map(model,period),guess,parameters);
      if strcmp(root.status,'success')
        position = root.state;
        for iteration = 1:floor(period/2)
          position = model.map(position,parameters);
          if norm(position-root.state,inf)<1e-8, root.status = 'lower_period'; break; end
        end
      end
    end
    status{point} = root.status;
    if ~strcmp(root.status,'success'), break; end
    guess = root.state;
    states(point,:) = guess';
    multipliers(point,:) = root.stability.eigenvalues.';
  end
  result = struct('parameters',values(:),'states',states,'eigenvalues',multipliers,'status',{status});
end

function lifted = lift_map(model,period)
  lifted = model;
  lifted.map = @advance;
  lifted.jacobian = @derivative;

  function next = advance(state,parameters)
    next = state;
    for iteration = 1:period, next = model.map(next,parameters); end
  end

  function tangent = derivative(state,parameters)
    tangent = eye(model.dimension);
    for iteration = 1:period
      tangent = model.jacobian(state,parameters)*tangent;
      state = model.map(state,parameters);
    end
  end
end
