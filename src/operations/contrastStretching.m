function stretched_img = contrastStretching(img)
    % Convert to double precision if not already
    if ~isa(img, 'double')
        img = im2double(img);
    end
    
    % Ensure low_thresh and high_thresh are in the range [0, 1]
    low_thresh = 0.1;
high_thresh = 0.9;
    
    % Calculate the minimum and maximum intensity values
    min_val = min(img(:));
    max_val = max(img(:));
    
    % Apply contrast stretching
    stretched_img = (img - min_val) / (max_val - min_val);
    stretched_img = stretched_img .* (high_thresh - low_thresh) + low_thresh;
    
    % Clip values to the range [0, 1]
    stretched_img(stretched_img < 0) = 0;
    stretched_img(stretched_img > 1) = 1;
end
