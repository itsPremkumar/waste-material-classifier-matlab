
% Define dataset path
datasetPath = fullfile('C:\Users\admin\Documents\MATLAB\images');

% Preprocess images
preprocessImages(datasetPath);

% Enhance images
enhanceImages('C:\Users\admin\Documents\MATLAB\pre_processed_images');

% Restore images
restoreImages('C:\Users\admin\Documents\MATLAB\enhanced_images', 'C:\Users\admin\Documents\MATLAB\pre_processed_images');

% Classify images
classify('C:\Users\admin\Documents\MATLAB\restored_images');
