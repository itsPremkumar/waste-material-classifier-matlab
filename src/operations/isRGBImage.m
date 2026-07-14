function isRGB = isRGBImage(img)
    % Check if the image has three color channels
    isRGB = (ndims(img) == 3) && (size(img, 3) == 3);
end
