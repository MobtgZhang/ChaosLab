function result = lsystem(axiom,rules,depth,angle,step)
  if nargin < 5, step = 1; end
  validateattributes(depth,{'numeric'},{'scalar','integer','nonnegative','<=',30});
  validateattributes(angle,{'numeric'},{'scalar','real','finite'});
  validateattributes(step,{'numeric'},{'scalar','real','finite','positive'});
  if ~ischar(axiom) || size(axiom,1)~=1 || ~iscell(rules) || size(rules,2)~=2
    error('ChaosLab:LSystem','Use a character axiom and a two-column symbol/replacement cell array.');
  end
  for index = 1:size(rules,1)
    if ~ischar(rules{index,1}) || numel(rules{index,1})~=1 || ~ischar(rules{index,2})
      error('ChaosLab:LSystem','Each rule must replace one character with a character string.');
    end
  end
  word = axiom;
  for generation = 1:depth
    parts = num2cell(word);
    for index = 1:size(rules,1)
      hits = find(word==rules{index,1});
      parts(hits) = repmat(rules(index,2),size(hits));
    end
    if sum(cellfun(@numel,parts))>1e6, error('ChaosLab:LSystem','Expansion exceeds symbol budget.'); end
    word = [parts{:}];
  end
  segments = zeros(sum(word=='F'),4);
  stack = zeros(sum(word=='['),3);
  top = 0;
  index = 0;
  cursor = [0,0,0];
  for symbol = word
    switch symbol
      case {'F','f'}
        next = cursor(1:2)+step*[cos(cursor(3)),sin(cursor(3))];
        if symbol=='F', index = index+1; segments(index,:) = [cursor(1:2),next]; end
        cursor(1:2) = next;
      case '+', cursor(3) = cursor(3)+angle;
      case '-', cursor(3) = cursor(3)-angle;
      case '[', top = top+1; stack(top,:) = cursor;
      case ']'
        if top==0, error('ChaosLab:LSystem','Unbalanced branch markers.'); end
        cursor = stack(top,:);
        top = top-1;
    end
  end
  if top~=0, error('ChaosLab:LSystem','Unbalanced branch markers.'); end
  result = struct('word',word,'segments',segments);
end
