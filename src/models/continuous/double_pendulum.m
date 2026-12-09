function model = double_pendulum()
  model = struct('name', 'Double Pendulum (Canonical)', 'state_names', {{'theta1','theta2','p1','p2'}}, ...
                 'parameter_names', {{'m1','m2','l1','l2','g'}}, ...
                 'params', [1,1,1,1,9.81], 'x0', [1.7;0.9;0;0]);
  model.f = @rhs;
  model.energy = @energy;
  model.valid = @(p) all(p(1:4)>0) && p(5)>=0;
end

function value = rhs(time,x,p)
  velocity = mass_matrix(x,p)\x(3:4);
  coupling = p(2)*p(3)*p(4)*sin(x(1)-x(2))*prod(velocity);
  value = [velocity; -(p(1)+p(2))*p(3)*p(5)*sin(x(1))-coupling; ...
           -p(2)*p(4)*p(5)*sin(x(2))+coupling];
end

function value = energy(x,p)
  value = x(3:4)'*(mass_matrix(x,p)\x(3:4))/2 ...
          -p(5)*((p(1)+p(2))*p(3)*cos(x(1))+p(2)*p(4)*cos(x(2)));
end

function matrix = mass_matrix(x,p)
  cross = p(2)*p(3)*p(4)*cos(x(1)-x(2));
  matrix = [(p(1)+p(2))*p(3)^2,cross; cross,p(2)*p(4)^2];
end
