function conn = connect(experimentFolder)
%CONNECT Get connection to experiment db (creating it if necessary)

arguments (Input)
    experimentFolder {mustBeFolder}
end

dbPath = fullfile(experimentFolder, "modyn.db");

% If the database exists, just return a connection to it
if isfile(dbPath)
    conn = sqlite(dbPath);
    return;
end

% Create it otherwise
conn = sqlite(dbPath, "create");

% Get raw files
rawFolder = fullfile(experimentFolder, 'raw');
rawFiles = dir(fullfile(rawFolder, "*.tif"));
if isempty(rawFiles), error("Image folder is empty."); end

% Make sure files are ordered by name
[~, idx] = sort({rawFiles.name});
rawFiles = rawFiles(idx);

% Create the experiments table (to store metadata)
createTableQuery = [ ...
    'CREATE TABLE IF NOT EXISTS metadata' ...
        '( id INTEGER PRIMARY KEY' ...
        ', date TEXT NOT NULL' ...
        ', mouse_id TEXT NOT NULL' ...
        ', name TEXT NOT NULL' ...
        ', first_acq INTEGER NOT NULL' ...
        ', last_acq INTEGER NOT NULL' ...
        ', width_px INTEGER NOT NULL' ...
        ', height_px INTEGER NOT NULL' ...
        ', frames INTEGER NOT NULL' ...
        ');'];

exec(conn, createTableQuery);

% Insert data into the table
firstFileParts = split(rawFiles(1).name, [".", "_"]);
lastFileParts = split(rawFiles(end).name, [".", "_"]);

filepath = fullfile(rawFiles(1).folder, rawFiles(1).name);
infoFile = imfinfo(filepath);

metadata = table;
metadata.date = string(firstFileParts{1});
metadata.mouse_id = string(firstFileParts{2});
metadata.name = string(firstFileParts{3});
metadata.first_acq = str2num(firstFileParts{end - 1});
metadata.last_acq = str2num(lastFileParts{end - 1});
metadata.width_px = infoFile(1).Width;
metadata.height_px = infoFile(1).Height;
metadata.frames = length(infoFile);
% metadata.SI = string(infoFile(1).Software);

sqlwrite(conn, "metadata", metadata);

% Create a table to store acquisition file list
createTableQuery = [ ...
    'CREATE TABLE IF NOT EXISTS acquisitions' ...
        '( id INTEGER PRIMARY KEY' ...
        ', filename TEXT NOT NULL' ...
        ', include BOOLEAN NOT NULL' ...
        ');'];

exec(conn, createTableQuery);

% Insert data into the table
acquisitions = table;
acquisitions.filename = string({rawFiles.name})';
acquisitions.include(:) = true;

sqlwrite(conn, "acquisitions", acquisitions);

% Create a table to store function call list
createTableQuery = [ ...
    'CREATE TABLE IF NOT EXISTS function_calls' ...
        '( id INTEGER PRIMARY KEY' ...
        ', date TEXT NOT NULL' ...
        ', name TEXT NOT NULL' ...
        ', git_commit TEXT NOT NULL' ...
        ');'];

exec(conn, createTableQuery);

% Create a table to store function call parameters
createTableQuery = [ ...
    'CREATE TABLE IF NOT EXISTS parameters' ...
        '( id INTEGER PRIMARY KEY' ...
        ', parameter TEXT NOT NULL' ...
        ', type TEXT NOT NULL' ...
        ', value TEXT NOT NULL' ...
        ', function_call_id INTEGER REFERENCES function_calls(id)' ...
        ');'];

exec(conn, createTableQuery);

end