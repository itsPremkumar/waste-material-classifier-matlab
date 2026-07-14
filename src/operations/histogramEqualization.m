function img = histogramEqualization(img)
    % Convert to grayscale if the image is RGB
    if size(img, 3) == 3
        img = rgb2gray(img);
    end

    % Perform histogram equalization
    img = histeq(img);
end
