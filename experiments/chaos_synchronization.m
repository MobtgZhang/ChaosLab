function data = chaos_synchronization(config)
  if nargin==0, data = run_experiment('E10',struct(),'',false).data; return; end
  validateattributes(config.gains,{'numeric'},{'vector','real','finite','nonnegative','nonempty'});
  validateattributes(config.threshold,{'numeric'},{'scalar','real','finite','positive'});
  results = cell(1,numel(config.gains));
  values = NaN(numel(results),4);
  for index = 1:numel(results)
    run = synchronization('lorenz',config,config.response,config.gains(index));
    if ~strcmp(run.status,'success'), error('ChaosLab:Experiment','Synchronization integration failed.'); end
    results{index} = run;
    last = find(run.error>=config.threshold,1,'last');
    settled = NaN;
    if isempty(last), settled = 0;
    elseif last<numel(run.error), settled = run.time(last+1)-run.time(1); end
    values(index,:) = [config.gains(index),run.error(end),settled,run.cost];
  end
  data = struct('runs',{results},'gains',config.gains,'table',values, ...
                'columns',{{'gain','final_error','settling_time','integrated_squared_input'}}, ...
                'summary',sprintf('Settling uses the last crossing of error %.3g within the finite observation window; NaN means the run did not settle.',config.threshold));
end
