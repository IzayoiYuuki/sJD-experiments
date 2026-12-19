# A Sketched Block Jacobi–Davidson Method for Large-Scale Symmetric Eigenvalue Problems

This repository contains the code to replicate the experiments in the manuscript listed below.

> Massimiliano Fasi, Stefan Güttel, Jingyu Liu, and Yuqi Liu. (2026) *A Sketched Block Jacobi–Davidson Method for Large-Scale Symmetric Eigenvalue Problems*.

## How to run

### 1. Installing dependencies

These experiments have two external dependencies:
+ the [RISE Toolbox](https://github.com/IzayoiYuuki/RISE), a collection of symmetric eigensolvers for MATLAB; and
+ [ssget](http://sparse.tamu.edu/files/ssget.tar.gz), a MATLAB interface to the SuiteSparse Matrix Collection.

From the repository root, run `setup_sJDpaper` in MATLAB at the start of each session. This function installs missing dependencies in `deps/`, adds the required directories to the MATLAB path, and creates the results directories.

### 2. Generating the experimental data

Run the six scripts below in MATLAB. The full experiment uses Linux, MATLAB R2026a, and Parallel Computing Toolbox. On Windows and macOS the scripts run one small test configuration. The postprocessing scripts expect the full Linux results.

| Script | Description |
|---|---|
| `exp_MATLABeigs`         | Compute reference eigenpairs with MATLAB `eigs` |
| `exp_JD`                 | Run standard block Jacobi–Davidson (BJD)                  |
| `exp_sJD_blkdiag_sRR`    | Run sketched BJD with decoupled correction equations and sRR  |
| `exp_sJD_blkdiag_sHRR`   | Run sketched BJD with decoupled correction equations and sHRR |
| `exp_sJD_coupled_sRR`    | Run sketched BJD with coupled correction equations and sRR   |
| `exp_sJD_coupled_sHRR`   | Run sketched BJD with coupled correction equations and sHRR  |

The `sbatch/` directory contains six Slurm scripts that install the dependencies and run the corresponding MATLAB scripts. Tweaks will likely be necessary to use them on a chosen HPC system. Running all tests took approximately 10 hours on a node with 1 TiB of RAM and two Intel Xeon Gold 6226R processors running at 2.90 GHz.

### 3. Generating the figures and tables

The figures and tables in the manuscript and corresponding supplementary material can be generated using the scripts in the `postprocessing` directory. The figures in the manuscript are generated using `pgfplots`, which reads the data from `.csv` as follows.

| Script | Generated `.csv` file | Corresponding figure or table |
| --- | --- | --- |
| `generate_matrix_table`      | `matrix_properties.csv`            | Table 1                |
| `generate_correctness_table` | `correctness_data.csv`             | Table 2                |
| `generate_performance_table` | `performance_data.csv`             | Table 3                |
| `generate_residual_table`    | `residual_data.csv`                | Table 4                |
| `generate_reshistory_data`   | `<matrix>_beta_<beta>_nu_<nu>.csv` | Figures 1 and S1–S10   |
| `generate_timings_data`      | `timings_beta_<beta>_nu_<nu>.csv`  | Figure 2, S11, and S12 |

The following five scripts generate a good MATLAB approximation.

| Script                  | Corresponding figure or table |
| --- | --- |
| `plot_reshistory`        | Figures 1 and S1–S10          |
| `plot_ratios`            | Figures 2, S11, and S12       |
| `generate_matrix_table`  | Table 1                       |
| `print_correctness`      | Table 2                       |
| `print_performance`      | Tables 3 and 4                |
