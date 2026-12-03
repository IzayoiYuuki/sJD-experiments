function download_matrices()
%DOWNLOAD_MATRICES Download missing paper matrices from SuiteSparse.
matrix_dir = fileparts(mfilename("fullpath"));
matrices = [
    "PARSEC",       "Si5H12";
    "PARSEC",       "SiO";
    "GHS_indef",    "mario001";
    "Schenk_IBMNA", "c-65";
    "Andrews",      "Andrews";
    "PARSEC",       "Ga3As3H12";
    "Mulvey",       "finan512";
    "PARSEC",       "Si34H36";
    "PARSEC",       "Ga10As10H30";
    "PARSEC",       "SiO2"
];
options = weboptions('Timeout', 120, 'UserAgent', 'Mozilla/5.0');

for it_matrix = 1 : size(matrices, 1)
    filename = matrices(it_matrix, 2) + ".mat";
    target_path = fullfile(matrix_dir, filename);
    if isfile(target_path)
        continue;
    end
    url = "https://sparse.tamu.edu/mat/" ...
        + matrices(it_matrix, 1) + "/" + filename;
    fprintf('Downloading %s from SuiteSparse...\n', filename);
    % Publish only complete files, including when several jobs start together.
    temp_path = string(tempname(matrix_dir)) + ".mat";
    try
        websave(temp_path, url, options);
        movefile(temp_path, target_path, 'f');
    catch exception
        if isfile(temp_path)
            delete(temp_path);
        end
        rethrow(exception);
    end
end
end
