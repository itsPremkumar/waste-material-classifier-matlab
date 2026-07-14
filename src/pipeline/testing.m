% Load the saved SVM model
svmModelFilePath = fullfile(resultsPath, 'svm_model.mat');
loadedModel = load(svmModelFilePath);
svmModel = loadedModel.svmModel;

% Define path for the testing image
testImagePath = fullfile(['C:\Users\admin\Documents\MATLAB\test_image1' ...
    '' ...
    '.jpg']);

% Read the testing image
testImage = imread(testImagePath);
testImage = imresize(testImage, [64, 64]);

% Ensure the image is in grayscale
if size(testImage, 3) == 3
    testImageGray = rgb2gray(testImage);
else
    testImageGray = testImage;
end

% Extract HOG features
featureVector = extractHOGFeatures(testImageGray);

% Define a mapping from numeric labels to label names
labelNames = {'glass', 'metal', 'paper', 'plastic'};

% Predict label for the testing image
predictedLabelIndex = predict(svmModel, featureVector);

% Map the numeric label to its corresponding name
predictedLabelName = labelNames{predictedLabelIndex};

% Display the predicted label name
disp('Predicted label for the testing image:');
disp(predictedLabelName);

% Extract the name of the testing image from its path
[~, imageName, ~] = fileparts(testImagePath);

% Display the name of the testing image
disp('Name of the testing image:');
disp(imageName);
