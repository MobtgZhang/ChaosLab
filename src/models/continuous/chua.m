function model = chua()
  model = struct('name', 'Chua Circuit', 'state_names', {{'x','y','z'}}, ...
                 'parameter_names', {{'alpha','beta','inner','outer'}}, ...
                 'params', [15.6,28,-1.143,-0.714], 'x0', [0.1;0;0]);
  model.f = @rhs;
  model.jacobian = @jacobian;
end

function value = rhs(time,x,p)
  diode = p(4)*x(1)+(p(3)-p(4))*(abs(x(1)+1)-abs(x(1)-1))/2;
  value = [p(1)*(x(2)-x(1)-diode); x(1)-x(2)+x(3); -p(2)*x(2)];
end

function value = jacobian(time,x,p)
  slope = p(4)+(p(3)-p(4))*(abs(x(1))<1);
  if abs(x(1)) == 1, slope = NaN; end
  value = [-p(1)*(1+slope),p(1),0; 1,-1,1; 0,-p(2),0];
end
