function [time,states,stats] = iterate_map(map,x0,n_iter)
  validateattributes(x0, {'numeric'}, {'vector','nonempty','real','finite'});
  validateattributes(n_iter, {'numeric'}, {'scalar','integer','nonnegative','finite','<=',1e7});
  n_iter = double(n_iter);
  start = tic();
  state = double(x0(:));
  states = zeros(n_iter+1,numel(state));
  states(1,:) = state';
  stats = struct('accepted',0,'rejected',0,'calls',0,'status','success');
  for index = 1:n_iter
    next = map(state);
    stats.calls = index;
    if ~isequal(size(next),size(state)) || ~isreal(next)
      error('ChaosLab:Map','A map must return a real state column.');
    end
    if any(~isfinite(next)), stats.status = 'diverged'; break; end
    state = next;
    states(index+1,:) = state';
    stats.accepted = index;
  end
  time = (0:stats.accepted)';
  states = states(1:numel(time),:);
  stats.runtime = toc(start);
end
