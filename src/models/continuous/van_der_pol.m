function model = van_der_pol()
  model = struct('name', 'Van der Pol Oscillator', 'state_names', {{'x','v'}}, ...
                 'parameter_names', {{'mu'}}, 'params', 1, 'x0', [2;0]);
  model.f = @(time,x,p) [x(2); p(1)*(1-x(1)^2)*x(2)-x(1)];
  model.jacobian = @(time,x,p) [0,1; -2*p(1)*x(1)*x(2)-1,p(1)*(1-x(1)^2)];
end
