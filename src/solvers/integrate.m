function [time,states,stats] = integrate(fun,tspan,x0,options)
  if nargin < 4, options = struct(); end
  validateattributes(x0, {'numeric'}, {'vector','real','finite','nonempty'});
  validateattributes(options, {'struct'}, {'scalar'});
  descriptor = struct('type','continuous','x0',x0,'params',[], 'dimension',numel(x0), ...
                      'valid',@(p) true,'valid_state',@(x) true);
  options.tspan = tspan;
  options.x0 = x0;
  options.params = [];
  options = validate_config(descriptor,options);
  tspan = options.tspan;
  rhs = fun;
  fun = @checked_rhs;
  if strcmp(options.solver,'verlet') && ~isfield(options,'acceleration')
    error('ChaosLab:Verlet','Verlet requires a separable acceleration callback.');
  end
  stats = struct('accepted',0,'rejected',0,'calls',0,'status','success','runtime',0);
  start = tic();
  initial_capacity = min([4096,options.max_steps,max(1,ceil(diff(tspan)/options.dt))])+1;
  time = zeros(initial_capacity,1);
  states = zeros(initial_capacity,numel(x0));
  time(1) = tspan(1);
  state = double(x0(:));
  states(1,:) = state';
  step = options.dt;
  for attempt = 1:options.max_steps
    index = stats.accepted+1;
    now = time(index);
    remaining = tspan(2)-now;
    if remaining <= 0, break; end
    if ~strcmp(options.solver,'rk45')
      step = tspan(1)+index*options.dt-now;
    end
    step = min(remaining,step);
    if now+step <= now
      stats.status = 'step_underflow';
      break;
    end
    if remaining-step <= 4*eps(max(abs(tspan))), step = remaining; end
    converged = true;
    switch options.solver
      case 'euler'
        next = euler_step(fun,now,state,step);
        calls = 1;
      case 'heun'
        next = heun_step(fun,now,state,step);
        calls = 2;
      case 'rk4'
        next = rk4_step(fun,now,state,step);
        calls = 4;
      case 'adams_bashforth'
        slope = fun(now,state);
        calls = 1;
        if index == 1
          next = state+step*(slope+fun(now+step,state+step*slope))/2;
          calls = 2;
        else
          next = adams_bashforth(state,step,slope,previous_slope,previous_step);
        end
        previous_slope = slope;
        previous_step = step;
      case 'verlet'
        next = verlet(options.acceleration,now,state,step);
        calls = 2;
      case {'backward_euler','implicit_midpoint'}
        if strcmp(options.solver,'backward_euler'), method = @backward_euler;
        else, method = @implicit_midpoint; end
        [next,converged,calls] = method(fun,now,state,step,options.rtol,options.atol);
      case 'rk45'
        [next,estimate] = rk45(fun,now,state,step);
        calls = 7;
    end
    stats.calls = stats.calls+calls;
    if ~isequal(size(next),size(state)) || ~isreal(next)
      error('ChaosLab:Solver','The right-hand side must return a real state column.');
    end
    if ~converged
      stats.status = 'nonconverged';
      break;
    end
    if strcmp(options.solver,'rk45')
      scaled_error = norm(estimate./(options.atol(:)+options.rtol*max(abs(state),abs(next))))/sqrt(numel(state));
      if any(~isfinite(next)) || ~isfinite(scaled_error), scaled_error = Inf; end
      factor = max(0.1,min(5,0.9*scaled_error^(-0.2)));
      next_step = step*factor;
      if scaled_error > 1
        stats.rejected = stats.rejected+1;
        step = next_step;
        continue;
      end
    else
      next_step = options.dt;
      if any(~isfinite(next)), stats.status = 'diverged'; break; end
    end
    if index == size(states,1)
      capacity = min(2*index,options.max_steps+1);
      time(capacity,1) = 0;
      states(capacity,end) = 0;
    end
    if step == remaining, time(index+1) = tspan(2);
    else, time(index+1) = now+step; end
    state = next;
    states(index+1,:) = state';
    stats.accepted = stats.accepted+1;
    step = next_step;
  end
  time = time(1:stats.accepted+1);
  states = states(1:stats.accepted+1,:);
  if time(end) < tspan(2) && strcmp(stats.status,'success'), stats.status = 'max_steps'; end
  stats.steps = diff(time);
  if isfield(options,'event')
    direction = 0;
    if isfield(options,'event_direction'), direction = options.event_direction; end
    stats.events = poincare_section(struct('time',time,'states',states),options.event,direction);
  end
  stats.runtime = toc(start);

  function slope = checked_rhs(now,position)
    slope = rhs(now,position);
    if ~isnumeric(slope) || ~isreal(slope) || ~isequal(size(slope),size(position))
      error('ChaosLab:Solver','The right-hand side must return a real state column.');
    end
  end
end
