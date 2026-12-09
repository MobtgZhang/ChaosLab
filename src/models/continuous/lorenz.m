function model = lorenz()
  model = struct('name', 'Lorenz System', 'state_names', {{'x','y','z'}}, ...
                 'parameter_names', {{'sigma','rho','beta'}}, 'params', [10,28,8/3], 'x0', [1;1;1]);
  model.f = @(time,x,p) [p(1)*(x(2)-x(1)); x(1)*(p(2)-x(3))-x(2); x(1)*x(2)-p(3)*x(3)];
  model.jacobian = @(time,x,p) [-p(1),p(1),0; p(2)-x(3),-1,-x(1); x(2),x(1),-p(3)];
  model.valid = @(p) p(1)>0 && p(3)>0;
end
