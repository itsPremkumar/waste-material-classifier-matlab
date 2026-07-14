# Waste-Material Image Classifier (MATLAB)

An automated **waste-material image classifier** built in MATLAB. It takes a dataset of waste images and classifies each into one of four categories — **glass, metal, paper, plastic** — using classical + deep image features fed to a multi-class SVM.

> Extracted from a larger MATLAB DIP collection and published here as its own standalone project (July 2026). Original sources lived in `C:\Users\admin\Documents\MATLAB`.

---

## 🎯 What it does

The pipeline turns raw waste images into sorted buckets:

```
images/  ──▶  preprocess  ──▶  enhance  ──▶  restore  ──▶  classify  ──▶  result/{glass,metal,paper,plastic}
```

1. **Preprocess** — grayscale + Gaussian blur + sharpen (`preprocessImages`).
2. **Enhance** — contrast stretch + log transform + unsharp masking + DFT Butterworth low-pass + histogram equalization (`enhanceImages`).
3. **Restore** — selective deconvolution to recover degraded regions (`restoreImages`).
4. **Classify** — extract features (HOG / LAB color-histogram / SqueezeNet), train a one-vs-all **SVM** (`fitcecoc`), and sort each image into `glass | metal | paper | plastic`.

The class is inferred from the **file name** — files must contain one of `glass`, `metal`, `paper`, `plastic`.

---

## 🗂️ Repository structure

```
waste-material-classifier-matlab/
├── README.md
├── LICENSE                  # MIT
├── .gitignore
├── docs/
│   └── MODULE_REFERENCE.md  # every function: signature + description
├── src/
│   ├── pipeline/            # Driver scripts (entry points you run)
│   │   ├── main.m           # Pipeline v1 (imageDatastore-based, hardcoded admin paths)
│   │   ├── maincode.m       # Pipeline v2 (MATLAB Drive paths)
│   │   ├── training.m       # HOG features + 80/20 SVM, prints accuracy, saves svm_model.mat
│   │   ├── testing.m        # Load svm_model.mat, classify one image
│   │   ├── traning_testing.m# SqueezeNet deep features + augmentation + SVM
│   │   ├── traning_teating1.m # LAB color-histogram features + SVM
│   │   ├── classify.m       # Standalone HOG+SVM over a folder (no train/test split)
│   │   ├── imagetest.m      # Minimal grayscale pipeline wrapper
│   │   └── check.m          # isRGBImage demo
│   └── operations/          # Reusable, argument-taking functions
│       ├── preprocessImages.m   enhanceImages.m   restoreImages.m
│       ├── preprocessing.m      enhancing_color.m  restoration.m   noiseAddition.m
│       └── grayscale.m  blurring.m  sharpening.m  contrastStretching.m
│           logTransform.m  histogramEqualization.m  unsharpMasking.m  DFT.m  isRGBImage.m
└── sample_images/           # (empty) drop your dataset here
```

**25 `.m` files total** (9 pipeline + 16 operations).

---

## 🔧 Requirements

- **MATLAB** R2021a+ (developed on R2023b).
- **Toolboxes:**
  - Image Processing Toolbox (core — `imread`, `imfilter`, `histeq`, `edge`, `wavedec2`, …).
  - Statistics and Machine Learning Toolbox (`fitcecoc`, `predict`).
  - Computer Vision Toolbox — for `extractHOGFeatures` (HOG-based variants).
  - Deep Learning Toolbox + Computer Vision Toolbox — **only** for `traning_testing.m` (uses `squeezenet` / `activations`).

---

## 🚀 Getting started

1. Open MATLAB, set the working directory to the repo root, and add the source folders:

   ```matlab
   addpath('src/pipeline', 'src/operations');
   ```

2. Drop a dataset in `sample_images/` organized by class:

   ```
   sample_images/
   ├── glass/   *.jpg
   ├── metal/   *.jpg
   ├── paper/   *.jpg
   └── plastic/ *.jpg
   ```

3. Run the argument-taking operations (no path editing needed):

   ```matlab
   datasetPath = fullfile(pwd, 'sample_images');
   preprocessImages(datasetPath, fullfile(pwd, 'out', 'pre'));
   enhanceImages(fullfile(pwd, 'out', 'pre'), fullfile(pwd, 'out', 'enh'));
   restoreImages(fullfile(pwd, 'out', 'enh'), fullfile(pwd, 'out', 'res'));
   classifyAndEvaluate(fullfile(pwd, 'out', 'res'), fullfile(pwd, 'out', 'result'));
   ```

4. **Driver scripts** (`main.m`, `training.m`, `testing.m`, …) hardcode a `datasetPath` constant near the top — change that one line to point at your dataset.

---

## 🧪 Feature-extractor variants (`src/pipeline`)

| Script | Features | Notes |
|--------|----------|-------|
| `training.m` | **HOG** | 80/20 train-test split, reports accuracy, saves `svm_model.mat`. |
| `testing.m` | HOG (loaded model) | Classifies a single image with the saved model. |
| `traning_testing.m` | **SqueezeNet** deep features + augmentation | Resizes to 227×227, uses `activations`. Needs Deep Learning TB. |
| `traning_teating1.m` | **LAB color histogram** | 256-bin L/A/B histograms; no train/test split. |
| `classify.m` | HOG | Standalone: trains + sorts a folder into `result/{glass,metal,paper,plastic}`. |

---

## ⚠️ Notes & limitations

- Original driver scripts hardcode machine-specific paths (`C:\Users\admin\...` or `/MATLAB Drive/...`). Use the argument-taking operations, or edit the `datasetPath` constant in a driver.
- `restoreImages.m`'s `selectiveDeconvolution` is a **stub** — it currently returns the degraded image unchanged. Implement a real Wiener/blind deconvolution to complete restoration.
- `maincode.m` and the `preprocessing` / `restoration` / `noiseAddition` / `enhancing_color` functions reference a `/MATLAB Drive/...` path from MATLAB Online and won't run as-is locally.
- Classification accuracy depends on dataset size and the `glass`/`metal`/`paper`/`plastic` substrings in file names; `training.m` prints accuracy to the command window.

---

## 📄 License

MIT — see [LICENSE](LICENSE).
