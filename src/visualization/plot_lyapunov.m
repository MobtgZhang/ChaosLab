function handle = plot_lyapunov(spectrum,target)
  if nargin < 2, target = axes('parent',figure('color','w')); end
  handle = plot(target,spectrum.history(:,1),spectrum.history(:,2:end),'linewidth',1.8);
  xlabel(target,'Elapsed time / iterations');
  ylabel(target,['Exponent (',spectrum.units,')']);
  title(target,'Finite-time Lyapunov exponents');
  grid(target,'on');
end
