function handle = plot_attractor(result,target)
  if nargin < 2, target = axes('parent',figure('color','w')); end
  data = result.states;
  if isfield(result,'retained'), data = data(result.retained,:); end
  if size(data,2)>=3
    handle = plot3(target,data(:,1),data(:,2),data(:,3),'linewidth',1.3);
    view(target,[-15,17]);
  elseif size(data,2)==2
    handle = plot(target,data(:,1),data(:,2),'linewidth',1.3);
  else
    time = result.time;
    if isfield(result,'retained'), time = time(result.retained); end
    handle = plot(target,time,data,'linewidth',1.8);
  end
  labels = arrayfun(@(index) sprintf('State %d',index),1:size(data,2),'UniformOutput',false);
  if isfield(result,'state_names'), labels = result.state_names; end
  if size(data,2)==1, xlabel(target,'Time / iteration'); ylabel(target,labels{1});
  else, xlabel(target,labels{1}); ylabel(target,labels{2}); end
  if size(data,2)>=3, zlabel(target,labels{3}); end
  if isfield(result,'model_name'), title(target,result.model_name);
  elseif isfield(result,'model_id'), title(target,strrep(result.model_id,'_',' ')); end
  grid(target,'on');
end
