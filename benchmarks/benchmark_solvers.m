function result = benchmark_solvers(repeats)
  if nargin < 1, repeats = 3; end
  validateattributes(repeats,{'numeric'},{'scalar','integer','positive','<=',30});
  methods = {'euler','heun','rk4','rk45','adams_bashforth','backward_euler','implicit_midpoint','verlet'};
  steps = [0.08,0.02,0.005];
  times = zeros(numel(steps),numel(methods),repeats);
  cold = times(:,:,1);
  errors = cold;
  calls = cold;
  exact = [cos(1);-sin(1)];
  for index = 1:numel(methods)
    for resolution = 1:numel(steps)
      options = struct('solver',methods{index},'dt',steps(resolution),'acceleration',@(t,q) -q);
      if strcmp(methods{index},'rk45')
        options.rtol = steps(resolution)^4;
        options.atol = options.rtol/1000;
      end
      [~,~,stats] = integrate(@oscillator,[0,1],[1;0],options);
      cold(resolution,index) = stats.runtime;
      for repeat = 1:repeats
        [~,states,stats] = integrate(@oscillator,[0,1],[1;0],options);
        if ~strcmp(stats.status,'success'), error('ChaosLab:Benchmark','Solver failed.'); end
        times(resolution,index,repeat) = stats.runtime;
      end
      errors(resolution,index) = norm(states(end,:)'-exact);
      calls(resolution,index) = stats.calls;
    end
  end
  result = struct('methods',{methods},'dt',steps(:),'errors',errors,'calls',calls,'cold_seconds',cold, ...
                  'median_seconds',median(times,3),'seconds',times,'metadata',platform_info());
end

function value = oscillator(time,state)
  value = [state(2);-state(1)];
end
