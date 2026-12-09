function controls = parameter_panel(fig)
  panel = uipanel(fig,'title','Experiment settings','units','normalized','position',[0.015,0.08,0.28,0.9]);
  labels = {'Workspace','Model','Parameters','Initial state','Duration / iterations','Step size','Solver'};
  choices = {{'Dynamics','Lyapunov','Bifurcation','Fractals','Experiments'},model_registry(),[],[],[],[], ...
             {'rk4','rk45','heun','euler','adams_bashforth','backward_euler','implicit_midpoint'}};
  keys = {'workspace','model','params','initial','duration','step','solver'};
  for index = 1:numel(keys)
    row = 0.98-index*0.1;
    uicontrol(panel,'style','text','string',labels{index},'units','normalized', ...
              'horizontalalignment','left','position',[0.05,row+0.041,0.9,0.035]);
    if isempty(choices{index}), style = 'edit'; text = '';
    else, style = 'popupmenu'; text = choices{index}; end
    controls.(keys{index}) = uicontrol(panel,'style',style,'units','normalized','string',text, ...
                                      'tag',['chaoslab_',keys{index}], 'position',[0.05,row,0.9,0.045]);
  end
  buttons = {'run','play','stop','reset','export','save'};
  titles = {'Run','Play / Pause','Stop playback','Reset','Export PNG','Save result'};
  for index = 1:numel(buttons)
    row = 0.20-floor((index-1)/2)*0.06;
    column = 0.05+mod(index-1,2)*0.46;
    controls.(buttons{index}) = uicontrol(panel,'style','pushbutton','units','normalized', ...
                                          'tag',['chaoslab_',buttons{index}], ...
                                          'string',titles{index},'position',[column,row,0.44,0.05]);
  end
end
