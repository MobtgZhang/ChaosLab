function model = rossler()
  model = struct('name', 'Rossler System', 'state_names', {{'x','y','z'}}, ...
                 'parameter_names', {{'a','b','c'}}, 'params', [0.2,0.2,5.7], 'x0', [1;0;0]);
  model.f = @(time,x,p) [-x(2)-x(3); x(1)+p(1)*x(2); p(2)+x(3)*(x(1)-p(3))];
  model.jacobian = @(time,x,p) [0,-1,-1; 1,p(1),0; x(3),0,x(1)-p(3)];
end
