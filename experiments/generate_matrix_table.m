exp_JD_settings;

n_matrices = numel(MatrixIds);
Matrix = MatNames(1:n_matrices);
Matrix = Matrix(:);
mat_size = zeros(n_matrices, 1);
nnz_original = zeros(n_matrices, 1);
lambda_min = zeros(n_matrices, 1);
lambda_max = zeros(n_matrices, 1);
lambda_100 = zeros(n_matrices, 1);
delta = zeros(n_matrices, 1);
sigma = zeros(n_matrices, 1);

rng(0, "twister");
n_eigs = 102;
eig_tol = 1e-10;
res_tol = 1e-8;

for fileNo = 1 : n_matrices
    fprintf("Matrix %d/%d: %s\n", fileNo, n_matrices, MatrixIds(fileNo));

    % Get sigma and nnz(A).
    [A, ~, current_sigma, current_nnz] = readmatrix(MatrixIds(fileNo));
    sigma(fileNo) = current_sigma;
    nnz_original(fileNo) = current_nnz;
    mat_size(fileNo) = size(A, 1);

    % Compute smallest eigenvalues.
    eigs_options = struct();
    eigs_options.tol = eig_tol;
    eigs_options.maxit = 20000;
    eigs_options.p = min(mat_size(fileNo), 2 * n_eigs + 1);
    eigs_options.v0 = randn(mat_size(fileNo), 1);
    [V, D, flag] = eigs(A, n_eigs, "smallestreal", eigs_options);
    assert(flag == 0);

    % Check residuals.
    eigenvalues = real(diag(D));
    [eigenvalues, order] = sort(eigenvalues, "ascend");
    V = V(:, order);
    norm_A = norm(A, inf);
    residuals = V * diag(eigenvalues);
    residuals = A * V - residuals;
    relative_residuals = vecnorm(residuals, 2, 1)' ...
        / max(norm_A, eig_tol);
    assert(all(isfinite(relative_residuals)) && ...
      max(relative_residuals) < res_tol)

    % Extract required eigenvalues and compute delta.
    lambda_min(fileNo) = eigenvalues(1);
    lambda_100(fileNo) = eigenvalues(100);
    delta(fileNo) = eigenvalues(101) - eigenvalues(100);
    assert(lambda_min(fileNo) > 0)

    % Compute the largest eigenvalue.
    eigs_options.p = min(mat_size(fileNo), 20);
    eigs_options.v0 = randn(mat_size(fileNo), 1);
    [Vmax, Dmax, flag_max] = eigs(A, 1, "largestreal", eigs_options);
    assert(flag_max == 0);

    % Check residual.
    lambda_max(fileNo) = real(Dmax(1, 1));
    residual = norm(A * Vmax - Vmax * lambda_max(fileNo));
    relative_residual = residual ...
        / max(norm_A, eig_tol);
    assert(isfinite(relative_residual) && ...
      max(relative_residual) < res_tol)
end

matrix_table = table((1 : n_matrices)', Matrix, mat_size, nnz_original, ...
    lambda_min, lambda_max, lambda_max ./ lambda_min, lambda_100, delta, sigma, ...
    VariableNames=["No", "Matrix", "n", "nnz", "lambda_min", ...
        "lambda_max", "condition_number", "lambda_100", "delta", "sigma"]);
csv_path = fullfile(project_dir, "results", "data", "matrix_properties.csv");
writetable(matrix_table, csv_path);
