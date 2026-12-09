function directory = run_demo(output_root)
  if nargin < 1, output_root = fullfile(fileparts(mfilename('fullpath')),'results'); end
  startup();
  [~,directory] = run_experiment('E01',struct(),output_root,true);
  fprintf('Lorenz demo: %s\n',directory);
end
