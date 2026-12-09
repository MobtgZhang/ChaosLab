function [result,directory] = run_experiment(id,overrides,output_root,render)
  root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
  if nargin < 2, overrides = struct(); end
  if nargin < 3, output_root = fullfile(root,'results'); end
  if nargin < 4, render = ~isempty(output_root); end
  names = {'lorenz_butterfly_effect','lorenz_spectrum','logistic_period_doubling', ...
           'feigenbaum_constant','solver_convergence','pendulum_energy','fractal_dimensions', ...
           'standard_map_phase_space','phase_reconstruction','chaos_synchronization'};
  ids = arrayfun(@(index) sprintf('E%02d',index),1:numel(names),'UniformOutput',false);
  if nargin == 0, result = ids; directory = ''; return; end
  validateattributes(overrides,{'struct'},{'scalar'});
  selection = find(strcmpi(id,ids) | strcmp(id,names),1);
  if isempty(selection), error('ChaosLab:Experiment','Unknown experiment; use E01 through E10.'); end
  preset = jsondecode(fileread(fullfile(root,'configs','presets','experiments.json')));
  id = ids{selection};
  name = names{selection};
  config = preset.(id);
  keys = fieldnames(overrides);
  for index = 1:numel(keys), config.(keys{index}) = overrides.(keys{index}); end
  if ~isfield(config,'seed'), config.seed = 0; end
  switch id
    case {'E01','E02','E10'}, config = validate_config(model_registry('lorenz'),config);
    case 'E03', config = validate_config(model_registry('logistic_map'),config);
    case 'E06', config = validate_config(model_registry('double_pendulum'),config);
  end
  start = tic();
  data = feval(name,config);
  metadata = platform_info();
  metadata.seed = config.seed;
  result = struct('experiment_id',id,'name',name,'config',config,'data',data, ...
                  'metadata',metadata,'runtime',toc(start),'status','success');
  directory = '';
  if ~isempty(output_root), directory = save_result(result,output_root); end
  if render
    visibility = 'on';
    if ~isempty(directory), visibility = 'off'; end
    fig = figure('visible',visibility,'color','w','position',[60,60,1000,620],'name',result.name, ...
                 'defaultaxesgridcolor',[0.81,0.83,0.86],'defaultaxesgridalpha',1);
    if ~isempty(directory)
      close_fig = onCleanup(@() close(fig));
      toolkit = graphics_toolkit();
      if ~any(strcmp(graphics_toolkit(fig),{'qt','gnuplot'})) && any(strcmp('gnuplot',available_graphics_toolkits()))
        graphics_toolkit(fig,'gnuplot');
        graphics_toolkit('gnuplot');
        restore_toolkit = onCleanup(@() graphics_toolkit(toolkit));
      end
    end
    render_experiment(result,fig);
    if ~isempty(directory)
      export_figure(fig,fullfile(directory,'figure.png'));
      clear close_fig;
    end
  end
end

function render_experiment(result,fig)
  data = result.data;
  switch result.experiment_id
    case 'E01'
      trajectory_axes = subplot(1,2,1,'parent',fig);
      first = plot_attractor(data.first,trajectory_axes);
      hold(trajectory_axes,'on');
      second = plot_attractor(data.second,trajectory_axes);
      set(second,'linestyle','--');
      legend(trajectory_axes,[first,second],{'Reference','Perturbed'},'location','northwest');
      target = subplot(1,2,2,'parent',fig);
      semilogy(target,data.first.time,data.distance,'linewidth',2,'color',[0,0.32,0.63]); grid(target,'on');
      hold(target,'on');
      limits = xlim(target);
      semilogy(target,limits,result.config.threshold*[1,1],'--','linewidth',1,'color',[0.45,0.2,0.2]);
      if isfinite(data.horizon)
        crossing = data.first.time(1)+data.horizon;
        semilogy(target,crossing,result.config.threshold,'o','linewidth',1.2,'color',[0.45,0.2,0.2]);
      end
      xlabel(target,'Time'); ylabel(target,'Euclidean separation'); title(target,'Butterfly effect');
    case 'E02'
      target = subplot(2,1,1,'parent',fig);
      plot_lyapunov(data.spectrum,target);
      target = subplot(2,1,2,'parent',fig);
      plot(target,data.table(:,1),sum(data.table(:,2:end),2)-data.divergence,'linewidth',1.8);
      xlabel(target,'Elapsed time'); ylabel(target,'Exponent sum - divergence'); grid(target,'on');
    case 'E03'
      target = subplot(2,2,1,'parent',fig);
      plot_bifurcation(data.scan,target);
      xlim(target,result.config.range);
      target = subplot(2,2,3,'parent',fig);
      plot(target,data.scan.parameters,data.scan.lyapunov,'linewidth',1.8,'color',[0,0.32,0.63]);
      xlim(target,result.config.range); xlabel(target,'Parameter'); ylabel(target,'Exponent per iteration'); grid(target,'on');
      target = subplot(2,2,[2 4],'parent',fig);
      grid_x = linspace(0,1,300);
      plot(target,grid_x,grid_x,'--','linewidth',1,'color',[0.4,0.4,0.4]);
      hold(target,'on');
      plot(target,grid_x,result.config.cobweb_r*grid_x.*(1-grid_x),'-','linewidth',1.8,'color',[0,0.32,0.63]);
      values = data.cobweb.states;
      xx = reshape([values(1:end-1)';values(1:end-1)';values(2:end)'],[],1);
      yy = reshape([values(1:end-1)';values(2:end)';values(2:end)'],[],1);
      plot(target,xx,yy,'-','linewidth',1.4,'color',[0.70,0.26,0.04]); axis(target,[0,1,0,1]);
      title(target,sprintf('Cobweb at r = %.4g',result.config.cobweb_r)); xlabel(target,'x_n'); ylabel(target,'x_{n+1}');
    case 'E04'
      target = axes('parent',fig);
      reference = plot(target,[3,numel(data.periods)],[4.669201609,4.669201609],':', ...
                       'linewidth',1,'color',[0.4,0.4,0.4]);
      hold(target,'on');
      curves = plot(target,3:numel(data.periods),data.ratios,'o-','linewidth',1.8,'color',[0,0.32,0.63], ...
                    3:numel(data.critical),data.critical_ratios,'s--','linewidth',1.8,'color',[0.70,0.26,0.04]);
      legend(target,[curves(:);reference],{'Superstable','Flip bifurcation','Reference'},'location','northeast');
      xlabel(target,'Level'); ylabel(target,'Ratio of successive gaps'); grid(target,'on');
    case 'E05'
      target = subplot(1,2,1,'parent',fig);
      loglog(target,data.steps,data.errors,'o-','linewidth',1.8);
      legend(target,data.methods,'location','northwest');
      xlabel(target,'Step size'); ylabel(target,'Absolute endpoint error'); grid(target,'on');
      target = subplot(1,2,2,'parent',fig);
      loglog(target,data.adaptive(:,1),data.adaptive(:,2),'s-','linewidth',1.8);
      xlabel(target,'Relative tolerance'); ylabel(target,'RK45 endpoint error'); grid(target,'on');
    case 'E06'
      for index = 1:2
        target = subplot(2,1,index,'parent',fig);
        plot(target,data.traces{index,1}(:,1),data.traces{index,1}(:,2),'linewidth',1.6, ...
             data.traces{index,2}(:,1),data.traces{index,2}(:,2),'--','linewidth',1.6);
        legend(target,data.methods,'interpreter','none','location','northeast');
        xlabel(target,'Time'); ylabel(target,'Normalized energy error');
        title(target,sprintf('Step size %.4g',result.config.dt/2^(index-1)));
      end
    case 'E07'
      plot_fractal(data.image,subplot(2,2,[1 3],'parent',fig));
      target = subplot(2,2,2,'parent',fig);
      plot_phase_space(data.points,target); axis(target,'equal'); title(target,'Sierpinski IFS');
      target = subplot(2,2,4,'parent',fig);
      hold(target,'on');
      styles = {'o-','s--','^-.'};
      colors = [0,0.32,0.63;0.70,0.26,0.04;0.10,0.42,0.29];
      for index = 1:numel(data.fits)
        history = data.fits{index}.history;
        style = mod(index-1,numel(styles))+1;
        plot(target,-log(history(:,1)),log(history(:,2)),styles{style},'linewidth',1.8, ...
             'color',colors(style,:),'displayname',sprintf('N = %d',result.config.counts(index)));
      end
      labels = legend(target,'show');
      set(labels,'location','northwest');
      xlabel(target,'log(1 / scale)'); ylabel(target,'log(occupied boxes)');
    case 'E08'
      for index = 1:numel(data.strengths)
        target = subplot(ceil(numel(data.strengths)/3),min(3,numel(data.strengths)),index,'parent',fig);
        plot_phase_space(reshape(data.points(:,index,:),[],2),target);
        axis(target,[0,2*pi,0,2*pi]); xlabel(target,'Angle'); ylabel(target,'Momentum');
        title(target,sprintf('Standard map: K = %g',data.strengths(index)));
      end
    case 'E09'
      for index = 1:3
        ax = subplot(2,3,index,'parent',fig);
        plot_phase_space(data.analysis{index}.points,ax); title(ax,data.labels{index});
        ax = subplot(2,3,index+3,'parent',fig);
        history = data.analysis{index}.exponent.history;
        plot(ax,history(:,1),history(:,2),'linewidth',1.8);
        xlabel(ax,'Horizon'); ylabel(ax,'Mean log distance');
      end
    case 'E10'
      target = axes('parent',fig);
      hold(target,'on');
      for index = 1:numel(data.runs)
        run = data.runs{index};
        plot(target,run.time,max(run.error,eps),'linewidth',1.8,'displayname',sprintf('K = %g',data.gains(index)));
      end
      labels = legend(target,'show');
      set(labels,'location','northeast'); set(target,'yscale','log');
      xlabel(target,'Time'); ylabel(target,'Synchronization error'); grid(target,'on');
  end
end
