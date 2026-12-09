function result = benchmark_fractals(sizes,max_iter,repeats)
  if nargin < 1, sizes = [48,128,512]; end
  if nargin < 2, max_iter = 100; end
  if nargin < 3, repeats = 3; end
  validateattributes(sizes,{'numeric'},{'vector','integer','>=',2,'<=',4096,'nonempty'});
  validateattributes(repeats,{'numeric'},{'scalar','integer','positive','<=',30});
  methods = {'scalar','vectorized','active'};
  times = NaN(numel(sizes),numel(methods),repeats);
  cold = times(:,:,1);
  pixel_errors = cold;
  bounds = [-2.2,0.8,-1.4,1.4];
  for index = 1:numel(sizes)
    reference = mandelbrot(bounds,sizes(index),max_iter,struct('method','active','block_rows',16));
    for method = 1:numel(methods)
      if method==1 && sizes(index)>192, continue; end
      options = struct('method',methods{method},'block_rows',64);
      run = mandelbrot(bounds,sizes(index),max_iter,options);
      cold(index,method) = run.runtime;
      for repeat = 1:repeats
        run = mandelbrot(bounds,sizes(index),max_iter,options);
        times(index,method,repeat) = run.runtime;
      end
      pixel_errors(index,method) = nnz(run.iterations~=reference.iterations);
    end
  end
  medians = median(times,3);
  result = struct('methods',{methods},'sizes',sizes(:),'max_iter',max_iter,'pixel_errors',pixel_errors, ...
                  'cold_seconds',cold,'median_seconds',medians,'seconds',times,'speedup',medians(:,1)./medians, ...
                  'iteration_image_bytes',2*sizes(:).^2,'metadata',platform_info());
end
