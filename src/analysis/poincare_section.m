function section = poincare_section(trajectory,event,direction)
  if nargin < 3, direction = 0; end
  if ~isscalar(direction) || ~ismember(direction,[-1,0,1])
    error('ChaosLab:Section','Direction must be -1, 0 or 1.');
  end
  time = trajectory.time(:);
  states = trajectory.states;
  if isnumeric(event)
    validateattributes(event,{'numeric'},{'scalar','real','finite','positive'});
    samples = (ceil(time(1)/event):floor(time(end)/event))'*event;
    samples = samples(samples>time(1) & samples<=time(end));
    if isempty(samples), values = zeros(0,size(states,2));
    else, values = interp1(time,states,samples,'linear'); end
    section = struct('time',samples,'states',values,'residual',NaN(size(samples)));
    return;
  end
  levels = zeros(size(time));
  for index = 1:numel(time), levels(index) = event(time(index),states(index,:)'); end
  if any(~isfinite(levels)) || ~isreal(levels), error('ChaosLab:Section','Nonfinite or complex event value.'); end
  left = levels(1:end-1);
  right = levels(2:end);
  hit = find((direction>=0 & left<0 & right>0) | (direction<=0 & left>0 & right<0));
  at_zero = find(left~=0 & right==0);
  last_zero = find(left==0 & right~=0);
  zero_index = 1;
  include = false(size(at_zero));
  for index = 1:numel(at_zero)
    before = at_zero(index);
    while zero_index<=numel(last_zero) && last_zero(zero_index)<before, zero_index = zero_index+1; end
    crossing_direction = -sign(levels(before));
    if zero_index==numel(last_zero)+1 || sign(levels(last_zero(zero_index)+1))==crossing_direction
      include(index) = direction==0 || direction==crossing_direction;
    end
  end
  hit = sort([hit;at_zero(include)]);
  weight = -levels(hit)./(levels(hit+1)-levels(hit));
  section.time = time(hit)+weight.*(time(hit+1)-time(hit));
  section.states = states(hit,:)+weight.*(states(hit+1,:)-states(hit,:));
  section.residual = zeros(size(hit));
  for index = 1:numel(hit)
    section.residual(index) = abs(event(section.time(index),section.states(index,:)'));
  end
end
