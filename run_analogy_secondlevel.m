function run_analogy_secondlevel()
% Mini-project: Whitaker et al. (2018) analogical reasoning dataset.
% Reproducible 30-subject, second-level SPM analysis of COPE4:
% Analogy > Semantic.
%
% Prerequisites: SPM12 or SPM25 on the MATLAB path, and the unzipped
% cope4_filtered_func_data.nii plus mri_subject_ids.txt in dataDir.
%
% This is a new group-level analysis of authors' already-estimated
% first-level contrast images. It does not redo preprocessing.

    dataDir = 'C:\fMRI\Analogy'; % Change only if your files are elsewhere.
    niiFile = fullfile(dataDir, 'cope4_filtered_func_data.nii');
    idFile  = fullfile(dataDir, 'mri_subject_ids.txt');
    outDir  = fullfile(dataDir, 'group_30_analogy_gt_semantic');

    assert(exist(niiFile, 'file') == 2, 'Cannot find %s', niiFile);
    assert(exist(idFile, 'file') == 2, 'Cannot find %s', idFile);
    assert(exist('spm_vol', 'file') == 2, 'SPM is not on the MATLAB path.');

    spm('defaults', 'FMRI');
    spm_jobman('initcfg');

    V = spm_vol(niiFile);
    ids = strtrim(string(readlines(idFile)));
    ids = ids(strlength(ids) > 0);
    assert(numel(V) == 95, 'Expected 95 volumes; found %d.', numel(V));
    assert(numel(ids) == numel(V), 'Participant ID count does not match image volumes.');

    % Select participants independently of their brain responses.
    rng(2026, 'twister');
    selected = sort(randperm(numel(V), 30));
    T = table(selected(:), ids(selected(:)), ...
        'VariableNames', {'Volume', 'SubjectID'});

    if ~exist(outDir, 'dir'), mkdir(outDir); end
    if exist(fullfile(outDir, 'SPM.mat'), 'file') == 2
        error('An analysis already exists in %s. Preserve it or choose a new output folder.', outDir);
    end
    writetable(T, fullfile(outDir, 'selected30.csv'));
    disp(T);

    % One 3D contrast map (one indexed 4D frame) per participant.
    scans = arrayfun(@(i) sprintf('%s,%d', niiFile, i), selected, ...
        'UniformOutput', false);
    scans = scans(:);

    matlabbatch = {};
    matlabbatch{1}.spm.stats.factorial_design.dir = {outDir};
    matlabbatch{1}.spm.stats.factorial_design.des.t1.scans = scans;
    matlabbatch{1}.spm.stats.factorial_design.cov = ...
        struct('c', {}, 'cname', {}, 'iCFI', {}, 'iCC', {});
    matlabbatch{1}.spm.stats.factorial_design.multi_cov = ...
        struct('files', {}, 'iCFI', {}, 'iCC', {});
    matlabbatch{1}.spm.stats.factorial_design.masking.tm.tm_none = 1;
    matlabbatch{1}.spm.stats.factorial_design.masking.im = 1;
    matlabbatch{1}.spm.stats.factorial_design.masking.em = {''};
    matlabbatch{1}.spm.stats.factorial_design.globalc.g_omit = 1;
    matlabbatch{1}.spm.stats.factorial_design.globalm.gmsca.gmsca_no = 1;
    matlabbatch{1}.spm.stats.factorial_design.globalm.glonorm = 1;

    matlabbatch{2}.spm.stats.fmri_est.spmmat = {fullfile(outDir, 'SPM.mat')};
    matlabbatch{2}.spm.stats.fmri_est.write_residuals = 0;
    matlabbatch{2}.spm.stats.fmri_est.method.Classical = 1;

    matlabbatch{3}.spm.stats.con.spmmat = {fullfile(outDir, 'SPM.mat')};
    matlabbatch{3}.spm.stats.con.consess{1}.tcon.name = 'Analogy > Semantic';
    matlabbatch{3}.spm.stats.con.consess{1}.tcon.weights = 1;
    matlabbatch{3}.spm.stats.con.consess{1}.tcon.sessrep = 'none';
    matlabbatch{3}.spm.stats.con.consess{2}.tcon.name = 'Semantic > Analogy';
    matlabbatch{3}.spm.stats.con.consess{2}.tcon.weights = -1;
    matlabbatch{3}.spm.stats.con.consess{2}.tcon.sessrep = 'none';
    matlabbatch{3}.spm.stats.con.delete = 0;

    save(fullfile(outDir, 'batch_secondlevel.mat'), 'matlabbatch', 'selected');
    spm_jobman('run', matlabbatch);
    fprintf('\nFinished. Examine group results in: %s\n', outDir);
    fprintf('Primary contrast: SPM{T} map spmT_0001.nii, df=29.\n');
end
