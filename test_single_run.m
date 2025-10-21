% TEST_SINGLE_RUN - Quick test of DR-SMOTE implementation
% This script runs a single test to verify the code works correctly

clear all;
close all;
clc;

fprintf('========================================\n');
fprintf('DR-SMOTE Single Run Test\n');
fprintf('========================================\n\n');

%% Load a small dataset for testing
fprintf('Loading dataset...\n');
try
    [X, Y, dataset_name] = load_dataset('data/Flags/flags.arff');
    fprintf('Successfully loaded: %s\n', dataset_name);
    fprintf('  Samples: %d, Features: %d, Labels: %d\n\n', ...
        size(X, 1), size(X, 2), size(Y, 2));
catch e
    fprintf('Error loading dataset: %s\n', e.message);
    return;
end

%% Simple train-test split (70-30)
fprintf('Splitting data (70%% train, 30%% test)...\n');
num_samples = size(X, 1);
num_train = floor(0.7 * num_samples);

indices = randperm(num_samples);
train_indices = indices(1:num_train);
test_indices = indices(num_train+1:end);

train_X = X(train_indices, :);
train_Y = Y(train_indices, :);
test_X = X(test_indices, :);
test_Y = Y(test_indices, :);

fprintf('  Training samples: %d\n', size(train_X, 1));
fprintf('  Testing samples: %d\n\n', size(test_X, 1));

%% Test each classifier
classifiers = [1, 2, 3];
classifier_names = {'BR', 'MLKNN', 'CC'};

for c = 1:length(classifiers)
    fprintf('----------------------------------------\n');
    fprintf('Testing Classifier: %s\n', classifier_names{c});
    fprintf('----------------------------------------\n');
    
    try
        tic;
        [MacF1, MicF1] = DRSMOTE(train_X, train_Y, test_X, test_Y, classifiers(c));
        elapsed = toc;
        
        fprintf('Success!\n');
        fprintf('  MacroF1: %.4f\n', MacF1);
        fprintf('  MicroF1: %.4f\n', MicF1);
        fprintf('  Time: %.2f seconds\n\n', elapsed);
        
    catch e
        fprintf('Error: %s\n', e.message);
        fprintf('Stack trace:\n');
        for i = 1:length(e.stack)
            fprintf('  %s (line %d)\n', e.stack(i).name, e.stack(i).line);
        end
        fprintf('\n');
    end
end

fprintf('========================================\n');
fprintf('Test completed!\n');
fprintf('========================================\n');

