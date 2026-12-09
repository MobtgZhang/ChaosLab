function run_tests(profile)
  if nargin < 1, profile = 'quick'; end
  startup();
  switch profile
    case {'quick','long'}
      groups = {@test_models,@test_jacobian,@test_solvers,@() test_lyapunov(profile), ...
                @test_bifurcation,@test_fractals,@test_reproducibility};
      names = {'models','jacobian','solvers','lyapunov','bifurcation','fractals','reproducibility and extensions'};
    case 'graphics'
      groups = {@graphics_smoke};
      names = {'headless graphics and export'};
    case 'gui'
      groups = {@gui_smoke};
      names = {'Qt workbench'};
    otherwise
      error('ChaosLab:Tests','Unknown test profile.');
  end
  failures = 0;
  for index = 1:numel(groups)
    started = tic();
    try
      groups{index}();
      fprintf('PASS  %-32s %6.2f s\n',names{index},toc(started));
    catch exception
      failures = failures+1;
      fprintf(2,'FAIL  %s: %s\n',names{index},exception.message);
      for frame = 1:numel(exception.stack)
        fprintf(2,'      %s:%d\n',exception.stack(frame).name,exception.stack(frame).line);
      end
    end
  end
  fprintf('%d/%d test groups passed (%s).\n',numel(groups)-failures,numel(groups),profile);
  if failures>0, error('ChaosLab:Tests','Validation failed.'); end
end

function graphics_smoke()
  root = tempname();
  mkdir(root);
  cleanup = onCleanup(@() rmdir(root,'s'));
  toolkit = graphics_toolkit();
  location = run_demo(root);
  assert(strcmp(graphics_toolkit(),toolkit));
  path = fullfile(location,'figure.png');
  assert(isfile(path));
  image = imfinfo(path);
  assert(image.Width>300 && image.Height>200);
  if ~any(strcmp('gnuplot',available_graphics_toolkits())), return; end
  fig = figure('visible','off');
  close_fig = onCleanup(@() close(fig));
  graphics_toolkit(fig,'gnuplot');
  target = axes('parent',fig);
  run = simulate('lorenz',struct('tspan',[0,0.1]));
  handle = animate_trajectory(run,target,struct('stride',5,'delay',0,'frame_dir',root));
  assert(numel(get(handle,'xdata'))==numel(run.time));
  assert(get(handle,'linewidth')>=1.2);
  assert(numel(dir(fullfile(root,'frame-*.png')))==3);
  for extension = {'svg','pdf'}
    destination = export_figure(fig,fullfile(root,['test.',extension{1}]));
    assert(isfile(destination) && dir(destination).bytes>0);
  end
  spectrum = struct('history',[1,0.1;2,0.2],'units','per time');
  curve = plot_lyapunov(spectrum,target);
  assert(get(curve,'linewidth')>=1.6);
  trajectory = plot_phase_space(run.states,target,[1,2],'-');
  assert(get(trajectory,'linewidth')>=1.2);
  points = plot_bifurcation(struct('parameters',[3.2,3.4],'states',[0.6,0.7;0.8,0.9]),target);
  assert(strcmp(get(points,'linestyle'),'none') && get(points,'markersize')==1);
end

function gui_smoke()
  fig = chaoslab('off');
  cleanup = onCleanup(@() close(fig));
  assert(strcmp(graphics_toolkit(fig),'qt'));
  duration = findobj(fig,'tag','chaoslab_duration');
  set(duration,'string','1');
  run = findobj(fig,'tag','chaoslab_run');
  status = findobj(fig,'tag','chaoslab_status');
  feval(get(run,'callback'),run,[]);
  assert(~isempty(strfind(get(status,'string'),'success')),get(status,'string'));
  workspace = findobj(fig,'tag','chaoslab_workspace');
  set(workspace,'value',3);
  feval(get(workspace,'callback'),workspace,[]);
  feval(get(run,'callback'),run,[]);
  assert(~isempty(strfind(get(status,'string'),'Logistic bifurcation')),get(status,'string'));
  set(workspace,'value',4);
  feval(get(workspace,'callback'),workspace,[]);
  feval(get(run,'callback'),run,[]);
  assert(~isempty(strfind(get(status,'string'),'Mandelbrot')),get(status,'string'));
end
