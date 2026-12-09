function test_models()
  cwd = pwd();
  original_lu = which('lu');
  registry = model_registry();
  assert(numel(registry)==15 && numel(unique(registry))==15);
  for index = 1:numel(registry)
    model = model_registry(registry{index});
    assert(strcmp(model.id,registry{index}));
    assert(model.dimension==numel(model.state_names));
    run = simulate(model,struct('tspan',[0,0.1],'n_iter',6,'n_transient',1));
    assert(strcmp(run.status,'success') && all(isfinite(run.states(:))));
    assert(run.states(1,:)',model.x0);
  end
  assert(strcmp(original_lu,which('lu')) && strcmp(cwd,pwd()));
  system = model_registry('lorenz');
  assert(system.f(0,[1;1;1],system.params),[0;26;-5/3],1e-12);
  forced = model_registry('duffing');
  assert(norm(forced.f(0,[0;0],forced.params)-forced.f(pi,[0;0],forced.params))>0.1);
  root = equilibrium('lorenz',[8;8;26]);
  assert(root.state,[sqrt(72);sqrt(72);27],1e-9);
  assert(strcmp(root.status,'success') && strcmp(root.stability.classification,'unstable'));
  root = equilibrium('logistic_map',0.7,2.8);
  assert(root.state,1-1/2.8,1e-10);
  assert(strcmp(root.stability.classification,'asymptotically_stable'));
  assert(strcmp(stability('logistic_map',2/3,3).classification,'inconclusive'));
  fail('simulate("logistic_map",struct("params",4.1))','outside the model domain');
  fail('simulate("lorenz",struct("x0",[1;NaN;3]))','finite');
  fail('simulate("lorenz",struct("solver","not_a_solver"))','Unknown continuous solver');
  fail('equilibrium("duffing")','autonomous');
end
