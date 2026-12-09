function model = logistic_map()
  model = struct('name', 'Logistic Map', 'state_names', {{'x'}}, ...
                 'parameter_names', {{'r'}}, 'params', 4, 'x0', 0.1234567);
  model.map = @(x,p) p.*x.*(1-x);
  model.jacobian = @(x,p) p.*(1-2*x);
  model.valid = @(p) p(1)>=0 && p(1)<=4;
  model.valid_state = @(x) x>=0 && x<=1;
  model.vectorized_scan = true;
  model = model_registry(model, 'logistic_map', 'discrete');
end
