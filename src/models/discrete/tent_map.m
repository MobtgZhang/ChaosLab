function model = tent_map()
  model = struct('name', 'Tent Map', 'state_names', {{'x'}}, ...
                 'parameter_names', {{'slope'}}, 'params', 1.99, 'x0', 0.1234567);
  model.map = @(x,p) p(1).*min(x,1-x);
  model.jacobian = @jacobian;
  model.valid = @(p) p(1)>=0 && p(1)<=2;
  model.valid_state = @(x) x>=0 && x<=1;
  model = model_registry(model, 'tent_map', 'discrete');
end

function value = jacobian(x,p)
  value = p(1)*sign(0.5-x);
  if x == 0.5 && p(1) ~= 0, value = NaN; end
end
