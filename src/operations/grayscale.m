function img = grayscale(img)
    % Convert RGB image to grayscale
    grayImg = rgb2gray(img);
    
    % Normalize pixel values to range [0, 1]
    normalizedImg = double(grayImg) / 255.0;
    
    % Contrast stretching: adjust the intensity values to enhance contrast
    lowThreshold = 0.1; % Adjust these thresholds as needed
    highThreshold = 0.9;
    stretchedImg = (normalizedImg - lowThreshold) / (highThreshold - lowThreshold);
    
    % Clip values to the range [0, 1]
    stretchedImg(stretchedImg < 0) = 0;
    stretchedImg(stretchedImg > 1) = 1;
    
    % Convert the enhanced grayscale image back to uint8
    stretchedImg = uint8(stretchedImg * 255);
    
    % Convert the enhanced grayscale image back to RGB
    img = cat(3, stretchedImg, stretchedImg, stretchedImg);
end
