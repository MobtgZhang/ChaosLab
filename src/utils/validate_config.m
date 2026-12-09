function config = validate_config(model, config)
  validateattributes(config, {'struct'}, {'scalar'});
  defaults = struct('x0',model.x0,'params',model.params,'seed',0);
  if strcmp(model.type,'continuous')
    extra = struct('solver','rk4','dt',0.01,'tspan',[0,50],'transient',0, ...
                   'qr_interval',0.1,'rtol',1e-6,'atol',1e-9,'max_steps',1e6,'qr_warmup',0);
  else
    extra = struct('solver','map','n_iter',2000,'n_transient',100,'qr_interval',1,'qr_warmup',0);
  end
  names = fieldnames(extra);
  for index = 1:numel(names), defaults.(names{index}) = extra.(names{index}); end
  names = fieldnames(defaults);
  for index = 1:numel(names)
    key = names{index};
    if ~isfield(config,key), config.(key) = defaults.(key); end
  end
  validateattributes(config.x0, {'numeric'}, {'vector','real','finite','numel',model.dimension});
  validateattributes(config.params, {'numeric'}, {'real','finite','numel',numel(model.params)});
  config.x0 = double(config.x0(:));
  config.params = double(config.params(:)');
  if ~model.valid(config.params) || ~model.valid_state(config.x0)
    error('ChaosLab:Config','Parameters or initial state outside the model domain.');
  end
  validateattributes(config.seed, {'numeric'}, {'scalar','integer','>=',0,'<',2^32});
  validateattributes(config.qr_warmup, {'numeric'}, {'scalar','integer','nonnegative','finite'});
  if strcmp(model.type,'continuous')
    validateattributes(config.tspan, {'numeric'}, {'vector','numel',2,'real','finite','increasing'});
    if ~isfinite(diff(config.tspan)), error('ChaosLab:Config','Time interval is not representable.'); end
    validateattributes(config.transient, {'numeric'}, {'scalar','real','nonnegative','<',diff(config.tspan)});
    validateattributes(config.dt, {'numeric'}, {'scalar','real','positive','finite'});
    validateattributes(config.qr_interval, {'numeric'}, {'scalar','real','positive','finite'});
    validateattributes(config.atol, {'numeric'}, {'vector','real','positive','finite','nonempty'});
    if ~isscalar(config.atol) && numel(config.atol) ~= model.dimension
      error('ChaosLab:Config','Absolute tolerance must be scalar or one per state.');
    end
    validateattributes(config.rtol, {'numeric'}, {'scalar','real','positive','finite'});
    validateattributes(config.max_steps, {'numeric'}, {'scalar','integer','positive','finite'});
    if ~ischar(config.solver) || ~any(strcmp(config.solver, ...
        {'euler','heun','rk4','rk45','adams_bashforth','backward_euler','implicit_midpoint','verlet'}))
      error('ChaosLab:Config','Unknown continuous solver.');
    end
    for key = {'tspan','dt','rtol','atol','transient','qr_interval','max_steps'}
      config.(key{1}) = double(config.(key{1}));
    end
  else
    validateattributes(config.n_iter, {'numeric'}, {'scalar','integer','positive','finite','<=',1e7});
    validateattributes(config.n_transient, {'numeric'}, {'scalar','integer','nonnegative','<',config.n_iter});
    validateattributes(config.qr_interval, {'numeric'}, {'scalar','integer','positive','finite'});
    if ~isequal(config.solver,'map'), error('ChaosLab:Config','Discrete models require the map solver.'); end
    for key = {'n_iter','n_transient','qr_interval'}
      config.(key{1}) = double(config.(key{1}));
    end
  end
end
