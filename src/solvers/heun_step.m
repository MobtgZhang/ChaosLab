function next = heun_step(fun,time,state,step)
  first = fun(time,state);
  next = state+step*(first+fun(time+step,state+step*first))/2;
end
