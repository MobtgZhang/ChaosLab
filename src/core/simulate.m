function result = simulate(model,config)
  if ischar(model), model = model_registry(model); end
  if nargin < 2, config = struct(); end
  config = validate_config(model,config);
  if strcmp(model.type,'continuous')
    options = config;
    if strcmp(config.solver,'verlet') && isfield(model,'acceleration')
      options.acceleration = @(time,position) model.acceleration(time,position,config.params);
    end
    [time,states,stats] = integrate(@(time,x) model.f(time,x,config.params),config.tspan,config.x0,options);
    retained = time >= config.tspan(1)+config.transient;
  else
    [time,states,stats] = iterate_map(@(x) model.map(x,config.params),config.x0,config.n_iter);
    retained = time >= config.n_transient;
  end
  metadata = platform_info();
  metadata.seed = config.seed;
  result = struct('time',time,'states',states,'retained',retained, ...
                  'model_id',model.id,'model_name',model.name,'state_names',{model.state_names}, ...
                  'parameters',config.params,'config',config,'solver',config.solver, ...
                  'statistics',stats,'runtime',stats.runtime,'status',stats.status,'metadata',metadata);
end
