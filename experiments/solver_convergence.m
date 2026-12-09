function data = solver_convergence(config)
  if nargin==0, data = run_experiment('E05',struct(),'',false).data; return; end
  validateattributes(config.steps,{'numeric'},{'vector','positive','real','finite','decreasing'});
  if numel(config.steps)<2, error('ChaosLab:Experiment','At least two step sizes are required.'); end
  rhs = @(time,value) -value;
  methods = {'euler','heun','rk4'};
  errors = zeros(numel(config.steps),numel(methods));
  orders = zeros(1,numel(methods));
  for method = 1:numel(methods)
    for index = 1:numel(config.steps)
      [~,solution,stats] = integrate(rhs,[0,1],1,struct('solver',methods{method},'dt',config.steps(index)));
      if ~strcmp(stats.status,'success'), error('ChaosLab:Experiment','Convergence run failed.'); end
      errors(index,method) = abs(solution(end)-exp(-1));
    end
    fit = polyfit(log(config.steps(:)),log(errors(:,method)),1);
    orders(method) = fit(1);
  end
  adaptive = zeros(numel(config.tolerances),4);
  for index = 1:numel(config.tolerances)
    tol = config.tolerances(index);
    [~,solution,stats] = integrate(rhs,[0,1],1,struct('solver','rk45','dt',1,'rtol',tol,'atol',tol/1000));
    if ~strcmp(stats.status,'success'), error('ChaosLab:Experiment','Adaptive convergence run failed.'); end
    adaptive(index,:) = [tol,abs(solution(end)-exp(-1)),stats.calls,stats.rejected];
  end
  [~,reference] = ode45(rhs,[0,1],1,odeset('RelTol',1e-10,'AbsTol',1e-12));
  data = struct('steps',config.steps(:),'errors',errors,'orders',orders,'adaptive',adaptive,'methods',{methods}, ...
                'ode45_error',abs(reference(end)-exp(-1)), ...
                'table',[config.steps(:),errors],'columns',{{'step','euler_error','heun_error','rk4_error'}}, ...
                'summary',sprintf('Observed orders: Euler %.4f, Heun %.4f, RK4 %.4f. Errors are measured against exp(-1).',orders));
end
