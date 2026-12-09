function data = logistic_period_doubling(config)
  if nargin==0, data = run_experiment('E03',struct(),'',false).data; return; end
  grid = linspace(config.range(1),config.range(2),config.points);
  scan = parameter_scan('logistic_map',config,1,grid,config.retained);
  cobweb_config = struct('params',config.cobweb_r,'n_iter',24,'n_transient',0);
  if isfield(config,'x0'), cobweb_config.x0 = config.x0; end
  cobweb = simulate('logistic_map',cobweb_config);
  data = struct('scan',scan,'cobweb',cobweb,'table',[grid(:),scan.periods(:),scan.lyapunov(:)], ...
                'columns',{{'r','detected_period','lyapunov_per_iteration'}}, ...
                'summary',sprintf('%d parameter points; retained %d consecutive samples per point. Missing period labels are inconclusive, not proof of chaos.',numel(grid),config.retained));
end
