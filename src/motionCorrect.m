function motionCorrect(experimentFolder, parameters)
%MOTIONCORRECT Uses PatchWarp to motion correct the raw files.

arguments (Input)
    experimentFolder {mustBeFolder}
    
    % General parameters
    parameters.n_ch = 1;
    parameters.align_ch = 1;
    parameters.save_ch = 1;
    parameters.run_rigid_mc = 1;
    parameters.run_affine_wc = 1;

    % Parameter for downsampled motion corrected tiff stacks
    parameters.downsample_frame_num = 50;

    % Number of workers for parallel processing
    parameters.worker_num = 0; 

    % Parameters for rigid motion correction
    parameters.rigid_norm_method = 'rank';
    parameters.rigid_norm_radius = 32;
    parameters.rigid_template_tiffstack_num = 5; 
    parameters.rigid_template_block_num = 5;
    parameters.rigid_template_threshold = 0.2;
    parameters.rigid_template_center_frac = 0.8;                               
    parameters.rigid_template_fftdenoise = false;

    % Parameters for warp correction
    parameters.transform = 'affine';
    parameters.affine_norm_radius = 32;
    parameters.warp_pyramid_levels = 1;
    parameters.warp_pyramid_iterations = 50;
    parameters.warp_template_tiffstack_num = 7;
    parameters.warp_movave_tiffstack_num = 1;
    parameters.warp_blocksize = 8;
    parameters.warp_overlap_pix_frac = 0.15;
    parameters.edge_remove_pix = 0;
    parameters.n_split4warpinit = 6;
    parameters.affinematrix_rho_threshold = 0.5;
    parameters.affinematrix_medfilt_tiffstack_num = 1;
    parameters.affinematrix_abssum_threshold = 50;
    parameters.affinematrix_abssum_jump_threshold = 10;

    % Option to disable making local copies
    parameters.network_temp_copy = 1;
end

% Get the raw folder and save folder directory
rawFolder = fullfile(experimentFolder, "raw");
mcorFolder = fullfile(experimentFolder, "processed", "mcor", "patchwork");

% Add to the parameters
parameters.source_path = rawFolder;
parameters.save_path = mcorFolder;

% Default value of worker_num is the number of available CPU cores.
if parameters.worker_num == 0   
    cluster_properties = parcluster('local');
    parameters.worker_num = cluster_properties.NumWorkers;
end

% Record parameters of this function
db.record(experimentFolder, @motionCorrect, parameters);

% Call patchwarp to do the all the work
patchwarp(parameters);

end