# Neural Activity During Analogical Reasoning

**A Partial Group-Level fMRI Replication of Whitaker et al. (2018)**

**Alexander Berrio**  
Graduate Institute of Mind, Brain, and Consciousness, Taipei Medical University, Taipei, Taiwan  
Course: Functional Magnetic Resonance Imaging (2026)

## Scope

For my fMRI mini-project, I decided to partially replicate the study by Whitaker et al. (2018), focusing on one particular contrast (Analogy > Semantic). Since the authors had already preprocessed the data and performed the first-level analysis, I used their spatially registered individual-level contrast maps (COPE 4) instead of the raw fMRI time series. Also, given the scope of my hypothesis, I did not replicate the analyses on the effects of age.

## Data and attribution

- **Original study:** Whitaker, K. J., Vendetti, M. S., Wendelken, C., & Bunge, S. A. (2018). *Neuroscientific insights into the development of analogical reasoning*. **Developmental Science, 21**(2), e12531. https://doi.org/10.1111/desc.12531
- **Original dataset and documentation:** https://github.com/KirstieJane/NORA_WhitakerVendetti_DevSci2017
- **Input data:** `DATA/REGISTERED_INDIV_STATISTICAL_MAPS/cope4_filtered_func_data.nii.gz` and `DATA/mri_subject_ids.txt`.
- **Behavioral data:** `WhitakerVendetti_BehavData.csv` (I used this file to obtain the characteristics of my sample).

I have not included the original fMRI dataset in this repository. The data can be downloaded from the authors' repository linked above, where one can also find the corresponding licensing and citation instructions.

## Methods

- **Participants:** 30 (randomly selected from the original 95 using MATLAB with a fixed seed, `rng(2026, 'twister')`, followed by `randperm`). I then sorted the indices of the selected volumes. The correspondence between these indices and the participant IDs can be found in `selected30.csv`.
- **Sample:** 19 participants coded as male and 11 as female; mean age 12.54 ± 3.86 years (range 6.91–18.47).
- **Analysis:** Second-level one-sample t-test (I did not include age or sex as covariates).
- **Software:** MATLAB, SPM25 and Mango.
- **Contrast:** Analogy > Semantic (group T-statistic map: `spmT_0001.nii`).
- **Inference:** Whole-brain voxel-level family-wise error (FWE)-corrected p < .05, with k = 0.
- **Atlas:** Neuromorphometrics (SPM).
- **Visualization:** Mango (using an MNI anatomical template).

I need to make clear, though, that after estimating the model and defining the contrasts with the MATLAB script, I set the FWE threshold myself in the Results interface of SPM. The script does not automatically apply the threshold or export the thresholded results.

## How to reproduce my group-level analysis

1. Install MATLAB and add SPM25 to the MATLAB path. SPM12 might also work, though I used SPM25 for my mini-project.
2. Download `cope4_filtered_func_data.nii.gz` and `mri_subject_ids.txt` from the authors' repository and unzip the `.nii.gz` file to obtain the 4D NIfTI `.nii` file.
3. Save `cope4_filtered_func_data.nii` and `mri_subject_ids.txt` in `C:\fMRI\Analogy` (the folder I used for my analysis). If you want to use another folder, change the `dataDir` variable at the top of `run_analogy_secondlevel.m`.
4. Make sure the script is on your MATLAB path and run:

   ```matlab
   run_analogy_secondlevel
   ```

5. After running the script, you should find a folder called `group_30_analogy_gt_semantic` with the SPM group model, contrast images, batch specification and list of selected participants.
6. Go to Results in SPM, select the positive contrast (Analogy > Semantic) and set the height threshold to FWE-corrected p < .05, with no extent threshold (k = 0). You can compare your peak statistics with those in `SPM_results_table.csv`.

**Note:** If there is already an `SPM.mat` file in the output folder, the script will not overwrite it. Hence, if you want to run the analysis again, use a new output folder. Given that the script uses a fixed seed and the same ordering of the 4D volumes, you should get the same 30 participants as those in `selected30.csv`.

## Results

In total, I got two peaks that passed the whole-brain voxel-level FWE threshold (p < .05, df = 29). The coordinates, T-values, corrected peak-level p-values and cluster sizes are shown in the table below.

| Neuromorphometrics atlas label | MNI x, y, z (mm) | T(29) | Peak pFWE | Cluster extent (voxels) |
|---|---|---:|---:|---:|
| Right precuneus | 2, -66, 50 | 7.47 | .003 | 5 |
| Right cerebral white matter | 38, -66, 36 | 6.86 | .017 | 1 |

The strongest peak was in the right precuneus. As for the second peak, the Neuromorphometrics atlas labeled it as white matter, so I couldn't confidently attribute a specific cortical location or function to it.

Regarding the comparison between my results and those of Whitaker et al. (2018), there are two methodological differences to keep in mind. First, the sample size: mine was 30 participants vs. 95 in their study. Second, the statistical method: I used voxel-level FWE correction in SPM25, while in their study they used permutation-based cluster inference in FSL. Therefore, the two analyses should not be assumed to be statistically equivalent.

Also, it is worth mentioning that I did not measure the spatial overlap between the two maps.

![Mango three-view visualization of the thresholded Analogy > Semantic contrast](figures/Mango_Three_View_FWE05.webp)

*Figure 1. Whole-brain FWE-corrected Analogy > Semantic activation in 30 participants, visualized on an MNI anatomical template in Mango (voxel-level pFWE < .05, k = 0).*

## Files

- `run_analogy_secondlevel.m`: This was the MATLAB/SPM script I used for the second-level analysis.
- `selected30.csv`: Contains the indices of the 30 selected volumes and their corresponding participant IDs.
- `SPM_results_table.csv`: This file contains the statistical table I exported from SPM using the whole-brain FWE threshold reported above.
- `figures/Mango_Three_View_FWE05.webp`: Here you can see the screenshot of my results in Mango (for documentation only).

## Interpretation and limitations

Also, some of the posterior activation could have to do with the differences in visual stimulus complexity and not analogical reasoning per se. Ultimately, given that I employed a smaller sample and also used the first-level contrast images from the original study to run a new group-level one-sample t-test, my study should be understood as a partial group-level replication. In other words, I did not repeat preprocessing or replicate the first-level or age-related analyses.
