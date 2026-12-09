function test_jacobian()
  ids = model_registry();
  for index = 1:numel(ids)
    model = model_registry(ids{index});
    if strcmp(model.type,'continuous')
      fun = @(x) model.f(0.27,x,model.params);
      analytical = model.jacobian(0.27,model.x0,model.params);
    else
      fun = @(x) model.map(x,model.params);
      analytical = model.jacobian(model.x0,model.params);
    end
    finite_diff = numerical_jacobian(fun,model.x0);
    assert(all(isfinite(analytical(:))));
    assert(norm(analytical-finite_diff,inf)/max(1,norm(finite_diff,inf)) < 1e-5,ids{index});
  end
  torus = model_registry('standard_map');
  for angle = linspace(0,2*pi,15)
    assert(det(torus.jacobian([angle;1],5)),1,1e-12);
  end
  cat = model_registry('arnold_cat_map');
  assert(det(cat.jacobian(cat.x0,[])),1,1e-12);
  tent = model_registry('tent_map');
  assert(isnan(tent.jacobian(0.5,tent.params)));
  chua_model = model_registry('chua');
  assert(isnan(chua_model.jacobian(0,[1;0;0],chua_model.params)(1,1)));
  pendulum = model_registry('double_pendulum');
  state = pendulum.x0+[0.2;0.1;0.7;-0.3];
  derivative = numerical_jacobian(@(x) pendulum.energy(x,pendulum.params),state)*pendulum.f(0,state,pendulum.params);
  assert(derivative,0,1e-8);
end
