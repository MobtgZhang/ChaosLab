function result = lyapunov_spectrum(model,config,directions)
  if ischar(model), model = model_registry(model); end
  if nargin < 2, config = struct(); end
  config = validate_config(model,config);
  dimension = model.dimension;
  if nargin < 3, directions = dimension; end
  validateattributes(directions,{'numeric'},{'scalar','integer','positive','<=',dimension});
  start = tic();
  continuous = strcmp(model.type,'continuous');
  parameters = config.params;
  if continuous
    if ~strcmp(config.solver,'rk4')
      error('ChaosLab:Lyapunov','Continuous tangent integration uses RK4; select solver rk4.');
    end
    origin = config.tspan(1)+config.transient;
    ending = config.tspan(2);
    duration = ending-origin;
    if duration<=0, error('ChaosLab:Lyapunov','The statistics window is below numerical resolution.'); end
    units = 'per time unit';
    orbit = config.x0';
    stats.status = 'success';
    if origin > config.tspan(1)
      [~,orbit,stats] = integrate(@(time,x) model.f(time,x,parameters), ...
                                   [config.tspan(1),origin],config.x0, ...
                                   struct('dt',config.dt,'max_steps',config.max_steps));
    end
  else
    origin = config.n_transient;
    ending = config.n_iter;
    duration = ending-origin;
    units = 'per iteration';
    [~,orbit,stats] = iterate_map(@(x) model.map(x,parameters),config.x0,origin);
  end
  interval = config.qr_interval;
  quotient = duration/interval;
  if ~isfinite(quotient) || quotient>1e6, error('ChaosLab:Lyapunov','Requested QR budget exceeded.'); end
  blocks = max(1,ceil(quotient-4*eps(quotient)));
  if blocks > 1e6 || (continuous && ceil(duration/min(interval,config.dt)) > config.max_steps)
    error('ChaosLab:Lyapunov','Requested tangent integration exceeds the step or QR budget.');
  end
  if blocks <= config.qr_warmup, error('ChaosLab:Lyapunov','QR warmup consumes the statistics window.'); end
  state = orbit(end,:)';
  basis = eye(dimension,directions);
  if directions == 1, basis = ones(dimension,1)/sqrt(dimension); end
  history = zeros(blocks-config.qr_warmup,directions+1);
  growth = zeros(directions,1);
  degenerate = false;
  orthogonality = 0;
  count = 0;
  current = origin;
  elapsed = 0;
  tangent_steps = 0;
  status = stats.status;
  for block = 1:blocks
    if ~strcmp(status,'success'), break; end
    if block == blocks, target = ending; else, target = origin+block*interval; end
    if target <= current, status = 'step_underflow'; break; end
    if continuous
      [state,basis,status] = tangent_flow(state,basis,current,target);
    else
      for iteration = current+1:target
        basis = model.jacobian(state,parameters)*basis;
        state = model.map(state,parameters);
        if any(~isfinite([state;basis(:)])), status = 'nonfinite_tangent'; break; end
      end
      tangent_steps = tangent_steps+(target-current);
    end
    if ~strcmp(status,'success'), break; end
    current = target;
    [basis,upper] = qr(basis,0);
    diagonal = abs(diag(upper));
    degenerate = degenerate || any(diagonal==0);
    orthogonality = max(orthogonality,norm(basis'*basis-eye(directions),'fro'));
    if block <= config.qr_warmup, continue; end
    elapsed = current-origin-config.qr_warmup*interval;
    growth = growth+log(diagonal);
    count = count+1;
    history(count,:) = [elapsed,growth'/elapsed];
  end
  values = NaN(1,directions);
  if count > 0, values = sort(history(count,2:end),'descend'); end
  result = struct('values',values,'history',history(1:count,:), 'units',units,'status',status, ...
                  'diagnostics',struct('elapsed',elapsed,'qr_blocks',count,'rank_loss',degenerate, ...
                  'tangent_steps',tangent_steps, ...
                  'orthogonality_error',orthogonality,'runtime',toc(start)));

  function [x,phi,outcome] = tangent_flow(x,phi,first,last)
    outcome = 'success';
    ratio = (last-first)/config.dt;
    steps = max(1,ceil(ratio-4*eps(ratio)-4*eps(max(abs([first,last])))/config.dt));
    if tangent_steps+steps>config.max_steps, outcome = 'max_steps'; return; end
    width = (last-first)/steps;
    combined = [x;phi(:)];
    for substep = 0:steps-1
      combined = rk4_step(@variation,first+substep*width,combined,width);
      tangent_steps = tangent_steps+1;
      if any(~isfinite(combined)), outcome = 'nonfinite_tangent'; break; end
    end
    x = combined(1:dimension);
    phi = reshape(combined(dimension+1:end),dimension,directions);
  end

  function derivative = variation(time,combined)
    x = combined(1:dimension);
    phi = reshape(combined(dimension+1:end),dimension,directions);
    tangent = model.jacobian(time,x,parameters)*phi;
    derivative = [model.f(time,x,parameters);tangent(:)];
  end
end
