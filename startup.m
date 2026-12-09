function startup()
  root = fileparts(mfilename('fullpath'));
  modules = {'models', 'models/discrete', 'solvers', 'analysis', 'bifurcation', ...
             'fractals', 'timeseries', 'control', 'visualization', 'core', 'utils'};
  paths = cellfun(@(module) fullfile(root, 'src', module), modules, 'UniformOutput', false);
  addpath(paths{:}, fullfile(root, 'app'), fullfile(root, 'experiments'), ...
          fullfile(root, 'benchmarks'), fullfile(root, 'tests'));
end
