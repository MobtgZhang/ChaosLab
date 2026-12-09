function test_lyapunov(profile)
  if nargin < 1, profile = 'quick'; end
  for initial = [0.1234567,0.12153,0.314159]
    spectrum = lyapunov_max('logistic_map',struct('x0',initial,'n_iter',14000,'n_transient',1000,'qr_interval',7));
    assert(strcmp(spectrum.status,'success'));
    assert(spectrum.values,log(2),0.02);
    assert(spectrum.diagnostics.elapsed==13000);
  end
  singular = lyapunov_spectrum('logistic_map',struct('x0',0.5,'n_iter',50,'n_transient',0));
  assert(singular.values==-Inf && singular.diagnostics.rank_loss);
  undefined = lyapunov_spectrum('tent_map',struct('x0',0.5,'n_iter',50,'n_transient',0));
  assert(strcmp(undefined.status,'nonfinite_tangent') && isnan(undefined.values));
  assert(kaplan_yorke([-1,-2]),0);
  assert(kaplan_yorke([2,1]),2);
  assert(kaplan_yorke([2,0,-Inf]),2);
  assert(kaplan_yorke([1,0,-10]),2.1,1e-14);
  config = struct('tspan',[4,64.03],'transient',5,'dt',0.01,'qr_interval',0.13,'qr_warmup',7);
  spectrum = lyapunov_spectrum('lorenz',config);
  assert(strcmp(spectrum.status,'success'));
  assert(spectrum.diagnostics.elapsed,64.03-9-7*0.13,1e-12);
  assert(spectrum.diagnostics.orthogonality_error<1e-12);
  assert(sum(spectrum.values),-41/3,0.01);
  assert(spectrum.values(1)>0.5);
  if strcmp(profile,'long')
    experiment = run_experiment('E02',struct(),'',false);
    reference = [0.9056,0,-14.5723];
    for candidate = {experiment.data.spectrum,experiment.data.finer}
      fprintf('  Lorenz spectrum: [%.6f %.6f %.6f]\n',candidate{1}.values);
      assert(candidate{1}.values,reference,0.03);
      assert(sum(candidate{1}.values),-41/3,0.01);
      assert(kaplan_yorke(candidate{1}.values),2.0621,0.01);
    end
  end
end
