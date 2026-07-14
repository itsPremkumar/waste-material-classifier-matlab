function RestoreImages(enhancedFolderPath, preprocessedFolderPath)
    outputFolderPath = 'C:\Users\admin\Documents\MATLAB\restored_images';
    if ~exist(outputFolderPath, 'dir')
        mkdir(outputFolderPath);
    end

    % List all subfolders in the enhanced images folder
    enhancedSubfolders = dir(enhancedFolderPath);
    enhancedSubfolders = enhancedSubfolders([enhancedSubfolders.isdir]);
    enhancedSubfolders = enhancedSubfolders(~ismember({enhancedSubfolders.name}, {'.', '..'}));

    % List all subfolders in the preprocessed images folder
    preprocessedSubfolders = dir(preprocessedFolderPath);
    preprocessedSubfolders = preprocessedSubfolders([preprocessedSubfolders.isdir]);
    preprocessedSubfolders = preprocessedSubfolders(~ismember({preprocessedSubfolders.name}, {'.', '..'}));

    % Loop through each subfolder and selectively restore images
    for s = 1:numel(enhancedSubfolders)
        enhancedSubfolder = fullfile(enhancedFolderPath, enhancedSubfolders(s).name);
        preprocessedSubfolder = fullfile(preprocessedFolderPath, preprocessedSubfolders(s).name);
        outputSubfolder = fullfile(outputFolderPath, enhancedSubfolders(s).name);
        if ~exist(outputSubfolder, 'dir')
            mkdir(outputSubfolder);
        end

        enhancedFiles = dir(fullfile(enhancedSubfolder, '*.jpg'));
        preprocessedFiles = dir(fullfile(preprocessedSubfolder, '*.jpg'));

        for i = 1:numel(enhancedFiles)
            try
                degradedImg = imread(fullfile(enhancedSubfolder, enhancedFiles(i).name));
                originalImg = imread(fullfile(preprocessedSubfolder, preprocessedFiles(i).name));

                if ~isequal(size(degradedImg), size(originalImg))
                    warning('Size mismatch for %s. Skipping this image.', enhancedFiles(i).name);
                    continue;
                end

                % Compute the difference between enhanced and preprocessed images
                difference = abs(degradedImg - originalImg);

                % Apply deconvolution only to degraded regions
                restoredImg = selectiveDeconvolution(degradedImg, difference);

                restoredImageName = ['restored_', enhancedFiles(i).name];
                restoredImagePath = fullfile(outputSubfolder, restoredImageName);
                imwrite(restoredImg, restoredImagePath);
            catch ME
                warning('Failed to process %s: %s', enhancedFiles(i).name, ME.message);
            end
        end
    end

    disp('restoration complete. Check the output folder for restored images.');
end

function restoredImg = selectiveDeconvolution(degradedImg, difference)
    % Implement your selective deconvolution logic here
    % Use the difference image to guide the restoration process
    % Apply deconvolution only to significant differences
    % You can experiment with different restoration techniques
    % (e.g., Wiener deconvolution, blind deconvolution, etc.)
    % Return the selectively restored image
    % For demonstration purposes, I'll assume no restoration for now
    restoredImg = degradedImg;
end
