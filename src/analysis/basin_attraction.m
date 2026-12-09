function result = basin_attraction(model,config,first,second,classify)
  if ischar(model), model = model_registry(model); end
  config = validate_config(model,config);
  if model.dimension<2, error('ChaosLab:Basin','A two-component initial condition grid is required.'); end
  validateattributes(first,{'numeric'},{'vector','nonempty','real','finite'});
  validateattributes(second,{'numeric'},{'vector','nonempty','real','finite'});
  if numel(first)*numel(second)>1e5, error('ChaosLab:Basin','Initial-condition grid exceeds budget.'); end
  labels = NaN(numel(second),numel(first));
  for row = 1:numel(second)
    for column = 1:numel(first)
      config.x0(1:2) = [first(column);second(row)];
      run = simulate(model,config);
      if strcmp(run.status,'success'), labels(row,column) = classify(run); end
    end
  end
  result = struct('x',first,'y',second,'labels',labels);
end
