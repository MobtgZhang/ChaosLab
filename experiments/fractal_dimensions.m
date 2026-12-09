function data = fractal_dimensions(config)
  if nargin==0, data = run_experiment('E07',struct(),'',false).data; return; end
  validateattributes(config.counts,{'numeric'},{'vector','integer','positive','nonempty','<=',1e6});
  transforms = repmat(eye(2)/2,1,1,3);
  points = ifs(transforms,[0,0.5,0;0,0,0.5],[1,1,1],max(config.counts),config.seed);
  estimates = zeros(size(config.counts(:)));
  fits = cell(size(estimates));
  for index = 1:numel(estimates)
    fits{index} = box_dimension(points(1:config.counts(index),:),config.scales,config.fit_indices);
    estimates(index) = fits{index}.values;
  end
  image = mandelbrot([-2.2,0.8,-1.35,1.35],[600,540],160,struct('smooth',true));
  data = struct('points',points,'fits',{fits},'image',image,'values',estimates, ...
                'table',[config.counts(:),estimates],'columns',{{'sample_count','box_dimension'}}, ...
                'summary',sprintf('Sierpinski box-counting estimates [%s]; theoretical %.6f. Grid alignment and the fit window affect finite-sample estimates.',sprintf(' %.6f',estimates),log(3)/log(2)));
end
