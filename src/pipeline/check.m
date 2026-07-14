img = imread('C:\Users\admin\Documents\MATLAB\vehicle_images\car (1).jpeg');

if isRGBImage(img)
    disp('Image is RGB.');
else
    disp('Image is grayscale.');
end
