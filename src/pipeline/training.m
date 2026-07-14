% Define dataset paths
datasetPath = fullfile('C:\Users\admin\Documents\MATLAB\images');
preprocessedImagesPath = fullfile('C:\Users\admin\Documents\MATLAB\pre_processed_images1');
enhancedImagesPath = fullfile('C:\Users\admin\Documents\MATLAB\enhanced_images1');
restoredImagesPath = fullfile('C:\Users\admin\Documents\MATLAB\restored_images1');
resultsPath = fullfile('C:\Users\admin\Documents\MATLAB\result1');

% Preprocess images
preprocessImages(datasetPath, preprocessedImagesPath);

% Enhance images
enhanceImages(preprocessedImagesPath, enhancedImagesPath);

% Restore images
restoreImages(enhancedImagesPath, restoredImagesPath);

% Classify images
classifyAndEvaluate(restoredImagesPath, resultsPath);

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
        
        % Example preprocessing: Convert to grayscale
        imgGray = rgb2gray(img);
        
        % Save preprocessed image
        outputImgPath = fullfile(outputFolderPath, imageFiles(i).name);
        imwrite(imgGray, outputImgPath);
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
        
        % Example enhancement: Adjust contrast
        imgEnhanced = imadjust(img);
        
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
        
        % Example restoration: Denoising
        imgRestored = medfilt2(img);
        
        % Save restored image
        outputImgPath = fullfile(outputFolderPath, imageFiles(i).name);
        imwrite(imgRestored, outputImgPath);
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

    % Prepare training data
    for i = trainIndices
        % Read and resize the image
        imgPath = fullfile(imageFiles(i).folder, imageFiles(i).name);
        disp(['Processing image for training: ', imgPath]);
        
        img = imread(imgPath);
        img = imresize(img, [64, 64]);
        
        % Ensure the image is in grayscale
        if size(img, 3) == 3
            imgGray = rgb2gray(img);
        else
            imgGray = img;
        end

        % Extract HOG features
        featureVector = extractHOGFeatures(imgGray);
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

    % Save the trained SVM model
    svmModelFilePath = fullfile(resultsFolderPath, 'svm_model.mat');
    save(svmModelFilePath, 'svmModel');

    % Prepare testing data and evaluate
    correctPredictions = 0;
    totalPredictions = 0;

    for i = testIndices
        % Read and resize the image
        imgPath = fullfile(imageFiles(i).folder, imageFiles(i).name);
        img = imread(imgPath);
        img = imresize(img, [64, 64]);
        
        % Ensure the image is in grayscale
        if size(img, 3) == 3
            imgGray = rgb2gray(img);
        else
            imgGray = img;
        end

        featureVector = extractHOGFeatures(imgGray);
        label = predict(svmModel, featureVector);

        % Compare predicted label with the actual label
        if contains(imageFiles(i).name, 'glass', 'IgnoreCase', true) && label == 1
                       correctPredictions = correctPredictions + 1;
        elseif contains(imageFiles(i).name, 'metal', 'IgnoreCase', true) && label == 2
            correctPredictions = correctPredictions + 1;
        elseif contains(imageFiles(i).name, 'paper', 'IgnoreCase', true) && label == 3
            correctPredictions = correctPredictions + 1;
        elseif contains(imageFiles(i).name, 'plastic', 'IgnoreCase', true) && label == 4
            correctPredictions = correctPredictions + 1;
        end

        totalPredictions = totalPredictions + 1;
        
        % Save the classified image in the corresponding folder
        switch label
            case 1
                imwrite(img, fullfile(glassFolderPath, imageFiles(i).name));
            case 2
                imwrite(img, fullfile(metalFolderPath, imageFiles(i).name));
            case 3
                imwrite(img, fullfile(paperFolderPath, imageFiles(i).name));
            case 4
                imwrite(img, fullfile(plasticFolderPath, imageFiles(i).name));
            otherwise
                % Handle unknown labels
                warning('Unknown label %d for file: %s', label, imageFiles(i).name);
        end
    end

    % Calculate and display accuracy
    accuracy = correctPredictions / totalPredictions;
    disp(['Classification accuracy: ', num2str(accuracy * 100), '%']);
end

