exp_JD_settings;

for fileNo = fileNo_list
    mat_name = MatNames(fileNo);
    fprintf("\nMatrix: %s\n", mat_name);

    [A, ~] = readmatrix(MatrixIds(fileNo));

    N = size(A, 1);
    nev = nev_func(N);
    nex = nex_func(N, nev);

    [X, D, flag] = eigs(A, nev, 'smallestreal');
    d = diag(D);

    if flag == 0
        fprintf("all the eigenvalues converged\n");
    else
        fprintf("NOT all the eigenvalues converged\n");
    end

    save(data_path + "MATLABeigs_results" ...
        + "_" + mat_name ...
        + ".mat", "X", "d", "flag", '-v7.3');
end
