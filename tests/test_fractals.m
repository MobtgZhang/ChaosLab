function test_fractals()
  bounds = [-2,2,-1,1];
  reference = mandelbrot(bounds,[11,9],40,struct('method','scalar','smooth',true));
  assert(reference.iterations(5,6)==0 && reference.iterations(5,end)>0);
  for method = {'active','vectorized'}
    result = mandelbrot(bounds,[11,9],40,struct('method',method{1},'block_rows',3,'smooth',true));
    assert(isequal(result.iterations,reference.iterations));
    assert(result.smooth,reference.smooth,1e-5);
  end
  result = julia(0,[-2,2,-2,2],9,35);
  assert(result.iterations(5,5)==0 && result.iterations(5,9)==1);
  image = burning_ship(bounds,9,35);
  assert(isequal(size(image.iterations),[9,9]));
  result = newton_fractal([-2,2,-2,2],17,50);
  assert(result.labels(9,13)==1 && result.labels(9,9)==4);
  assert(all(ismember(1:3,unique(result.labels))));
  curve = lsystem('F',{'F','F+F--F+F'},2,pi/3);
  assert(size(curve.segments,1)==16);
  assert(curve.segments(end,3:4),[9,0],1e-12);
  fail('lsystem("F]",cell(0,2),0,1)','Unbalanced');
  matrices = repmat(eye(2)/2,1,1,3);
  parameters = {matrices,[0,0.5,0;0,0,0.5],[1,1,1],30000,7};
  points = ifs(parameters{:});
  assert(isequal(points,ifs(parameters{:})));
  estimate = box_dimension(points,2.^-(2:6));
  assert(estimate.values,log(3)/log(2),0.05);
  correlation = correlation_dimension(linspace(0,1,501)',[0.019,0.039,0.079,0.159],0);
  assert(strcmp(correlation.status,'success'));
  assert(correlation.values,1,0.06);
end
