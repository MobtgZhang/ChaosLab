function dashboard(fig)
  controls = parameter_panel(fig);
  target = axes('parent',fig,'units','normalized','position',[0.37,0.38,0.53,0.55]);
  details = axes('parent',fig,'units','normalized','position',[0.37,0.12,0.53,0.17]);
  status = uicontrol(fig,'style','text','units','normalized','position',[0.025,0.01,0.94,0.05], ...
                     'tag','chaoslab_status','horizontalalignment','left');
  last_result = [];
  current_result = [];
  playing = false;
  paused = false;
  cancelled = false;
  running = false;
  set(controls.model,'callback',@reset);
  set(controls.reset,'callback',@reset);
  set(controls.run,'callback',@run_selected);
  set(controls.play,'callback',@play);
  set(controls.stop,'callback',@stop);
  set(controls.export,'callback',@export_image);
  set(controls.save,'callback',@save_data);
  set(controls.workspace,'callback',@select_workspace);
  reset();

  function select_workspace(varargin)
    workspace = get(controls.workspace,'value');
    if workspace==3, set(controls.model,'value',10); end
    reset();
  end

  function reset(varargin)
    cancelled = true;
    if running, return; end
    current_result = [];
    last_result = [];
    model = selected_model();
    set(controls.params,'string',strtrim(sprintf('%.9g ',model.params)),'tooltipstring',strjoin(model.parameter_names,', '));
    set(controls.initial,'string',strtrim(sprintf('%.9g ',model.x0)));
    set(controls.step,'string','0.01');
    set(controls.solver,'value',1);
    if strcmp(model.type,'continuous')
      set(controls.duration,'string','30');
      enable = 'on';
    else
      set(controls.duration,'string','1800');
      enable = 'off';
    end
    set([controls.step,controls.solver],'enable',enable);
    reset_axes();
    tell('Ready.');
  end

  function model = selected_model()
    names = get(controls.model,'string');
    model = model_registry(names{get(controls.model,'value')});
  end

  function run_selected(varargin)
    if running || playing, return; end
    running = true;
    try
      tell('Computing...');
      drawnow();
      if ~ishghandle(fig), running = false; return; end
      workspace = get(controls.workspace,'value');
      model = selected_model();
      start = tic();
      if workspace<=3
        config = struct('x0',parse_vector(controls.initial),'params',parse_vector(controls.params));
        duration = str2double(get(controls.duration,'string'));
        if strcmp(model.type,'continuous')
          config.tspan = [0,duration];
          config.dt = str2double(get(controls.step,'string'));
          choices = get(controls.solver,'string');
          config.solver = choices{get(controls.solver,'value')};
          config.max_steps = 50000;
          if duration/config.dt>50000, error('ChaosLab:GUI','Reduce the duration or increase the step size.'); end
        else
          config.n_iter = duration;
          config.n_transient = floor(duration/5);
          if duration>50000, error('ChaosLab:GUI','GUI runs are limited to 50,000 iterations.'); end
        end
      end
      reset_axes();
      current_result = [];
      last_result = [];
      switch workspace
        case 1
          run = simulate(model,config);
          plot_attractor(run,target);
          plot(details,run.time,run.states(:,1),'linewidth',1.8);
          xlabel(details,'Time / iteration'); ylabel(details,'State 1');
          last_result = run;
          current_result = run;
          message = sprintf('%s | %d samples | %s',model.name,numel(run.time),run.status);
        case 2
          if strcmp(model.type,'continuous'), config.transient = duration/5; end
          spectrum = lyapunov_spectrum(model,config);
          plot_lyapunov(spectrum,target);
          if strcmp(spectrum.status,'success'), dimension = kaplan_yorke(spectrum.values); else, dimension = NaN; end
          message = sprintf('%s | KY = %.4g | %s',mat2str(spectrum.values,4),dimension,spectrum.status);
        case 3
          if ~strcmp(model.id,'logistic_map'), error('ChaosLab:GUI','Select Logistic Map for this workspace.'); end
          scan = parameter_scan(model,config,1,linspace(2.5,4,501),100);
          plot_bifurcation(scan,target);
          plot(details,scan.parameters,scan.lyapunov,'linewidth',1.6);
          xlabel(details,'Parameter r'); ylabel(details,'Exponent');
          message = 'Logistic bifurcation scan';
        case 4
          plot_fractal(mandelbrot(),target);
          message = 'Mandelbrot finite escape-time image';
        case 5
          ids = run_experiment();
          [selection,accepted] = listdlg('liststring',ids,'selectionmode','single','name','Run experiment');
          if ~accepted, tell('Ready.'); running = false; return; end
          last_result = run_experiment(ids{selection},struct(),'',true);
          message = [ids{selection},' opened in a separate figure'];
      end
      tell(sprintf('%s | %.2f s',message,toc(start)));
    catch exception
      tell(exception.message);
    end
    running = false;
  end

  function values = parse_vector(handle)
    text = strtrim(get(handle,'string'));
    if isempty(text), values = []; return; end
    values = str2double(strsplit(text,{' ',',',';','\t'}));
  end

  function reset_axes()
    colorbar(target,'off');
    cla(target,'reset');
    cla(details,'reset');
  end

  function tell(message)
    if ishghandle(status), set(status,'string',message); end
  end

  function play(varargin)
    if isempty(current_result) || running, return; end
    if playing, paused = ~paused; return; end
    cancelled = false;
    paused = false;
    playing = true;
    try
      animate_trajectory(current_result,target,struct('cancel',@() playback_cancelled(),'paused',@() playback_paused()));
    catch exception
      tell(exception.message);
    end
    playing = false;
  end

  function stop(varargin)
    cancelled = true;
  end

  function value = playback_cancelled()
    value = cancelled;
  end

  function value = playback_paused()
    value = paused;
  end

  function export_image(varargin)
    [name,folder] = uiputfile('*.png','Export workspace');
    if isequal(name,0), return; end
    try
      tell(export_figure(fig,fullfile(folder,name)));
    catch exception
      tell(exception.message);
    end
  end

  function save_data(varargin)
    if isempty(last_result), tell('No savable simulation or experiment.'); return; end
    try
      tell(save_result(last_result));
    catch exception
      tell(exception.message);
    end
  end
end
