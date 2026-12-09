function data = feigenbaum_constant(config)
  if nargin==0, data = run_experiment('E04',struct(),'',false).data; return; end
  validateattributes(config.levels,{'numeric'},{'scalar','integer','>=',4,'<=',11});
  data = feigenbaum(config.levels);
  theoretical = 4.669201609;
  data.table = [data.periods,data.superstable,[NaN;NaN;data.ratios], ...
                [data.critical;NaN],[NaN;NaN;data.critical_ratios;NaN]];
  data.columns = {'period','superstable_r','superstable_ratio','flip_r','flip_ratio'};
  data.summary = sprintf('Final ratios: %.9f (superstable) and %.9f (flip). Superstable absolute reference error: %.3g.', ...
                         data.ratios(end),data.critical_ratios(end),abs(data.ratios(end)-theoretical));
end
