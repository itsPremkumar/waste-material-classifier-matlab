# Module Reference — Waste-Material Classifier

Every function in `src/`, with signature + description.

## `src/operations/` — reusable, argument-taking functions

| Function | Signature | Description |
|----------|-----------|-------------|
| `grayscale` | `img = grayscale(img)` | RGB→grayscale (`rgb2gray`) then contrast-stretch to `[0.1,0.9]`, returned as RGB triplet. |
| `blurring` | `img = blurring(img)` | 5×5 Gaussian blur (`fspecial('gaussian',[5 5],2)` + `imfilter`). |
| `sharpening` | `img = sharpening(img)` | Denoise (`imgaussfilt` σ=1) + `imsharpen` (Radius 1, Amount 1). |
| `contrastStretching` | `out = contrastStretching(img)` | Linear contrast stretch into `[0.1,0.9]`, clipped `[0,1]`. |
| `logTransform` | `out = logTransform(img)` | `c·log(1+img)`, `c=1`, clipped `[0,1]`. |
| `histogramEqualization` | `img = histogramEqualization(img)` | Grayscale-convert if RGB, then `histeq`. |
| `unsharpMasking` | `out = unsharpMasking(img)` | Gaussian-blur mask added back with α=0.5. |
| `DFT` | `img_filtered = DFT(img)` | 2-D FFT → Butterworth low-pass (`D0=200`, order 2) → inverse FFT. |
| `isRGBImage` | `isRGB = isRGBImage(img)` | True if 3 channels (`ndims==3 && size(...,3)==3`). |
| `preprocessImages` | `preprocessImages(datasetPath)` | Batch: grayscale→blur→sharpen, writes `*_preprocessed.jpg` under `pre_processed_images/<label>/`. |
| `enhanceImages` | `enhanceImages(inputFolder)` | Batch: contrast+log+unsharp+DFT+histeq, writes `*_enhanced.jpg` under `enhanced_images/<label>/`. |
| `restoreImages` | `RestoreImages(enhancedFolder, preprocessedFolder)` | Batch: difference-guided `selectiveDeconvolution` (stub), writes `restored_*.jpg`. |
| `preprocessing` | `preprocessing()` | Batch over `/MATLAB Drive/.../restored_dataset`: per-channel histeq + `imadjust`/`stretchlim`. |
| `enhancing_color` | `enhancing_color()` | Batch: per-channel FFT high-pass sharpen + gamma(1.4); MATLAB Drive paths. |
| `restoration` | `restoration()` | Batch: Gaussian blur + Wiener deconv (`deconvwnr`, NSR 0.1); MATLAB Drive paths. |
| `noiseAddition` | `noiseAddition()` | Batch: Gaussian-blur + `imnoise('gaussian',0,0.01)`; MATLAB Drive paths. |

## `src/pipeline/` — driver scripts (entry points)

| Script | Role |
|--------|------|
| `main.m` | Pipeline v1: preprocess→enhance→restore→classify (hardcoded `C:\Users\admin\...`). |
| `maincode.m` | Pipeline v2: noiseAddition→restoration→preprocessing→enhancing_color (MATLAB Drive paths). |
| `training.m` | HOG + one-vs-all SVM, 80/20 split, prints accuracy, saves `svm_model.mat`. |
| `testing.m` | Loads `svm_model.mat`, classifies one image, prints label. |
| `traning_testing.m` | SqueezeNet deep features + augmentation + SVM; reports accuracy & saves model. |
| `traning_teating1.m` | LAB color-histogram features + SVM; classifies all (no split). |
| `classify.m` | Standalone HOG+SVM over a folder; sorts into `result/{glass,metal,paper,plastic}`. |
| `imagetest.m` | Minimal grayscale pipeline wrapper. |
| `check.m` | Demos `isRGBImage` on a vehicle image. |

> `training.m`, `testing.m`, `traning_testing.m`, `traning_teating1.m`, `imagetest.m`, `check.m` use **local nested functions** (defined inside the script) rather than the shared `src/operations/` versions — they are self-contained experiments.
