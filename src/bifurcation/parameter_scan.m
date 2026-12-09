function result = parameter_scan(model,config,index,values,retained_count)
  if ischar(model), model = model_registry(model); end
  config = validate_config(model,config);
  validateattributes(index,{'numeric'},{'scalar','integer','positive','<=',numel(config.params)});
  validateattributes(values,{'numeric'},{'vector','real','finite','nonempty'});
  continuous = strcmp(model.type,'continuous');
  if nargin < 5, retained_count = 128; end
  validateattributes(retained_count,{'numeric'},{'scalar','integer','positive','finite'});
  width = numel(values);
  if retained_count*width*model.dimension>1e7, error('ChaosLab:Scan','Scan output exceeds the sample budget.'); end
  if ~continuous && config.n_iter-config.n_transient < retained_count
    error('ChaosLab:Scan','Increase n_iter to cover transient plus retained iterations.');
  end
  values = values(:)';
  parameters = config.params;
  for value = values
    parameters(index) = value;
    if ~model.valid(parameters), error('ChaosLab:Scan','Parameter value outside model domain.'); end
  end
  orbit = NaN(retained_count,width,model.dimension);
  exponents = NaN(1,width);
  status = repmat({'success'},1,width);
  if ~continuous && isfield(model,'vectorized_scan') && model.vectorized_scan && index==1
    state = repmat(config.x0,1,width);
    for iteration = 1:config.n_iter-retained_count, state = model.map(state,values); end
    growth = zeros(1,width);
    for iteration = 1:retained_count
      growth = growth+log(abs(model.jacobian(state,values)));
      state = model.map(state,values);
      orbit(iteration,:) = state;
    end
    exponents = growth/retained_count;
  else
    for column = 1:width
      config.params(index) = values(column);
      run = simulate(model,config);
      status{column} = run.status;
      states = run.states(run.retained,:);
      if ~strcmp(run.status,'success'), continue; end
      if size(states,1)<retained_count, status{column} = 'insufficient_samples'; continue; end
      orbit(:,column,:) = reshape(states(end-retained_count+1:end,:),retained_count,1,[]);
      if ~continuous && model.dimension==1
        previous = run.states(end-retained_count:end-1,:);
        exponents(column) = mean(arrayfun(@(state) log(abs(model.jacobian(state,config.params))),previous));
      end
    end
  end
  periods = NaN(1,width);
  if ~continuous
    for column = 1:width, periods(column) = period_detection(reshape(orbit(:,column,:),retained_count,[])); end
  end
  result = struct('parameters',values,'states',orbit,'lyapunov',exponents,'periods',periods,'status',{status});
end
