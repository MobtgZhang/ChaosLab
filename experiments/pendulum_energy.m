function data = pendulum_energy(config)
  if nargin==0, data = run_experiment('E06',struct(),'',false).data; return; end
  model = model_registry('double_pendulum');
  methods = {'rk4','implicit_midpoint'};
  deviations = zeros(2);
  traces = cell(2);
  for resolution = 1:2
    for method = 1:2
      options = config;
      options.solver = methods{method};
      options.dt = config.dt/2^(resolution-1);
      run = simulate(model,options);
      if ~strcmp(run.status,'success'), error('ChaosLab:Experiment','Energy experiment failed: %s',run.status); end
      energy = arrayfun(@(row) model.energy(run.states(row,:)',run.parameters),(1:numel(run.time))');
      scale = run.parameters(5)*((run.parameters(1)+run.parameters(2))*run.parameters(3)+run.parameters(2)*run.parameters(4));
      offset = (energy-energy(1))/max([abs(energy(1)),scale,eps]);
      deviations(resolution,method) = max(abs(offset));
      traces{resolution,method} = [run.time,offset];
    end
  end
  data = struct('traces',{traces},'maximum',deviations,'methods',{methods}, ...
                'table',[traces{1,1},traces{1,2}(:,2)],'columns',{{'time','rk4_energy_error','midpoint_energy_error'}}, ...
                'summary',sprintf('Max normalized deviations at dt and dt/2: RK4 %.3g / %.3g; canonical implicit midpoint %.3g / %.3g. Symplecticity is not exact energy conservation.',deviations(:)));
end
