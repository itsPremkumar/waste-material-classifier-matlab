function enhancing_color()
    % Define the paths to the dataset directories
    restoredDatasetDir = '/MATLAB Drive/Projects/dip_assgn/dip project/contrast_animal_dataset';
    enhancedDatasetDir = '/MATLAB Drive/Projects/dip_assgn/dip project/enhanced1_animal_dataset';
    
    % Create the output directory if it doesn't exist
    if ~exist(enhancedDatasetDir, 'dir')
        mkdir(enhancedDatasetDir);
    end
    
    % Get the list of class directories
    classDirs = dir(restoredDatasetDir);
    classDirs = classDirs([classDirs.isdir]); % Filter only directories
    classDirs = classDirs(~ismember({classDirs.name}, {'.', '..'})); % Exclude '.' and '..'
    
    % Loop through each class directory
    for i = 1:length(classDirs)
        className = classDirs(i).name;
        classPath = fullfile(restoredDatasetDir, className);
        
        % Create corresponding class directory in the output directory
        enhancedClassPath = fullfile(enhancedDatasetDir, className);
        if ~exist(enhancedClassPath, 'dir')
            mkdir(enhancedClassPath);
        end
        
        % Get the list of images in the class directory
        imageFiles = dir(fullfile(classPath, '*.jpg')); % Assuming images are in .jpg format
        
        % Loop through each image in the class directory
        for j = 1:length(imageFiles)
            % Read the image
            imagePath = fullfile(classPath, imageFiles(j).name);
            restoredImg = imread(imagePath);
    
            % Apply unsharp masking to each color channel
            sharpRGB = zeros(size(restoredImg));
            for k = 1:3 % Process each color channel
                % Convert to grayscale
                grayImg = im2gray(restoredImg(:, :, k));
                
                % Convert to double precision for processing
                grayImg = double(grayImg);
                
                % Compute the FFT of the image
                imgFFT = fft2(grayImg);
                
                % Create a Gaussian low-pass filter
                [M, N] = size(grayImg);
                [X, Y] = meshgrid(1:N, 1:M);
                centerX = ceil(N/2);
                centerY = ceil(M/2);
                sigma = 10;
                gaussFilter = exp(-((X - centerX).^2 + (Y - centerY).^2) / (2 * sigma^2));
                
                % Apply the filter to the FFT of the image
                lowPassImg = imgFFT .* gaussFilter;
                
                % Compute the inverse FFT to get the low-pass filtered image
                lowPassImgSpatial = ifft2(lowPassImg);
                
                % Subtract the low-pass image from the original image to get the high-pass image
                highPassImg = grayImg - real(lowPassImgSpatial);
                
                % Add the high-pass image to the original image to get the sharpened image
                sharpenedImg = grayImg + highPassImg;
                
                % Normalize the sharpened image
                sharpenedImg = mat2gray(sharpenedImg);
                
                % Apply power law transform
                gamma = 1.4; % Example gamma value
                transformedImg = imadjust(sharpenedImg, [], [], gamma);
                
                % Store the enhanced color channel
                sharpRGB(:, :, k) = transformedImg;
            end
            
            % Convert the enhanced color channels back to uint8
            sharpRGB = uint8(sharpRGB * 255);
            
            % Save the enhanced image
            enhancedImagePath = fullfile(enhancedClassPath, imageFiles(j).name);
            imwrite(sharpRGB, enhancedImagePath);
        end
    end
    
    disp('Unsharp masking followed by power law transformation for color images has been completed.');
end