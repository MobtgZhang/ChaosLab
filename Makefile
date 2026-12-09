OCTAVE ?= octave-cli
OCTAVE_GUI ?= octave

.PHONY: all demo test test-long test-graphics test-gui experiments benchmark

all: test

demo:
	$(OCTAVE) --quiet --no-init-file --eval "startup; run_demo;"

test:
	$(OCTAVE) --quiet --no-init-file --eval "startup; run_tests('quick');"

test-long:
	$(OCTAVE) --quiet --no-init-file --eval "startup; run_tests('long');"

test-graphics:
	$(OCTAVE) --quiet --no-init-file --eval "startup; run_tests('graphics');"

test-gui:
	xvfb-run -a $(OCTAVE_GUI) --quiet --no-init-file --no-gui --eval "startup; run_tests('gui');"

experiments:
	$(OCTAVE) --quiet --no-init-file --eval "startup; for id=run_experiment(), [result,path]=run_experiment(id{1}); fprintf('%s: %s\\n%s\\n',id{1},result.data.summary,path); end;"

benchmark:
	$(OCTAVE) --quiet --no-init-file --eval "startup; solvers=benchmark_solvers(); fractals=benchmark_fractals(); scans=benchmark_parameter_scan(); save('-mat7-binary','results/benchmarks.mat','solvers','fractals','scans'); disp(solvers.median_seconds); disp(fractals.median_seconds); disp(scans.median_seconds);"
