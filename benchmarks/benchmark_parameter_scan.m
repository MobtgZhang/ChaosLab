function result = benchmark_parameter_scan(sizes,repeats)
  if nargin < 1, sizes = [20,60,120]; end
  if nargin < 2, repeats = 3; end
  validateattributes(sizes,{'numeric'},{'vector','integer','>=',2,'<=',20000,'nonempty'});
  validateattributes(repeats,{'numeric'},{'scalar','integer','positive','<=',30});
  model = model_registry('logistic_map');
  modes = {'scalar','vectorized'};
  options = struct('n_iter',320,'n_transient',256);
  times = zeros(numel(sizes),2,repeats);
  cold = times(:,:,1);
  errors = zeros(numel(sizes),1);
  for index = 1:numel(sizes)
    values = linspace(2.5,4,sizes(index));
    outputs = cell(1,2);
    for mode = 1:2
      model.vectorized_scan = mode==2;
      start = tic();
      parameter_scan(model,options,1,values,64);
      cold(index,mode) = toc(start);
      for repeat = 1:repeats
        start = tic();
        outputs{mode} = parameter_scan(model,options,1,values,64);
        times(index,mode,repeat) = toc(start);
      end
    end
    errors(index) = max(abs(outputs{1}.states(:)-outputs{2}.states(:)));
  end
  medians = median(times,3);
  result = struct('methods',{modes},'sizes',sizes(:),'cold_seconds',cold,'median_seconds',medians, ...
                  'seconds',times,'points_per_second',sizes(:)./medians,'max_state_error',errors, ...
                  'state_output_bytes',8*64*sizes(:),'metadata',platform_info());
end
