function next = verlet(acceleration,time,state,step)
  if mod(numel(state),2) ~= 0, error('ChaosLab:Verlet','Verlet requires [position; velocity].'); end
  half = numel(state)/2;
  position = state(1:half);
  half_velocity = state(half+1:end)+step*acceleration(time,position)/2;
  position = position+step*half_velocity;
  next = [position; half_velocity+step*acceleration(time+step,position)/2];
end
