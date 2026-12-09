function result = surrogate_data(series,method,seed,iterations)
  if nargin < 2, method = 'phase'; end
  if nargin < 3, seed = 0; end
  if nargin < 4, iterations = 50; end
  validateattributes(series,{'numeric'},{'vector','real','finite','nonempty'});
  validateattributes(seed,{'numeric'},{'scalar','integer','>=',0,'<',2^32});
  validateattributes(iterations,{'numeric'},{'scalar','integer','positive','<=',1000});
  previous_rng = rng();
  restore = onCleanup(@() rng(previous_rng));
  rng(seed,'twister');
  shape = size(series);
  series = double(series(:));
  count = numel(series);
  spectrum = fft(series);
  amplitude = abs(spectrum);
  switch method
    case 'shuffle'
      surrogate = series(randperm(count));
    case 'phase'
      positive = (2:floor((count+1)/2))';
      spectrum(positive) = amplitude(positive).*exp(2i*pi*rand(numel(positive),1));
      spectrum(count-positive+2) = conj(spectrum(positive));
      surrogate = real(ifft(spectrum));
    case 'iaaft'
      sorted = sort(series);
      surrogate = series(randperm(count));
      for iteration = 1:iterations
        adjusted = real(ifft(amplitude.*exp(1i*angle(fft(surrogate)))));
        [~,order] = sort(adjusted);
        next = surrogate;
        next(order) = sorted;
        if isequal(next,surrogate), break; end
        surrogate = next;
      end
    otherwise, error('ChaosLab:Surrogate','Unknown surrogate method.');
  end
  result = struct('series',reshape(surrogate,shape),'seed',seed,'method',method, ...
                  'relative_spectral_error',norm(abs(fft(surrogate))-amplitude)/max(eps,norm(amplitude)));
end
