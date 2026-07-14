function img = blurring(img)
    h = fspecial('gaussian', [5 5], 2);
    img = imfilter(img, h);
end