function result = pyragas_control(fun,history,tspan,dt,delay,gain)
  validateattributes(tspan,{'numeric'},{'vector','numel',2,'real','finite','increasing'});
  validateattributes(delay,{'numeric'},{'scalar','real','finite','positive'});
  validateattributes(dt,{'numeric'},{'scalar','real','finite','positive','<=',delay});
  validateattributes(gain,{'numeric'},{'2d','real','finite','nonempty'});
  initial = history(tspan(1));
  validateattributes(initial,{'numeric'},{'column','real','finite','nonempty'});
  count = ceil(diff(tspan)/dt-8*eps(diff(tspan)/dt));
  if count>1e6 || count<1 || (~isscalar(gain) && ~isequal(size(gain),numel(initial)*[1,1]))
    error('ChaosLab:Pyragas','Incompatible gain or time-step budget exceeded.');
  end
  time = [tspan(1)+(0:count-1)'*dt;tspan(2)];
  if any(diff(time)<=0), error('ChaosLab:Pyragas','Time steps are below numerical resolution.'); end
  states = zeros(count+1,numel(initial));
  input = states;
  states(1,:) = initial';
  status = 'success';
  accepted = 0;
  for index = 1:count
    state = states(index,:)';
    step = time(index+1)-time(index);
    applied = gain*(lagged(time(index)-delay,index)-state);
    first = fun(time(index),state)+applied;
    prediction = state+step*first;
    ending = lagged(time(index+1)-delay,index);
    second = fun(time(index+1),prediction)+gain*(ending-prediction);
    next = state+step*(first+second)/2;
    if any(~isfinite(next)), status = 'diverged'; break; end
    input(index,:) = applied';
    states(index+1,:) = next';
    accepted = index;
  end
  last = accepted+1;
  input(last,:) = (gain*(lagged(time(last)-delay,last)-states(last,:)'))';
  result = struct('time',time(1:last),'states',states(1:last,:),'input',input(1:last,:),'status',status);

  function state = lagged(query,available)
    if query<=time(1)
      state = history(query);
    elseif query>=time(available)
      state = states(available,:)';
    else
      left = min(available-1,max(1,floor((query-time(1))/dt)+1));
      fraction = (query-time(left))/(time(left+1)-time(left));
      state = ((1-fraction)*states(left,:)+fraction*states(left+1,:))';
    end
  end
end
