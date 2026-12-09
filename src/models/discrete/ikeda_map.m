function model = ikeda_map()
  model = struct('name', 'Ikeda Map', 'state_names', {{'x','y'}}, ...
                 'parameter_names', {{'u','a','b'}}, 'params', [0.9,0.4,6], 'x0', [0.1;0.1]);
  model.map = @(x,p) [1;0]+p(1)*rotation(x,p)*x;
  model.jacobian = @(x,p) p(1)*rotation(x,p)*(eye(2)+[0,-1;1,0]*x*(2*p(3)*x'/(1+x'*x)^2));
  model = model_registry(model, 'ikeda_map', 'discrete');
end

function value = rotation(x,p)
  angle = p(2)-p(3)/(1+x'*x);
  value = [cos(angle),-sin(angle); sin(angle),cos(angle)];
end
