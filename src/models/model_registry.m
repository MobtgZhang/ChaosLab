function model = model_registry(id, name, kind)
  if nargin == 3
    model = complete_model(id, name, kind);
    return;
  end
  flows = {'lorenz','rossler','chen','lu','chua','duffing','van_der_pol','double_pendulum','thomas'};
  maps = {'logistic_map','henon_map','tent_map','standard_map','ikeda_map','arnold_cat_map'};
  if nargin == 0
    model = [flows,maps];
  elseif ischar(id) && any(strcmp(id,flows))
    root = fileparts(mfilename('fullpath'));
    entry = pwd();
    restore = onCleanup(@() cd(entry));
    cd(fullfile(root,'continuous'));
    model = complete_model(feval(id),id,'continuous');
  elseif ischar(id) && any(strcmp(id,maps))
    model = feval(id);
  else
    error('ChaosLab:Model','Unknown model identifier. Call model_registry() to list models.');
  end
end

function model = complete_model(model,id,kind)
  model.id = id;
  model.type = kind;
  model.dimension = numel(model.x0);
  if ~isfield(model,'valid'), model.valid = @(p) true; end
  if ~isfield(model,'valid_state'), model.valid_state = @(x) true; end
  if ~isfield(model,'autonomous'), model.autonomous = true; end
  model.analytic_jacobian = isfield(model,'jacobian');
  if ~model.analytic_jacobian
    if strcmp(kind,'continuous')
      rhs = model.f;
      model.jacobian = @(time,x,p) numerical_jacobian(@(state) rhs(time,state,p),x);
    else
      map = model.map;
      model.jacobian = @(x,p) numerical_jacobian(@(state) map(state,p),x);
    end
  end
end
