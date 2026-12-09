function [next,estimate] = rk45(fun,time,state,step)
  persistent nodes stages weights difference
  if isempty(nodes)
    nodes = [0,1/5,3/10,4/5,8/9,1,1];
    stages = zeros(7,6);
    stages(2,1) = 1/5;
    stages(3,1:2) = [3/40,9/40];
    stages(4,1:3) = [44/45,-56/15,32/9];
    stages(5,1:4) = [19372/6561,-25360/2187,64448/6561,-212/729];
    stages(6,1:5) = [9017/3168,-355/33,46732/5247,49/176,-5103/18656];
    weights = [35/384;0;500/1113;125/192;-2187/6784;11/84;0];
    stages(7,:) = weights(1:6)';
    difference = weights-[5179/57600;0;7571/16695;393/640;-92097/339200;187/2100;1/40];
  end
  slopes = zeros(numel(state),7);
  slopes(:,1) = fun(time,state);
  for stage = 2:7
    slopes(:,stage) = fun(time+nodes(stage)*step,state+step*(slopes(:,1:stage-1)*stages(stage,1:stage-1)'));
  end
  next = state+step*(slopes*weights);
  estimate = step*(slopes*difference);
end
