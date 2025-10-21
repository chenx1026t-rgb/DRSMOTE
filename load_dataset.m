function [X, Y, dataset_name] = load_dataset(filepath)
% LOAD_DATASET - Loads multi-label datasets from .mat or .arff files
%
% Syntax:
%   [X, Y, dataset_name] = load_dataset(filepath)
%
% Description:
%   This function loads datasets in .mat or .arff format and returns
%   feature matrix X and label matrix Y
%
% Inputs:
%   filepath - Full path to the dataset file (.mat or .arff)
%
% Outputs:
%   X - Feature matrix (num_samples x num_features)
%   Y - Label matrix (num_samples x num_labels), with 0/1 values
%   dataset_name - Name of the dataset
%
% Note:
%   - For .mat files, expects variables named 'data' and 'target'
%   - For .arff files, assumes last columns are labels (need to be determined)
%   - Labels are returned as 0/1 (will be converted to -1/1 inside DRSMOTE)

[~, dataset_name, ext] = fileparts(filepath);

if strcmp(ext, '.mat')
    % Load .mat file
    data_struct = load(filepath);
    
    % Check for standard variable names
    if isfield(data_struct, 'data') && isfield(data_struct, 'target')
        X = data_struct.data;
        Y = data_struct.target;
    elseif isfield(data_struct, 'data') && isfield(data_struct, 'targets')
        X = data_struct.data;
        Y = data_struct.targets;
    elseif isfield(data_struct, 'features') && isfield(data_struct, 'labels')
        X = data_struct.features;
        Y = data_struct.labels;
    else
        % Try to find the variables automatically
        error('Cannot identify feature and label matrices in .mat file');
    end
    
    % Ensure Y has correct dimensions (samples x labels)
    % If Y is (labels x samples), transpose it
    if size(Y, 1) < size(Y, 2) && size(Y, 1) == size(X, 1)
        % Y is already correct: samples x labels
    elseif size(Y, 2) == size(X, 1)
        % Y needs transpose: currently labels x samples
        Y = Y';
    end
    
    % Ensure Y is in {0, 1} format
    if min(Y(:)) < 0
        Y(Y == -1) = 0;
    end
    
elseif strcmp(ext, '.arff')
    % Load .arff file
    [X, Y] = load_arff_file(filepath);
    
else
    error('Unsupported file format. Please use .mat or .arff files.');
end

% Ensure X and Y are double precision
X = double(X);
Y = double(Y);

% Ensure Y contains only 0 and 1
Y(Y ~= 0 & Y ~= 1) = 0;

fprintf('Loaded dataset: %s\n', dataset_name);
fprintf('  Samples: %d, Features: %d, Labels: %d\n', ...
    size(X, 1), size(X, 2), size(Y, 2));

end


function [X, Y] = load_arff_file(filepath)
% Internal function to load ARFF files
% This is a simplified ARFF parser for multi-label datasets

fid = fopen(filepath, 'r');
if fid == -1
    error('Cannot open file: %s', filepath);
end

% Read file content
data_section = false;
data_lines = {};
num_attributes = 0;

while ~feof(fid)
    line = fgetl(fid);
    
    % Skip empty lines and comments
    if isempty(line) || (length(line) > 0 && line(1) == '%')
        continue;
    end
    
    % Convert to lowercase for comparison
    line_lower = lower(strtrim(line));
    
    % Check for @data section
    if strcmp(line_lower, '@data')
        data_section = true;
        continue;
    end
    
    % Count attributes
    if ~data_section && startsWith(line_lower, '@attribute')
        num_attributes = num_attributes + 1;
    end
    
    % Collect data lines
    if data_section && ~isempty(line)
        data_lines{end+1} = line;
    end
end

fclose(fid);

% Parse data lines
num_samples = length(data_lines);
data_matrix = zeros(num_samples, num_attributes);

for i = 1:num_samples
    % Split by comma and parse values
    values = strsplit(data_lines{i}, ',');
    for j = 1:min(length(values), num_attributes)
        val_str = strtrim(values{j});
        % Handle numeric and categorical values
        if ~isempty(val_str)
            num_val = str2double(val_str);
            if ~isnan(num_val)
                data_matrix(i, j) = num_val;
            else
                % Handle categorical values (convert to numeric)
                data_matrix(i, j) = double(val_str(1));
            end
        end
    end
end

% Determine where labels start (heuristic: binary columns at the end)
% For multi-label datasets, labels are typically at the end and binary
label_start = num_attributes;
for j = num_attributes:-1:1
    unique_vals = unique(data_matrix(:, j));
    % Check if column is binary (0/1 or similar)
    if length(unique_vals) <= 2 && all(ismember(unique_vals, [0, 1, -1]))
        label_start = j;
    else
        break;
    end
end

% If we couldn't determine label columns, assume last 20% are labels
if label_start == num_attributes
    label_start = max(1, floor(num_attributes * 0.8) + 1);
end

X = data_matrix(:, 1:label_start-1);
Y = data_matrix(:, label_start:end);

% Ensure Y is in {0, 1} format
if min(Y(:)) < 0
    Y(Y == -1) = 0;
end

end

