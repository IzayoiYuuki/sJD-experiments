# A Sketched Block Jacobi–Davidson Method for Large-Scale Symmetric Eigenvalue Problems

This repository contains the experimental code for *A Sketched Block Jacobi–Davidson Method for Large-Scale Symmetric Eigenvalue Problems*.

**Authors:** Massimiliano Fasi, Stefan Güttel, Jingyu Liu, and Yuqi Liu.

## How to run

### 1. Download matrices and toolbox

Run `setup_sJDpaper`. It installs SSGET when necessary. Each matrix is downloaded
automatically by SSGET the first time an experiment uses it.

Also run `lib/download_lib.m`. Ensure that:

- `lib/` contains `RandomizedEigensolverToolbox/`.

### 2. Generate experimental data

Run the five experiment scripts:

```matlab
exp_JD
exp_sJD_blkdiag_sRR
exp_sJD_blkdiag_sHRR
exp_sJD_coupled_sRR
exp_sJD_coupled_sHRR
```

The five corresponding batch scripts in `sbatch/` can complete **steps 1 and 2**. Running all tests takes approximately **10 hours**.

### 3. Generate figures and tables

| Script | Output |
| --- | --- |
| `plot_reshistory` | Figure 1 and supplementary Figures S1–S10 |
| `plot_ratios` | Figure 2 |
| `print_correctness` | Table 2 in the paper and supplementary material |
| `print_performance` | Table 3 in the paper and supplementary material |
