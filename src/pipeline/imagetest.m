% Define dataset paths
datasetPath = fullfile('C:\Users\admin\Documents\MATLAB\images');
preprocessedImagesPath = fullfile('C:\Users\admin\Documents\MATLAB\pre_processed_images');
enhancedImagesPath = fullfile('C:\Users\admin\Documents\MATLAB\enhanced_images');
restoredImagesPath = fullfile('C:\Users\admin\Documents\MATLAB\restored_images');
resultsPath = fullfile('C:\Users\admin\Documents\MATLAB\result');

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
    
    % Copy images without preprocessing
    for i = 1:numel(imageFiles)
        imgPath = fullfile(inputFolderPath, imageFiles(i).name);
        copyfile(imgPath, outputFolderPath);
    end
end

function enhanceImages(inputFolderPath, outputFolderPath)
    % No enhancement needed, so copy preprocessed images
    copyfile(inputFolderPath, outputFolderPath);
end

function restoreImages(inputFolderPath, outputFolderPath)
    % No restoration needed, so copy enhanced images
    copyfile(inputFolderPath, outputFolderPath);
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

    % Extract features (color histograms) and labels
    for i = 1:numImages
        % Read the image
        imgPath = fullfile(imageFiles(i).folder, imageFiles(i).name);
        img = imread(imgPath);
        
        % Extract color histogram features
        histFeatures = extractColorHistogramFeatures(img);
        featureVectors = [featureVectors; histFeatures];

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

    % Classify images and save them to corresponding folders
    for i = 1:numImages
        % Read the image
        imgPath = fullfile(imageFiles(i).folder, imageFiles(i).name);
        img = imread(imgPath);
        
        % Extract color histogram features
        histFeatures = extractColorHistogramFeatures(img);
        
        % Predict label
        label = predict(svmModel, histFeatures);
        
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

    % Display classification accuracy (not calculated here)
    disp('Classification complete.');
end

function histFeatures = extractColorHistogramFeatures(img)
    % Check if the input image is RGB
    if size(img, 3) ~= 3 || ~isa(img, 'uint8')
        error('Input image must be RGB and of type uint8.');
    end
    
    % Convert image to double precision
    img = im2double(img);
    
    % Convert image to LAB color space
    labImg = rgb2lab(img);
    
    % Split LAB channels
    L = labImg(:,:,1);
    A = labImg(:,:,2);
    B = labImg(:,:,3);
    
    % Calculate histograms for each channel
    numBins = 256;
    L_hist = imhist(L, numBins);
    A_hist = imhist(A, numBins);
    B_hist = imhist(B, numBins);
    
    % Concatenate histograms into a single feature vector
    histFeatures = [L_hist(:); A_hist(:); B_hist(:)];
end
