function result = bifurcation_map(model,config,indices,first,second,metric)
  if ischar(model), model = model_registry(model); end
  config = validate_config(model,config);
  validateattributes(indices,{'numeric'},{'vector','numel',2,'integer','positive','<=',numel(config.params)});
  validateattributes(first,{'numeric'},{'vector','nonempty','real','finite'});
  validateattributes(second,{'numeric'},{'vector','nonempty','real','finite'});
  if indices(1)==indices(2) || numel(first)*numel(second)>1e5
    error('ChaosLab:Bifurcation','Use two distinct parameters and a bounded grid.');
  end
  values = NaN(numel(second),numel(first));
  for row = 1:numel(second)
    for column = 1:numel(first)
      config.params(indices) = [first(column),second(row)];
      run = simulate(model,config);
      if strcmp(run.status,'success'), values(row,column) = metric(run); end
    end
  end
  result = struct('x',first,'y',second,'values',values);
end
