function classify(restoredFolderPath)
    % Define folder paths for classified images
    glassFolderPath = 'C:\Users\admin\Documents\MATLAB\result\glass';
    metalFolderPath = 'C:\Users\admin\Documents\MATLAB\result\metal';
    paperFolderPath = 'C:\Users\admin\Documents\MATLAB\result\paper';
    plasticFolderPath = 'C:\Users\admin\Documents\MATLAB\result\plastic';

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

    for i = 1:numImages
        % Read and resize the image
        imgPath = fullfile(imageFiles(i).folder, imageFiles(i).name);
        disp(['Processing image: ', imgPath]);
        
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

        % Debugging: Display label assigned
        disp(['Assigned label: ', num2str(labels(end))]);
    end

    % Remove entries with unknown labels
    validIndices = ~isnan(labels);
    featureVectors = featureVectors(validIndices, :);
    labels = labels(validIndices);

    % Debugging: Display the labels and size of the feature vectors
    disp('Labels:');
    disp(labels);
    disp('Size of feature vectors:');
    disp(size(featureVectors));

    % Check if labels are non-empty and contain valid class names
    if isempty(labels)
        error('No valid labels found. Classification cannot proceed.');
    end

    % Ensure labels are in column vector format
    labels = labels(:);

    % Train a multi-class SVM classifier
    svmModel = fitcecoc(featureVectors, labels, 'Learners', 'Linear', 'Coding', 'onevsall', 'ClassNames', unique(labels));

    % Classify images and move them to respective folders
    for i = 1:numel(labels)
        imgPath = fullfile(imageFiles(i).folder, imageFiles(i).name);
        img = imread(imgPath);
        img = imresize(img, [64, 64]);
        
        % Convert image to grayscale if it's in RGB format
        if size(img, 3) == 3
            imgGray = rgb2gray(img);
        else
            imgGray = img;
        end

        featureVector = extractHOGFeatures(imgGray);
        label = predict(svmModel, featureVector);
        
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
end
