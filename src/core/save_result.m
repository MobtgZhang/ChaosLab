function directory = save_result(result,root)
  if nargin < 2
    root = fullfile(fileparts(fileparts(fileparts(mfilename('fullpath')))),'results');
  end
  if isfield(result,'experiment_id')
    group = [result.experiment_id,'_',result.name];
    table = result.data.table;
    columns = result.data.columns;
    summary = result.data.summary;
  else
    group = result.model_id;
    table = [result.time,result.states];
    columns = [{'time'},arrayfun(@(index) sprintf('state_%d',index),1:size(result.states,2),'UniformOutput',false)];
    summary = sprintf('Simulation with %s; %d samples returned.',result.solver,numel(result.time));
  end
  if isempty(regexp(group,'^[A-Za-z0-9_]+$','once')), error('ChaosLab:Storage','Invalid result group.'); end
  if size(table,2)~=numel(columns), error('ChaosLab:Storage','CSV columns do not match stored values.'); end
  group_path = fullfile(root,group);
  if ~isfolder(group_path), mkdir(group_path); end
  [~,suffix] = fileparts(tempname(group_path));
  directory = fullfile(group_path,[strftime('%Y%m%dT%H%M%SZ',gmtime(time())),'-',suffix]);
  [created,message] = mkdir(directory);
  if ~created, error('ChaosLab:Storage','%s',message); end
  try
    result = portable_record(result);
    write_text(fullfile(directory,'config.json'),jsonencode(result.config));
    metadata = result.metadata;
    metadata.runtime_seconds = result.runtime;
    metadata.status = result.status;
    metadata.saved_at_utc = strftime('%Y-%m-%dT%H:%M:%SZ',gmtime(time()));
    write_text(fullfile(directory,'metadata.json'),jsonencode(metadata));
    save('-mat7-binary',fullfile(directory,'trajectory.mat'),'result');
    write_csv(fullfile(directory,'metrics.csv'),table,columns);
    write_text(fullfile(directory,'summary.md'),sprintf('# %s\n\n%s\n\nStatus: `%s`\n',group,summary,result.status));
  catch exception
    rmdir(directory,'s');
    rethrow(exception);
  end
end

function value = portable_record(value)
  if isa(value,'function_handle')
    value = struct('callback',func2str(value),'restorable',false);
  elseif isstruct(value)
    fields = fieldnames(value);
    for index = 1:numel(value)
      for key = 1:numel(fields)
        name = fields{key};
        value(index).(name) = portable_record(value(index).(name));
      end
    end
  elseif iscell(value)
    value = cellfun(@portable_record,value,'UniformOutput',false);
  end
end

function write_text(path,text)
  fid = fopen(path,'w');
  if fid<0, error('ChaosLab:Storage','Cannot write %s.',path); end
  close_file = onCleanup(@() fclose(fid));
  fprintf(fid,'%s\n',text);
end

function write_csv(path,data,columns)
  fid = fopen(path,'w');
  if fid<0, error('ChaosLab:Storage','Cannot write %s.',path); end
  close_file = onCleanup(@() fclose(fid));
  fprintf(fid,'%s\n',strjoin(columns,','));
  format = [repmat('%.17g,',1,numel(columns)-1),'%.17g\n'];
  fprintf(fid,format,data.');
end
