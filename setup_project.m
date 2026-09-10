function projectRoot = setup_project()
%SETUP_PROJECT Prepare MATLAB path for this repository.
%   Adds project folders to the MATLAB path and switches the current
%   folder to the repository root so existing scripts that write to
%   ./figures continue to work.

projectRoot = fileparts(mfilename('fullpath'));

addpath(genpath(fullfile(projectRoot, 'scripts')));
addpath(genpath(fullfile(projectRoot, 'models')));
addpath(genpath(fullfile(projectRoot, 'data')));

cd(projectRoot);

fprintf('Bitirme-Projesi hazir.\n');
fprintf('Project root: %s\n', projectRoot);
end
