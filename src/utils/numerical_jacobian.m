function jacobian = numerical_jacobian(fun, state)
  validateattributes(state, {'numeric'}, {'vector','real','finite','nonempty'});
  state = double(state(:));
  for index = numel(state):-1:1
    offset = zeros(size(state));
    offset(index) = eps^(1/3)*max(1,abs(state(index)));
    upper = fun(state+offset);
    lower = fun(state-offset);
    jacobian(:,index) = (upper(:)-lower(:))/(2*offset(index));
  end
end
