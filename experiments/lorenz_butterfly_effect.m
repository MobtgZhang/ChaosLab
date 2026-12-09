function data = lorenz_butterfly_effect(config)
  if nargin==0, data = run_experiment('E01',struct(),'',false).data; return; end
  validateattributes(config.perturbation,{'numeric'},{'scalar','real','positive','finite'});
  validateattributes(config.threshold,{'numeric'},{'scalar','real','positive','finite'});
  first = simulate('lorenz',config);
  config.x0 = first.config.x0;
  config.x0(1) = config.x0(1)+config.perturbation;
  second = simulate('lorenz',config);
  if ~isequal(first.time,second.time) || ~strcmp(first.status,'success') || ~strcmp(second.status,'success')
    error('ChaosLab:Experiment','Butterfly experiment requires successful integration on a common fixed grid.');
  end
  distance = sqrt(sum((first.states-second.states).^2,2));
  threshold_index = find(distance>=config.threshold,1);
  horizon = NaN;
  if ~isempty(threshold_index), horizon = first.time(threshold_index)-first.time(1); end
  start = find(distance>=10*config.perturbation,1);
  fit = [];
  rate = NaN;
  if ~isempty(start)
    after = find(distance(start:end)>max(100*config.perturbation,0.01) | distance(start:end)==0,1);
    if isempty(after), after = numel(distance)-start+2; end
    fit = (start:start+after-2)';
    if numel(fit)>=10, coefficients = polyfit(first.time(fit),log(distance(fit)),1); rate = coefficients(1); end
  end
  saturation = median(distance(ceil(0.75*numel(distance)):end));
  sensitivity = [first.config.dt,config.perturbation,horizon];
  if isfield(config,'sensitivity') && config.sensitivity
    alternatives = [first.config.dt/2,config.perturbation;first.config.dt,config.perturbation/10];
    for index = 1:size(alternatives,1)
      variant = first.config;
      variant.dt = alternatives(index,1);
      variant.perturbation = alternatives(index,2);
      variant.sensitivity = false;
      comparison = lorenz_butterfly_effect(variant);
      sensitivity(end+1,:) = [alternatives(index,:),comparison.horizon];
    end
  end
  data = struct('first',first,'second',second,'distance',distance,'fit_indices',fit,'rate',rate,'horizon',horizon, ...
                'sensitivity',sensitivity,'sensitivity_columns',{{'dt','perturbation','horizon'}}, ...
                'table',[first.time,first.states,second.states,distance], ...
                'columns',{{'time','x','y','z','perturbed_x','perturbed_y','perturbed_z','distance'}}, ...
                'summary',sprintf('First crossing of distance %.3g: %.4g time units. Local log-distance slope: %.4g; last-quarter median distance: %.4g. Neither measure by itself proves chaos.',config.threshold,horizon,rate,saturation));
end
