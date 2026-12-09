function model = lu()
  model = struct('name', 'Lu System', 'state_names', {{'x','y','z'}}, ...
                 'parameter_names', {{'a','b','c'}}, 'params', [36,3,20], 'x0', [1;1;1]);
  model.f = @(time,x,p) [p(1)*(x(2)-x(1)); p(3)*x(2)-x(1)*x(3); x(1)*x(2)-p(2)*x(3)];
  model.jacobian = @(time,x,p) [-p(1),p(1),0; -x(3),p(3),-x(1); x(2),x(1),-p(2)];
end
