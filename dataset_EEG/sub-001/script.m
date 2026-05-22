eeglab;
EEG = pop_loadxdf('sub-001_baseline.xdf','streamtype','EEG');
EEG.setname = 'sub-001_baseline';
EEG = eeg_checkset(EEG);


% resp = readtable('001_baseline.csv');

% EEG = pop_saveset(EEG,'filename','sub-001_baseline_clean.set','filepath',pwd);

% After you already did: EEG = pop_loadxdf(...)

eventsFile = fullfile(pwd, 'events_001_baseline.txt');  % adjust path if needed

% Replace existing messy XDF events with the provided events file
EEG = pop_importevent(EEG, ...
    'event',    eventsFile, ...
    'fields',   {'number','type','latency','duration'}, ... % matches header columns
    'skipline', 1, ...            % skip the header row
    'delim',    sprintf('\t'), ...% tab-delimited
    'timeunit', 1/EEG.srate, ...  % latency column is in samples -> convert to seconds internally [web:132]
    'append',   'no', ...         % erase old events and use these
    'align', NaN, ...        % <- do NOT align to old events
    'optimalign','off');     % <- do NOT auto-adjust sampling rate
EEG = eeg_checkset(EEG, 'eventconsistency');


respFile = fullfile(pwd, '001_baseline.csv');  % adjust path
R = readtable(respFile);

head(R)
size(R)


EEG = pop_eegfiltnew(EEG, 0.5, 80);      % band-pass [file:4]
EEG = pop_eegfiltnew(EEG, 49, 51, [], 1);% notch 50Hz [file:4]
EEG = pop_resample(EEG, 250);            % resample [file:4]
EEG = pop_reref(EEG, []);                % average ref [file:4]
EEG = eeg_checkset(EEG);


EEG = pop_saveset(EEG,'filename','sub-001_baseline_preICA.set','filepath',pwd);


EEG = pop_runica(EEG,'icatype','runica','extended',1);
EEG = eeg_checkset(EEG);



