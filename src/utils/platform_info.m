function info = platform_info()
  root = fileparts(fileparts(fileparts(mfilename('fullpath'))));
  persistent host
  if isempty(host)
    host = struct('engine','GNU Octave','version',version(),'platform',computer(), ...
                  'kernel',uname().release,'cpu','unavailable','ram_kib',NaN);
    if isfile('/proc/cpuinfo')
      cpu = regexp(fileread('/proc/cpuinfo'),'(?m)^model name\s*:\s*([^\n]+)','tokens','once');
      if ~isempty(cpu), host.cpu = strtrim(cpu{1}); end
    end
    if isfile('/proc/meminfo')
      ram = regexp(fileread('/proc/meminfo'),'MemTotal:\s*([0-9]+)','tokens','once');
      if ~isempty(ram), host.ram_kib = str2double(ram{1}); end
    end
  end
  persistent cached_commit cached_dirty
  if isempty(cached_commit)
    [status, commit] = system(['git -C ', shell_path(root), ' rev-parse HEAD 2>/dev/null']);
    if status ~= 0, commit = 'unavailable'; end
    cached_commit = strtrim(commit);
    [status, changes] = system(['git -C ', shell_path(root), ' status --porcelain 2>/dev/null']);
    cached_dirty = status == 0 && ~isempty(strtrim(changes));
  end
  info = host;
  info.git_commit = cached_commit;
  info.git_dirty = cached_dirty;
  info.blas_threads = getenv('OPENBLAS_NUM_THREADS');
  info.omp_threads = getenv('OMP_NUM_THREADS');
  info.available_graphics_toolkits = available_graphics_toolkits();
end

function quoted = shell_path(path)
  tick = char(39);
  quoted = [tick,strrep(path,tick,[tick,char(92),tick,tick]),tick];
end
