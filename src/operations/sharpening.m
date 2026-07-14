function img = sharpening(img)
    % Convert the image to grayscale if it's not already in grayscale or RGB
    if size(img, 3) == 3
        img = rgb2gray(img);
    end
    
    % Adjust the standard deviation as needed; here it's set to 1
    imgDenoised = imgaussfilt(img, 1);


    % Adjust the parameters of imsharpen if needed
    img = imsharpen(imgDenoised, 'Radius', 1, 'Amount', 1);
end
