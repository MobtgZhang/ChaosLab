function model = thomas()
  model = struct('name', 'Thomas System', 'state_names', {{'x','y','z'}}, ...
                 'parameter_names', {{'b'}}, 'params', 0.208186, 'x0', [1;0;0]);
  model.f = @(time,x,p) sin(x([2 3 1]))-p(1)*x;
  model.jacobian = @(time,x,p) [-p(1),cos(x(2)),0; 0,-p(1),cos(x(3)); cos(x(1)),0,-p(1)];
end
