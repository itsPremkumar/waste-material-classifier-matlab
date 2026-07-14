function restoration()
    % Define the paths to the dataset directories
    noisyDatasetDir = '/MATLAB Drive/Projects/dip_assgn/dip project/noisy_dataset';
    restoredDatasetDir = '/MATLAB Drive/Projects/dip_assgn/dip project/restored_dataset';
    
    % Create the output directory if it doesn't exist
    if ~exist(restoredDatasetDir, 'dir')
        mkdir(restoredDatasetDir);
    end
    
    % Get the list of class directories
    classDirs = dir(noisyDatasetDir);
    classDirs = classDirs([classDirs.isdir]); % Filter only directories
    classDirs = classDirs(~ismember({classDirs.name}, {'.', '..'})); % Exclude '.' and '..'
    
    % Loop through each class directory
    for i = 1:length(classDirs)
        className = classDirs(i).name;
        classPath = fullfile(noisyDatasetDir, className);
        
        % Create the corresponding class directory in the output directory
        outputClassPath = fullfile(restoredDatasetDir, className);
        if ~exist(outputClassPath, 'dir')
            mkdir(outputClassPath);
        end
        
        % Get the list of images in the class directory
        imageFiles = dir(fullfile(classPath, '*.jpg')); % Assuming images are in .jpg format
        
        % Loop through each image in the class directory
        for j = 1:length(imageFiles)
            % Read the noisy image
            imagePath = fullfile(classPath, imageFiles(j).name);
            noisyImg = imread(imagePath);
            
            % Remove Gaussian noise using a Gaussian filter
            h = fspecial('gaussian', [5 5], 2); % Create a Gaussian filter
            blurredImg = imfilter(noisyImg, h);
            
            % Deblurring (you may need to adjust parameters for your specific blur)
            estimatedBlur = fspecial('gaussian', [5 5], 2); % Estimated blur kernel
            estimated_nsr = 0.1; % Estimated noise-to-signal power ratio
            restoredImg = deconvwnr(blurredImg, estimatedBlur, estimated_nsr);
            
            % Save the restored image to the corresponding output directory
            outputImagePath = fullfile(outputClassPath, imageFiles(j).name);
            imwrite(restoredImg, outputImagePath);
        end
    end
    
    disp('Image restoration process for the entire dataset has been completed.');
end