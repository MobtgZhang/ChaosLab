function data = standard_map_phase_space(config)
  if nargin==0, data = run_experiment('E08',struct(),'',false).data; return; end
  validateattributes(config.strengths,{'numeric'},{'vector','real','finite','nonempty'});
  validateattributes(config.grid,{'numeric'},{'scalar','integer','>=',2,'<=',40});
  validateattributes(config.n_iter,{'numeric'},{'scalar','integer','positive','finite','<=',10000});
  count = numel(config.strengths);
  if count*config.grid^2*config.n_iter>1e6, error('ChaosLab:Experiment','Phase-space sample budget exceeded.'); end
  model = model_registry('standard_map');
  grid = ((0:config.grid-1)+0.37)*2*pi/config.grid;
  [angle,momentum] = meshgrid(grid);
  points = zeros(numel(angle)*config.n_iter,count,2);
  deviations = zeros(count,1);
  for strength = 1:count
    parameter = config.strengths(strength);
    for index = 1:numel(angle)
      state = [angle(index);momentum(index)];
      [~,orbit] = iterate_map(@(x) model.map(x,parameter),state,config.n_iter);
      rows = (index-1)*config.n_iter+(1:config.n_iter);
      points(rows,strength,:) = reshape(orbit(2:end,:),config.n_iter,1,2);
      deviations(strength) = max(deviations(strength),abs(det(model.jacobian(state,parameter))-1));
    end
  end
  data = struct('points',points,'strengths',config.strengths,'table',[config.strengths(:),deviations], ...
                'columns',{{'K','max_area_error'}}, ...
                'summary',sprintf('Momentum and angle wrap modulo 2 pi. Maximum Jacobian determinant error %.3g on the initial grid.',max(deviations)));
end
