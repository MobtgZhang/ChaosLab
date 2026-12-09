function [next,converged,calls] = backward_euler(fun,time,state,step,rtol,atol)
  [next,converged,calls] = implicit_midpoint(fun,time,state,step,rtol,atol,1);
end
