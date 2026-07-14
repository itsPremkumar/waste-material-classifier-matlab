function sharpened_img = unsharpMasking(img)
    sigma = 2;
alpha = 0.5;
    % Convert to double precision if not already
    if ~isa(img, 'double')
        img = im2double(img);
    end
    
    % Apply Gaussian blur
    blurred_img = imgaussfilt(img, sigma);
    
    % Calculate mask (difference between original and blurred image)
    mask = img - blurred_img;
    
    % Apply unsharp masking (add the mask back to the original image)
    sharpened_img = img + alpha * mask;
    
    % Clip values to the range [0, 1]
    sharpened_img(sharpened_img < 0) = 0;
    sharpened_img(sharpened_img > 1) = 1;
    
    % Convert back to uint8 if the original image was uint8
    if isa(img, 'uint8')
        sharpened_img = im2uint8(sharpened_img);
    end
end
