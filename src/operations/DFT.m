function img_filtered = DFT(img)
    % Check if the image is in double precision
    if ~isa(img, 'double')
        img = im2double(img); % Convert to double precision if not already
    end
    D0=200;
    n=2;
    % Convert to grayscale if it is a color image
    if size(img, 3) == 3
        img = rgb2gray(img);
    end
    
    % Perform DFT
    F = fft2(img);
    Fshift = fftshift(F); % Shift zero frequency component to the center

    % Create Butterworth filter
    [M, N] = size(img);
    [U, V] = meshgrid(1:N, 1:M);
    D = sqrt((U - N/2).^2 + (V - M/2).^2);
    H = 1 ./ (1 + (D ./ D0).^(2 * n)); % Butterworth low-pass filter

    % Apply the Butterworth filter
    G = H .* Fshift;

    % Perform IDFT
    G = ifftshift(G); % Shift zero frequency component back to original place
    img_filtered = ifft2(G);
    img_filtered = abs(img_filtered); % Take the magnitude (absolute value)

end
