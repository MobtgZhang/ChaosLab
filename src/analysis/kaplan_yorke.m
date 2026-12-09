function dimension = kaplan_yorke(exponents)
  validateattributes(exponents,{'numeric'},{'real','vector','nonempty','nonnan'});
  if any(exponents==Inf), error('ChaosLab:Dimension','Positive infinite exponents are not supported.'); end
  exponents = sort(exponents(:),'descend');
  sums = cumsum(exponents);
  index = find(sums>=0,1,'last');
  if isempty(index), dimension = 0;
  elseif index == numel(exponents), dimension = index;
  else, dimension = index+sums(index)/abs(exponents(index+1)); end
end
