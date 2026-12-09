function result = permutation_entropy(series,dimension,delay)
  if nargin < 2, dimension = 3; end
  if nargin < 3, delay = 1; end
  validateattributes(dimension,{'numeric'},{'scalar','integer','>=',2,'<=',10});
  points = delay_embedding(series,delay,dimension);
  [ordered,patterns] = sort(points,2);
  tied = any(diff(ordered,1,2)==0,2);
  [~,~,index] = unique(patterns(~tied,:),'rows');
  if isempty(index)
    entropy = NaN;
    probability = [];
    status = 'no_strict_patterns';
  else
    observed = accumarray(index,1);
    probability = observed/sum(observed);
    entropy = -sum(probability.*log(probability));
    status = 'success';
  end
  result = struct('values',entropy/gammaln(dimension+1),'nats',entropy,'probabilities',probability, ...
                  'ties_excluded',sum(tied),'status',status);
end
