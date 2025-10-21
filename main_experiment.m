% MAIN_EXPERIMENT - Reproduce DR-SMOTE paper experiments
% 
% This script performs 5-fold cross-validation repeated 20 times (100 runs total)
% on multiple datasets with 3 classifiers: BR, MLKNN, and CC
%
% Paper: "A diversity and reliability-enhanced synthetic minority 
%         oversampling technique for multi-label learning"

clear all;
close all;
clc;

fprintf('========================================\n');
fprintf('DR-SMOTE Experiment Reproduction\n');
fprintf('========================================\n\n');

%% Configuration
num_folds = 5;          % 5-fold cross-validation
num_repeats = 20;       % Repeat 20 times (total 100 runs)
classifiers = [1, 2, 3]; % 1=BR, 2=MLKNN, 3=CC
classifier_names = {'BR', 'MLKNN', 'CC'};

%% Dataset paths
datasets = {
    'data/Image.mat'
    'data/CHD_49/CHD_49.mat'
    'data/Emotions/emotions.arff'
    'data/Flags/flags.arff'
    'data/foodtruck/foodtruck.arff'
    'data/Genbase/genbase.arff'
    'data/Yeast/yeast.arff'
    'data/water-quality-nom.arff'
    'data/CAL500/CAL500.arff'
};

%% Initialize results storage
% Structure: results{dataset_idx}{classifier_idx} = [MacroF1_values; MicroF1_values]
num_datasets = length(datasets);
num_classifiers = length(classifiers);
results_MacF1 = cell(num_datasets, num_classifiers);
results_MicF1 = cell(num_datasets, num_classifiers);

% Store dataset names
dataset_names = cell(num_datasets, 1);

%% Main experiment loop
for d = 1:num_datasets
    fprintf('\n========================================\n');
    fprintf('Processing Dataset %d/%d\n', d, num_datasets);
    fprintf('========================================\n');
    
    % Load dataset
    try
        [X, Y, dataset_name] = load_dataset(datasets{d});
        dataset_names{d} = dataset_name;
    catch e
        fprintf('Error loading dataset %s: %s\n', datasets{d}, e.message);
        continue;
    end
    
    % Get dataset info
    [num_samples, num_features] = size(X);
    [~, num_labels] = size(Y);
    
    fprintf('Dataset: %s\n', dataset_name);
    fprintf('  Samples: %d, Features: %d, Labels: %d\n', ...
        num_samples, num_features, num_labels);
    
    % Test each classifier
    for c = 1:num_classifiers
        classifier = classifiers(c);
        classifier_name = classifier_names{c};
        
        fprintf('\n  Classifier: %s\n', classifier_name);
        fprintf('  Progress: ');
        
        % Storage for this combination
        MacF1_values = zeros(num_repeats * num_folds, 1);
        MicF1_values = zeros(num_repeats * num_folds, 1);
        
        run_idx = 0;
        
        % Repeat experiments
        for repeat = 1:num_repeats
            % Random permutation for this repeat
            rng(repeat); % Set seed for reproducibility
            indices = randperm(num_samples);
            
            % 5-fold cross-validation
            for fold = 1:num_folds
                run_idx = run_idx + 1;
                
                % Display progress
                if mod(run_idx, 10) == 0
                    fprintf('%d ', run_idx);
                end
                
                % Split data
                test_start = floor((fold-1) * num_samples / num_folds) + 1;
                test_end = floor(fold * num_samples / num_folds);
                
                test_indices = indices(test_start:test_end);
                train_indices = indices([1:test_start-1, test_end+1:end]);
                
                train_X = X(train_indices, :);
                train_Y = Y(train_indices, :);
                test_X = X(test_indices, :);
                test_Y = Y(test_indices, :);
                
                % Run DR-SMOTE with classifier
                try
                    [MacF1, MicF1] = DRSMOTE(train_X, train_Y, test_X, test_Y, classifier);
                    
                    MacF1_values(run_idx) = MacF1;
                    MicF1_values(run_idx) = MicF1;
                    
                catch e
                    fprintf('\n    Error in run %d: %s\n', run_idx, e.message);
                    MacF1_values(run_idx) = NaN;
                    MicF1_values(run_idx) = NaN;
                end
            end
        end
        
        fprintf('Done!\n');
        
        % Store results
        results_MacF1{d, c} = MacF1_values;
        results_MicF1{d, c} = MicF1_values;
        
        % Compute statistics
        valid_MacF1 = MacF1_values(~isnan(MacF1_values));
        valid_MicF1 = MicF1_values(~isnan(MicF1_values));
        
        if ~isempty(valid_MacF1)
            mean_MacF1 = mean(valid_MacF1);
            std_MacF1 = std(valid_MacF1);
            fprintf('  MacroF1: %.4f ± %.4f\n', mean_MacF1, std_MacF1);
        end
        
        if ~isempty(valid_MicF1)
            mean_MicF1 = mean(valid_MicF1);
            std_MicF1 = std(valid_MicF1);
            fprintf('  MicroF1: %.4f ± %.4f\n', mean_MicF1, std_MicF1);
        end
    end
end

%% Display final results table
fprintf('\n\n========================================\n');
fprintf('FINAL RESULTS - MacroF1\n');
fprintf('========================================\n');
fprintf('%-20s', 'Dataset');
for c = 1:num_classifiers
    fprintf(' | %-20s', classifier_names{c});
end
fprintf('\n');
fprintf(repmat('-', 1, 20 + num_classifiers * 23));
fprintf('\n');

for d = 1:num_datasets
    fprintf('%-20s', dataset_names{d});
    for c = 1:num_classifiers
        values = results_MacF1{d, c};
        if ~isempty(values)
            valid_values = values(~isnan(values));
            if ~isempty(valid_values)
                fprintf(' | %.4f ± %.4f', mean(valid_values), std(valid_values));
            else
                fprintf(' | %-20s', 'N/A');
            end
        else
            fprintf(' | %-20s', 'N/A');
        end
    end
    fprintf('\n');
end

fprintf('\n\n========================================\n');
fprintf('FINAL RESULTS - MicroF1\n');
fprintf('========================================\n');
fprintf('%-20s', 'Dataset');
for c = 1:num_classifiers
    fprintf(' | %-20s', classifier_names{c});
end
fprintf('\n');
fprintf(repmat('-', 1, 20 + num_classifiers * 23));
fprintf('\n');

for d = 1:num_datasets
    fprintf('%-20s', dataset_names{d});
    for c = 1:num_classifiers
        values = results_MicF1{d, c};
        if ~isempty(values)
            valid_values = values(~isnan(values));
            if ~isempty(valid_values)
                fprintf(' | %.4f ± %.4f', mean(valid_values), std(valid_values));
            else
                fprintf(' | %-20s', 'N/A');
            end
        else
            fprintf(' | %-20s', 'N/A');
        end
    end
    fprintf('\n');
end

%% Save results to file
timestamp = datestr(now, 'yyyymmdd_HHMMSS');
results_file = sprintf('experiment_results_%s.mat', timestamp);
save(results_file, 'results_MacF1', 'results_MicF1', 'dataset_names', ...
     'classifier_names', 'datasets', 'num_folds', 'num_repeats');

fprintf('\n\nResults saved to: %s\n', results_file);

%% Export to Excel (optional, if available)
try
    excel_file = sprintf('experiment_results_%s.xlsx', timestamp);
    
    % MacroF1 sheet
    header = ['Dataset', classifier_names];
    data_MacF1 = cell(num_datasets, num_classifiers + 1);
    for d = 1:num_datasets
        data_MacF1{d, 1} = dataset_names{d};
        for c = 1:num_classifiers
            values = results_MacF1{d, c};
            if ~isempty(values)
                valid_values = values(~isnan(values));
                if ~isempty(valid_values)
                    data_MacF1{d, c+1} = sprintf('%.4f ± %.4f', ...
                        mean(valid_values), std(valid_values));
                else
                    data_MacF1{d, c+1} = 'N/A';
                end
            else
                data_MacF1{d, c+1} = 'N/A';
            end
        end
    end
    
    % MicroF1 sheet
    data_MicF1 = cell(num_datasets, num_classifiers + 1);
    for d = 1:num_datasets
        data_MicF1{d, 1} = dataset_names{d};
        for c = 1:num_classifiers
            values = results_MicF1{d, c};
            if ~isempty(values)
                valid_values = values(~isnan(values));
                if ~isempty(valid_values)
                    data_MicF1{d, c+1} = sprintf('%.4f ± %.4f', ...
                        mean(valid_values), std(valid_values));
                else
                    data_MicF1{d, c+1} = 'N/A';
                end
            else
                data_MicF1{d, c+1} = 'N/A';
            end
        end
    end
    
    % Write to Excel
    writecell([header; data_MacF1], excel_file, 'Sheet', 'MacroF1');
    writecell([header; data_MicF1], excel_file, 'Sheet', 'MicroF1');
    
    fprintf('Results exported to Excel: %s\n', excel_file);
catch e
    fprintf('Could not export to Excel: %s\n', e.message);
end

fprintf('\n========================================\n');
fprintf('Experiment completed!\n');
fprintf('========================================\n');

