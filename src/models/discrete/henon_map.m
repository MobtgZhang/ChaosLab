function model = henon_map()
  model = struct('name', 'Henon Map', 'state_names', {{'x','y'}}, ...
                 'parameter_names', {{'a','b'}}, 'params', [1.4,0.3], 'x0', [0;0]);
  model.map = @(x,p) [1-p(1)*x(1)^2+x(2); p(2)*x(1)];
  model.jacobian = @(x,p) [-2*p(1)*x(1),1; p(2),0];
  model = model_registry(model, 'henon_map', 'discrete');
end
