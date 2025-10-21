function result = concur(vector, num_copies)
% CONCUR - Creates a matrix by replicating a column vector
%
% Syntax:
%   result = concur(vector, num_copies)
%
% Description:
%   This function replicates a column vector horizontally num_copies times
%   Used in MLKNN for efficient distance computation
%
% Inputs:
%   vector - A column vector (n x 1)
%   num_copies - Number of times to replicate the vector horizontally
%
% Output:
%   result - A matrix (n x num_copies) with replicated vector

result = repmat(vector, 1, num_copies);

end

