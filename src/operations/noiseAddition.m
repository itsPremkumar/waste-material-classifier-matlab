function noiseAddition()
    % Define the path to the dataset directory
    datasetDir = '/MATLAB Drive/Projects/dip_assgn/dip project/animal classification';
    outputDir = '/MATLAB Drive/Projects/dip_assgn/dip project/noisy_animal_dataset';
    
    % Create the output directory if it doesn't exist
    if ~exist(outputDir, 'dir')
        mkdir(outputDir);
    end
    
    % Get the list of class directories
    classDirs = dir(datasetDir);
    classDirs = classDirs([classDirs.isdir]); % Filter only directories
    classDirs = classDirs(~ismember({classDirs.name}, {'.', '..'})); % Exclude '.' and '..'
    
    % Loop through each class directory
    for i = 1:length(classDirs)
        className = classDirs(i).name;
        classPath = fullfile(datasetDir, className);
        
        % Create the corresponding class directory in the output directory
        outputClassPath = fullfile(outputDir, className);
        if ~exist(outputClassPath, 'dir')
            mkdir(outputClassPath);
        end
        
        % Get the list of images in the class directory
        imageFiles = dir(fullfile(classPath, '*.jpg')); % Assuming images are in .jpg format
        
        % Loop through each image in the class directory
        for j = 1:length(imageFiles)
            imagePath = fullfile(classPath, imageFiles(j).name);
            img = imread(imagePath);
            
            % Apply a blur effect to the image
            h = fspecial('gaussian', [5 5], 2); % Create a Gaussian filter
            blurredImg = imfilter(img, h);
            
            % Add noise to the image (0 - mean of gaussian noise distribution, 0.01-variance)
            noisyImg = imnoise(blurredImg, 'gaussian', 0, 0.01); % Add Gaussian noise
    
            % Save the processed image to the corresponding output directory
            outputImagePath = fullfile(outputClassPath, imageFiles(j).name);
            imwrite(noisyImg, outputImagePath);
        end
    end
    
    disp('All images have been processed and saved to the new dataset.');
end