# Known Issues & Required Assets

## Missing ML Models (Store Blocking)
- **TFLite Models**: The AI Upscaling (Real-ESRGAN/ESRGAN-lite) and Background Removal (MODNet) models built in Milestone 3 are too large to be committed to the code repository.
- **Resolution**: Before submitting the app to the App Store or Google Play, you MUST manually download the quantized `.tflite` model files and place them in the `assets/models/` directory. If these files are not present, the AI tools will crash or throw a "Model not found" exception.

## Office Conversion Fidelity
- **PDF → Office**: The conversion to Word, PowerPoint, and Excel is strictly **text-only**. It uses structural approximations (e.g. splitting strings on large gaps to guess spreadsheet columns) rather than true layout reconstruction. Images, fonts, and complex tables are entirely discarded. This is documented in-app via a permanent warning banner on the tool screen.
- **Office → PDF**: Similarly, converting from DOCX/PPTX/XLSX to PDF only extracts raw text strings from the OpenXML files. It does not preserve the document's original styling.

## Memory on Low-End Devices
- Several tools (PDF Compress, Redact, Compare, PDF→Image) rely on rasterizing PDF pages to bitmaps (`pdfrx` rendering). On 200+ page PDFs or high-DPI scans, this can consume significant RAM. We have mitigated this by using `compute()` isolates and sequentially processing pages, but absolute low-end Android devices with 2GB RAM may still experience OOM (Out of Memory) kills if rendering extremely dense 50MP pages.

## Milestone 7 Deferred Backlog
- **B4 (Before/After Slider Sweep):** The slider is fully implemented in Compress and Resize, but sweeping it to Upscale and Background Removal was deferred.
- **B9 (Contextual Suggestions):** The `NextStepCard` widget exists but is not wired to the success state handlers of Merge, Scan, and Resize.
- **B2 (Non-destructive History):** Deferred. Preserving original files alongside versioned copies requires migrating the local file manager state to a SQLite database.
- **B6 ("Already Optimized" detection):** Currently only implemented for Compress/Resize. Needs logic to detect if Upscale or PDF Compress yields larger outputs.

## Recipe Execution Constraint
- **MANUAL QA BLOCKER:** The "Scan & Secure Document" recipe (a 4-step chain including Scan, OCR, Compress, Protect) has the `isConfigureMode` architecture wired up, but has **not been runtime-tested end-to-end**. A manual QA pass on a physical device is strictly required before store submission.
