% Define dataset paths
datasetPath = fullfile('C:\Users\admin\Documents\MATLAB\images');
preprocessedImagesPath = fullfile('C:\Users\admin\Documents\MATLAB\pre_processed_images');
enhancedImagesPath = fullfile('C:\Users\admin\Documents\MATLAB\enhanced_images');
restoredImagesPath = fullfile('C:\Users\admin\Documents\MATLAB\restored_images');
augmentedImagesPath = fullfile('C:\Users\admin\Documents\MATLAB\augmented_images');
resultsPath = fullfile('C:\Users\admin\Documents\MATLAB\result');

% Preprocess images
preprocessImages(datasetPath, preprocessedImagesPath);

% Enhance images
enhanceImages(preprocessedImagesPath, enhancedImagesPath);

% Restore images
restoreImages(enhancedImagesPath, restoredImagesPath);

% Augment images
augmentImages(restoredImagesPath, augmentedImagesPath);

% Classify images
classifyAndEvaluate(augmentedImagesPath, resultsPath);

function preprocessImages(inputFolderPath, outputFolderPath)
    % Ensure output folder exists
    if ~exist(outputFolderPath, 'dir')
        mkdir(outputFolderPath);
    end
    
    % Get list of image files in the input folder
    imageFiles = dir(fullfile(inputFolderPath, '*.jpg'));
    
    % Process each image
    for i = 1:numel(imageFiles)
        imgPath = fullfile(inputFolderPath, imageFiles(i).name);
        img = imread(imgPath);
        
        % Example preprocessing: Convert to grayscale and histogram equalization
        imgGray = rgb2gray(img);
        imgGray = histeq(imgGray);
        
        % Convert grayscale to RGB
        imgRGB = cat(3, imgGray, imgGray, imgGray);
        
        % Save preprocessed image
        outputImgPath = fullfile(outputFolderPath, imageFiles(i).name);
        imwrite(imgRGB, outputImgPath);
    end
end

function enhanceImages(inputFolderPath, outputFolderPath)
    % Ensure output folder exists
    if ~exist(outputFolderPath, 'dir')
        mkdir(outputFolderPath);
    end
    
    % Get list of image files in the input folder
    imageFiles = dir(fullfile(inputFolderPath, '*.jpg'));
    
    % Process each image
    for i = 1:numel(imageFiles)
        imgPath = fullfile(inputFolderPath, imageFiles(i).name);
        img = imread(imgPath);
        
        % Example enhancement: Adaptive histogram equalization
        imgEnhanced = adapthisteq(img);
        
        % Save enhanced image
        outputImgPath = fullfile(outputFolderPath, imageFiles(i).name);
        imwrite(imgEnhanced, outputImgPath);
    end
end

function restoreImages(inputFolderPath, outputFolderPath)
    % Ensure output folder exists
    if ~exist(outputFolderPath, 'dir')
        mkdir(outputFolderPath);
    end
    
    % Get list of image files in the input folder
    imageFiles = dir(fullfile(inputFolderPath, '*.jpg'));
    
    % Process each image
    for i = 1:numel(imageFiles)
        imgPath = fullfile(inputFolderPath, imageFiles(i).name);
        img = imread(imgPath);
        
        % Example restoration: Non-local means denoising
        imgRestored = imnlmfilt(img);
        
        % Save restored image
        outputImgPath = fullfile(outputFolderPath, imageFiles(i).name);
        imwrite(imgRestored, outputImgPath);
    end
end

function augmentImages(inputFolderPath, outputFolderPath)
    % Ensure output folder exists
    if ~exist(outputFolderPath, 'dir')
        mkdir(outputFolderPath);
    end
    
    % Get list of image files in the input folder
    imageFiles = dir(fullfile(inputFolderPath, '*.jpg'));
    
    % Process each image
    for i = 1:numel(imageFiles)
        imgPath = fullfile(inputFolderPath, imageFiles(i).name);
        img = imread(imgPath);
        
        % Original image
        outputImgPath = fullfile(outputFolderPath, imageFiles(i).name);
        imwrite(img, outputImgPath);
        
        % Rotated images
        for angle = [90, 180, 270]
            imgRotated = imrotate(img, angle);
            [~, name, ext] = fileparts(imageFiles(i).name);
            outputImgPath = fullfile(outputFolderPath, [name, '_rot', num2str(angle), ext]);
            imwrite(imgRotated, outputImgPath);
        end
        
        % Flipped images
        imgFlippedH = flip(img, 2); % Horizontal flip
        outputImgPath = fullfile(outputFolderPath, [name, '_fliph', ext]);
        imwrite(imgFlippedH, outputImgPath);
        
        imgFlippedV = flip(img, 1); % Vertical flip
        outputImgPath = fullfile(outputFolderPath, [name, '_flipv', ext]);
        imwrite(imgFlippedV, outputImgPath);
    end
end

function classifyAndEvaluate(restoredFolderPath, resultsFolderPath)
    % Define folder paths for classified images
    glassFolderPath = fullfile(resultsFolderPath, 'glass');
    metalFolderPath = fullfile(resultsFolderPath, 'metal');
    paperFolderPath = fullfile(resultsFolderPath, 'paper');
    plasticFolderPath = fullfile(resultsFolderPath, 'plastic');

    % Create directories if they do not exist
    if ~exist(glassFolderPath, 'dir')
        mkdir(glassFolderPath);
    end
    if ~exist(metalFolderPath, 'dir')
        mkdir(metalFolderPath);
    end
    if ~exist(paperFolderPath, 'dir')
        mkdir(paperFolderPath);
    end
    if ~exist(plasticFolderPath, 'dir')
        mkdir(plasticFolderPath);
    end

    % Get list of image files in the restored folder, including subfolders
    imageFiles = dir(fullfile(restoredFolderPath, '**', '*.jpg'));
    numImages = numel(imageFiles);

    % Initialize arrays for feature vectors and labels
    featureVectors = [];
    labels = [];

    % Split data into training and testing sets
    trainRatio = 0.8;
    numTrainImages = round(numImages * trainRatio);
    rng('default'); % For reproducibility
    randomIndices = randperm(numImages);
    trainIndices = randomIndices(1:numTrainImages);
    testIndices = randomIndices(numTrainImages+1:end);

    % Load pre-trained SqueezeNet
    net = squeezenet;

    % Prepare training data
    for i = trainIndices
        % Read and resize the image
        imgPath = fullfile(imageFiles(i).folder, imageFiles(i).name);
        disp(['Processing image for training: ', imgPath]);
        
        img = imread(imgPath);
        img = imresize(img, [227, 227]); % Resize to fit SqueezeNet input size
        
        % Extract deep features
        featureLayer = 'pool10'; % Example feature layer
        featureVector = activations(net, img, featureLayer, 'OutputAs', 'rows');
        featureVectors = [featureVectors; featureVector];

        % Extract label from file name
        if contains(imageFiles(i).name, 'glass', 'IgnoreCase', true)
            labels(end + 1) = 1;
        elseif contains(imageFiles(i).name, 'metal', 'IgnoreCase', true)
            labels(end + 1) = 2;
           elseif contains(imageFiles(i).name, 'paper', 'IgnoreCase', true)
            labels(end + 1) = 3;
        elseif contains(imageFiles(i).name, 'plastic', 'IgnoreCase', true)
            labels(end + 1) = 4;
        else
            % Handle unknown labels
            warning('Unknown label for file: %s', imageFiles(i).name);
            labels(end + 1) = NaN; % Assign NaN for unknown labels
        end
    end

    % Remove entries with unknown labels
    validIndices = ~isnan(labels);
    featureVectors = featureVectors(validIndices, :);
    labels = labels(validIndices);

    % Train a multi-class SVM classifier
    svmModel = fitcecoc(featureVectors, labels, 'Learners', 'Linear', 'Coding', 'onevsall', 'ClassNames', unique(labels));

    % Prepare testing data and evaluate
    correctPredictions = 0;
    totalPredictions = 0;

    for i = testIndices
        % Read and resize the image
        imgPath = fullfile(imageFiles(i).folder, imageFiles(i).name);
        img = imread(imgPath);
        img = imresize(img, [227, 227]); % Resize to fit SqueezeNet input size

        % Convert grayscale to RGB
        if size(img, 3) == 1
            img = cat(3, img, img, img);
        end
        
        featureVector = activations(net, img, featureLayer, 'OutputAs', 'rows');
        label = predict(svmModel, featureVector);
        % Compare predicted label with the actual label
        if contains(imageFiles(i).name, 'glass', 'IgnoreCase', true) && label == 1
            correctPredictions = correctPredictions + 1;
            movefile(imgPath, glassFolderPath);
        elseif contains(imageFiles(i).name, 'metal', 'IgnoreCase', true) && label == 2
            correctPredictions = correctPredictions + 1;
            movefile(imgPath, metalFolderPath);
        elseif contains(imageFiles(i).name, 'paper', 'IgnoreCase', true) && label == 3
            correctPredictions = correctPredictions + 1;
            movefile(imgPath, paperFolderPath);
        elseif contains(imageFiles(i).name, 'plastic', 'IgnoreCase', true) && label == 4
            correctPredictions = correctPredictions + 1;
            movefile(imgPath, plasticFolderPath);
        end
        totalPredictions = totalPredictions + 1;
    end

    % Calculate and display accuracy
    accuracy = correctPredictions / totalPredictions;
    disp(['Accuracy: ', num2str(accuracy * 100), '%']);

    % Save the trained SVM model
    save(fullfile(resultsFolderPath, 'svmModel.mat'), 'svmModel');

    % Save the accuracy
    accuracyFile = fopen(fullfile(resultsFolderPath, 'accuracy.txt'), 'w');
    fprintf(accuracyFile, 'Accuracy: %.2f%%\n', accuracy * 100);
    fclose(accuracyFile);
end

