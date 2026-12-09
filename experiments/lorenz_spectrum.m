function data = lorenz_spectrum(config)
  if nargin==0, data = run_experiment('E02',struct(),'',false).data; return; end
  model = model_registry('lorenz');
  config = validate_config(model,config);
  spectrum = lyapunov_spectrum(model,config);
  if ~strcmp(spectrum.status,'success'), error('ChaosLab:Experiment','Lorenz spectrum failed: %s',spectrum.status); end
  divergence = -config.params(1)-1-config.params(3);
  dimension = kaplan_yorke(spectrum.values);
  finer = [];
  if config.compare_dt>0
    fine_config = config;
    fine_config.dt = config.compare_dt;
    finer = lyapunov_spectrum(model,fine_config);
    if ~strcmp(finer.status,'success'), error('ChaosLab:Experiment','Step sensitivity run failed: %s',finer.status); end
  end
  summary = sprintf('Finite-time spectrum [%s]; sum minus divergence %.6g; KY dimension %.6g.', ...
                    sprintf(' %.6g',spectrum.values),sum(spectrum.values)-divergence,dimension);
  if ~isempty(finer), summary = sprintf('%s Comparison at dt=%.5g: [%s].',summary,config.compare_dt,sprintf(' %.6g',finer.values)); end
  data = struct('spectrum',spectrum,'finer',finer,'dimension',dimension,'divergence',divergence, ...
                'table',spectrum.history,'columns',{{'elapsed','exponent_1','exponent_2','exponent_3'}},'summary',summary);
end
