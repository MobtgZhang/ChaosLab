function [next,converged,calls] = implicit_midpoint(fun,time,state,step,rtol,atol,theta)
  if nargin < 5, rtol = 1e-9; end
  if nargin < 6, atol = 1e-11; end
  if nargin < 7, theta = 0.5; end
  calls = 0;
  next = state;
  converged = false;
  for iteration = 1:20
    value = residual(next);
    if any(~isfinite(value)), return; end
    if max(abs(value)./(atol(:)+rtol*max(abs(next),abs(state)))) <= 1
      converged = true;
      return;
    end
    jacobian = numerical_jacobian(@residual,next);
    if any(~isfinite(jacobian(:))) || rcond(jacobian) <= eps, return; end
    next = next-jacobian\value;
    if any(~isfinite(next)), return; end
  end

  function value = residual(candidate)
    calls = calls+1;
    value = candidate-state-step*fun(time+theta*step,state+theta*(candidate-state));
  end
end
