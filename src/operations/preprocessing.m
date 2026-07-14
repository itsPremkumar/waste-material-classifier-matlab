function preprocessing()   
    % Define the paths to the dataset directories
    restoredDatasetDir = '/MATLAB Drive/Projects/dip_assgn/dip project/restored_dataset';
    equalizedDatasetDir = '/MATLAB Drive/Projects/dip_assgn/dip project/equalized_dataset';
    contrastDatasetDir = '/MATLAB Drive/Projects/dip_assgn/dip project/contrast_dataset';
    
    % Create the output directories if they don't exist
    if ~exist(equalizedDatasetDir, 'dir')
        mkdir(equalizedDatasetDir);
    end
    if ~exist(contrastDatasetDir, 'dir')
        mkdir(contrastDatasetDir);
    end
    
    % Get the list of class directories
    classDirs = dir(restoredDatasetDir);
    classDirs = classDirs([classDirs.isdir]); % Filter only directories
    classDirs = classDirs(~ismember({classDirs.name}, {'.', '..'})); % Exclude '.' and '..'
    
    % Loop through each class directory
    for i = 1:length(classDirs)
        className = classDirs(i).name;
        classPath = fullfile(restoredDatasetDir, className);
        
        % Create corresponding class directories in the output directories
        equalizedClassPath = fullfile(equalizedDatasetDir, className);
        contrastClassPath = fullfile(contrastDatasetDir, className);
        
        if ~exist(equalizedClassPath, 'dir')
            mkdir(equalizedClassPath);
        end
        if ~exist(contrastClassPath, 'dir')
            mkdir(contrastClassPath);
        end
        
        % Get the list of images in the class directory
        imageFiles = dir(fullfile(classPath, '*.jpg')); % Assuming images are in .jpg format
        
        % Loop through each image in the class directory
        for j = 1:length(imageFiles)
            % Read the restored image
            imagePath = fullfile(classPath, imageFiles(j).name);
            restoredImg = imread(imagePath);
    
            % Apply histogram equalization to each channel
            if size(restoredImg, 3) == 3
                restoredImgEq = cat(3, histeq(restoredImg(:,:,1)), histeq(restoredImg(:,:,2)), histeq(restoredImg(:,:,3)));
            else
                restoredImgEq = histeq(restoredImg);
            end
    
            % Apply contrast stretching to each channel
            if size(restoredImg, 3) == 3
                restoredImgCS = cat(3, imadjust(restoredImg(:,:,1), stretchlim(restoredImg(:,:,1)), []), ...
                                       imadjust(restoredImg(:,:,2), stretchlim(restoredImg(:,:,2)), []), ...
                                       imadjust(restoredImg(:,:,3), stretchlim(restoredImg(:,:,3)), []));
            else
                restoredImgCS = imadjust(restoredImgEq, stretchlim(restoredImgEq), []);
            end
            
            % Save the histogram equalized image
            equalizedImagePath = fullfile(equalizedClassPath, imageFiles(j).name);
            imwrite(restoredImgEq, equalizedImagePath);
            
            % Save the contrast stretched image
            contrastImagePath = fullfile(contrastClassPath, imageFiles(j).name);
            imwrite(restoredImgCS, contrastImagePath);
        end
    end
    
    disp('Histogram equalization and contrast stretching process for the entire dataset has been completed.');
end