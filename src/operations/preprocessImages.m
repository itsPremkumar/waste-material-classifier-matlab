function preprocessImages(datasetPath)
    outputFolder = 'C:\Users\admin\Documents\MATLAB\pre_processed_images';
    if ~exist(outputFolder, 'dir')
        mkdir(outputFolder);
    end

    imds = imageDatastore(datasetPath, ...
        'IncludeSubfolders', true, 'FileExtensions', {'.jpg', '.jpeg'}, 'LabelSource', 'foldernames');

    preprocessFunctions = {@grayscale, @blurring, @sharpening};

    while hasdata(imds)
        [img, info] = read(imds);
        label = char(info.Label);
        [~, imageName, ~] = fileparts(info.Filename);
        preproImageName = [imageName, '_preprocessed.jpg'];
        preproImagePath = fullfile(outputFolder, label, preproImageName);
        if ~exist(fileparts(preproImagePath), 'dir')
            mkdir(fileparts(preproImagePath));
        end

        finalPreproImage = img;
        for i = 1:numel(preprocessFunctions)
            finalPreproImage = preprocessFunctions{i}(finalPreproImage);
        end

        if ~isa(finalPreproImage, 'uint8')
            finalPreproImage = im2uint8(finalPreproImage);
        end

        imwrite(finalPreproImage, preproImagePath);
    end
end
