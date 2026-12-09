function model = arnold_cat_map()
  model = struct('name', 'Arnold Cat Map', 'state_names', {{'x','y'}}, ...
                 'parameter_names', {{}}, 'params', [], 'x0', [sqrt(2);sqrt(3)]-1);
  matrix = [2,1;1,1];
  model.map = @(x,p) mod(matrix*x,1);
  model.jacobian = @(x,p) matrix;
  model = model_registry(model, 'arnold_cat_map', 'discrete');
end
