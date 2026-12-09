function result = recurrence(points,threshold,theiler,min_line)
  if nargin < 3, theiler = 0; end
  if nargin < 4, min_line = 2; end
  validateattributes(points,{'numeric'},{'2d','real','finite','nonempty'});
  validateattributes(threshold,{'numeric'},{'scalar','real','nonnegative','finite','<=',sqrt(realmax)});
  validateattributes(theiler,{'numeric'},{'scalar','integer','nonnegative','finite'});
  validateattributes(min_line,{'numeric'},{'scalar','integer','positive','finite'});
  count = size(points,1);
  if count>5000 || theiler>=count-1, error('ChaosLab:Recurrence','No admissible pairs or sample budget exceeded.'); end
  matrix = false(count);
  recurrences = 0;
  line_points = 0;
  for diagonal = theiler+1:count-1
    difference = points(1:end-diagonal,:)-points(1+diagonal:end,:);
    line = sum(difference.^2,2)<=threshold^2;
    rows = find(line);
    matrix(rows+(rows+diagonal-1)*count) = true;
    boundaries = diff([false;line;false]);
    lengths = find(boundaries==-1)-find(boundaries==1);
    recurrences = recurrences+numel(rows);
    line_points = line_points+sum(lengths(lengths>=min_line));
  end
  eligible = (count-theiler-1)*(count-theiler)/2;
  result = struct('matrix',matrix|matrix','rate',recurrences/eligible,'determinism',line_points/recurrences, ...
                  'pairs',eligible,'theiler',theiler,'threshold',threshold,'min_line',min_line);
end
