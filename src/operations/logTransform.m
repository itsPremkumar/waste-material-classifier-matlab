function log_transformed_img = logTransform(img)
    % Convert to double precision if not already
    if ~isa(img, 'double')
        img = im2double(img);
    end
    
    % Ensure c is positive
    c = 1;
    
    % Apply log transformation
    log_transformed_img = c * log(1 + img);
    
    % Clip values to the range [0, 1]
    log_transformed_img(log_transformed_img < 0) = 0;
    log_transformed_img(log_transformed_img > 1) = 1;
end
