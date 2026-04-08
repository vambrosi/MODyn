function record(experimentFolder, fHandle, parameters)
%RECORD Adds function execution to the experiment records

arguments (Input)
    experimentFolder
    fHandle function_handle
    parameters struct
end

%% Connect to SQLite database
conn = db.connect(experimentFolder);

%% Append function call to database

% Store function name, time it was called, and git commit id.
repo = gitrepo;

fTable = table;
fTable.name = string(functions(fHandle).function);
fTable.date = string(datetime("now"), 'yyyy-MM-dd HH:mm:ss'); 
fTable.git_commit = repo.LastCommit.ID;

sqlwrite(conn, "function_calls", fTable);

%% Append parameter values to database

% Get id of the last insert
idQuery = "SELECT last_insert_rowid()";
idResponse = fetch(conn, idQuery);
fID = idResponse{1,1};

% Get parameter names
parameterNames = string(fieldnames(parameters));
nParameters = length(parameterNames);

% Initialize arrays
parameterTypes = strings(nParameters, 1);
parameterValues = strings(nParameters, 1); 

for iParameter = 1:nParameters
    % Get parameter
    parameterName = parameterNames{iParameter};
    parameterValue = parameters.(parameterName);

    % Add its type and value as strings to the table
    parameterTypes(iParameter) = class(parameterValue);
    parameterValues(iParameter) = string(parameterValue);
end

% Collate results into a table
parametersTable = table;
parametersTable.parameter = parameterNames;
parametersTable.type = parameterTypes;
parametersTable.value = parameterValues;
parametersTable.function_call_id(:) = fID;

% Append that table to the parameters table
sqlwrite(conn, "parameters", parametersTable);

%% Close connection
close(conn);

end