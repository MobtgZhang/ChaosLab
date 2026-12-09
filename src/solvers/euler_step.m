function next = euler_step(fun,time,state,step)
  next = state+step*fun(time,state);
end
