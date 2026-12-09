function next = adams_bashforth(state,step,slope,previous_slope,previous_step)
  ratio = step/(2*previous_step);
  next = state+step*((1+ratio)*slope-ratio*previous_slope);
end
