function model = duffing()
  model = struct('name', 'Forced Duffing Oscillator', 'state_names', {{'x','v'}}, ...
                 'parameter_names', {{'delta','alpha','beta','gamma','omega'}}, ...
                 'params', [0.2,-1,1,0.3,1.2], 'x0', [0.1;0], 'autonomous', false);
  model.f = @(time,x,p) [x(2); p(4)*cos(p(5)*time)-p(1)*x(2)-p(2)*x(1)-p(3)*x(1)^3];
  model.jacobian = @(time,x,p) [0,1; -p(2)-3*p(3)*x(1)^2,-p(1)];
  model.valid = @(p) p(5)>0;
end
