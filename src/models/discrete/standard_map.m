function model = standard_map()
  model = struct('name', 'Standard Map (Torus)', 'state_names', {{'theta','momentum'}}, ...
                 'parameter_names', {{'K'}}, 'params', 1.2, 'x0', [1;0.7]);
  model.map = @(x,p) mod([sum(x); x(2)]+p(1)*sin(x(1)),2*pi);
  model.jacobian = @(x,p) [1+p(1)*cos(x(1)),1; p(1)*cos(x(1)),1];
  model = model_registry(model, 'standard_map', 'discrete');
end
