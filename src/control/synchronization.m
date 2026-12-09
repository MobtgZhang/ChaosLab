function result = synchronization(model,config,response,gain)
  if ischar(model), model = model_registry(model); end
  if ~strcmp(model.type,'continuous'), error('ChaosLab:Sync','Synchronization requires an ODE model.'); end
  config = validate_config(model,config);
  dimension = model.dimension;
  validateattributes(response,{'numeric'},{'vector','real','finite','numel',dimension});
  validateattributes(gain,{'numeric'},{'2d','real','finite','nonempty'});
  if ~isscalar(gain) && ~isequal(size(gain),[dimension,dimension])
    error('ChaosLab:Sync','Gain must be scalar or a state-dimension square matrix.');
  end
  options = config;
  if ~isscalar(options.atol), options.atol = repmat(options.atol(:),2,1); end
  [time,states,stats] = integrate(@coupled,config.tspan,[config.x0;response(:)],options);
  leader = states(:,1:dimension);
  follower = states(:,dimension+1:end);
  difference = leader-follower;
  if isscalar(gain), applied = gain*difference; else, applied = difference*gain'; end
  result = struct('time',time,'leader',leader,'follower',follower,'error',sqrt(sum(difference.^2,2)), ...
                  'cost',trapz(time,sum(applied.^2,2)),'input',applied,'status',stats.status);

  function derivative = coupled(time,state)
    source = state(1:dimension);
    target = state(dimension+1:end);
    derivative = [model.f(time,source,config.params);model.f(time,target,config.params)+gain*(source-target)];
  end
end
