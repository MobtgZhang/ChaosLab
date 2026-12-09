function model = chen()
  model = struct('name', 'Chen System', 'state_names', {{'x','y','z'}}, ...
                 'parameter_names', {{'a','b','c'}}, 'params', [35,3,28], 'x0', [1;1;1]);
  model.f = @(time,x,p) [p(1)*(x(2)-x(1)); (p(3)-p(1)-x(3))*x(1)+p(3)*x(2); x(1)*x(2)-p(2)*x(3)];
  model.jacobian = @(time,x,p) [-p(1),p(1),0; p(3)-p(1)-x(3),p(3),-x(1); x(2),x(1),-p(2)];
end
