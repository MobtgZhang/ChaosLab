function data = phase_reconstruction(config)
  if nargin==0, data = run_experiment('E09',struct(),'',false).data; return; end
  validateattributes(config.samples,{'numeric'},{'scalar','integer','>=',200,'<=',5900});
  validateattributes(config.dt,{'numeric'},{'scalar','real','finite','positive'});
  initial_rng = rng();
  restore = onCleanup(@() rng(initial_rng));
  rng(config.seed,'twister');
  clock = (0:config.samples-1)'*config.dt;
  run = simulate('lorenz',struct('dt',config.dt/5,'tspan',[0,clock(end)+10]));
  if ~strcmp(run.status,'success'), error('ChaosLab:Experiment','Lorenz control data failed.'); end
  series = [interp1(run.time,run.states(:,1),10+clock),sin(clock),randn(size(clock))];
  analysis = cell(3,1);
  values = NaN(3,4);
  for index = 1:3
    trace = series(:,index);
    information = mutual_information(trace,config.max_lag);
    delay = information.first_minimum;
    if ~isfinite(delay), delay = 1; end
    neighbors = false_nearest_neighbors(trace,delay,5,config.theiler);
    dimension = find(neighbors.values<0.05,1);
    if isempty(dimension), dimension = 5; end
    dimension = max(2,dimension);
    points = delay_embedding(trace,delay,dimension);
    exponent = rosenstein(points,config.dt,config.theiler,max(config.fit_steps)+15,config.fit_steps);
    analysis{index} = struct('points',points,'information',information,'fnn',neighbors,'exponent',exponent);
    values(index,:) = [index,delay,dimension,exponent.values];
  end
  data = struct('time',clock,'series',series,'analysis',{analysis},'labels',{{'Lorenz','Periodic','White noise'}}, ...
                'table',values,'columns',{{'series_id','delay_samples','dimension','fitted_rate'}}, ...
                'summary','Series IDs 1, 2, and 3 denote Lorenz, sine, and seeded Gaussian noise. All use the same stated fit steps. Even a positive slope on the noise control is not evidence of deterministic chaos.');
end
