function enhanceImages(inputFolder)
    outputFolder = 'C:\Users\admin\Documents\MATLAB\enhanced_images';
    if ~exist(outputFolder, 'dir')
        mkdir(outputFolder);
    end

    imds = imageDatastore(inputFolder, ...
        'IncludeSubfolders', true, 'FileExtensions',  {'.jpg', '.jpeg'}, 'LabelSource', 'foldernames');

    enhancementFunctions = {@contrastStretching, @logTransform, @unsharpMasking, @DFT, @histogramEqualization};

    while hasdata(imds)
        [img, info] = read(imds);
        label = char(info.Label);
        [~, imageName, ~] = fileparts(info.Filename);
        enhancedImageName = [imageName, '_enhanced.jpg'];
        enhancedImagePath = fullfile(outputFolder, label, enhancedImageName);
        if ~exist(fileparts(enhancedImagePath), 'dir')
            mkdir(fileparts(enhancedImagePath));
        end

        finalEnhancedImg = img;
        for i = 1:numel(enhancementFunctions)
            finalEnhancedImg = enhancementFunctions{i}(finalEnhancedImg);
        end

        if ~isa(finalEnhancedImg, 'uint8')
            finalEnhancedImg = im2uint8(finalEnhancedImg);
        end

        imwrite(finalEnhancedImg, enhancedImagePath);
    end
end
