function path = export_figure(fig,path,dpi)
  if nargin < 3, dpi = 150; end
  validateattributes(dpi,{'numeric'},{'scalar','integer','>=',72,'<=',1200});
  if ~ishghandle(fig) || ~strcmp(get(fig,'type'),'figure'), error('ChaosLab:Export','Expected a figure handle.'); end
  [folder,~,extension] = fileparts(path);
  switch lower(extension)
    case '.png', device = '-dpng';
    case '.svg', device = '-dsvg';
    case '.pdf', device = '-dpdf';
    otherwise, error('ChaosLab:Export','Choose a PNG, SVG or PDF destination.');
  end
  if ~isempty(folder) && ~isfolder(folder), mkdir(folder); end
  set(fig,'paperpositionmode','auto');
  print(fig,path,device,sprintf('-r%d',dpi));
end
