function next = rk4_step(fun,time,state,step)
  first = fun(time,state);
  second = fun(time+step/2,state+step*first/2);
  third = fun(time+step/2,state+step*second/2);
  fourth = fun(time+step,state+step*third);
  next = state+step*(first+2*second+2*third+fourth)/6;
end
