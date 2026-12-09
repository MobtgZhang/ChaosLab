function fig = chaoslab(visibility)
  if nargin < 1, visibility = 'on'; end
  if ~any(strcmp('qt',available_graphics_toolkits()))
    error('ChaosLab:GUI','The workbench needs Octave with Qt (use octave --gui, not octave-cli).');
  end
  graphics_toolkit('qt');
  fig = figure('name','ChaosLab Research Workspace','numbertitle','off','menubar','none', ...
               'position',[80,100,1090,680],'color',[0.95,0.96,0.98],'visible',visibility);
  graphics_toolkit(fig,'qt');
  dashboard(fig);
end
