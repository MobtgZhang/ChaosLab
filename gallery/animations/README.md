# Lorenz trajectory animation

The animation uses the classical Lorenz parameters, step `0.01`, integration interval `[0,24]`, and displays samples after time 3. From the project root, generate frames in a Qt-capable Octave session:

```octave
startup;
fig = figure('color','white','position',[0,0,560,440]);
graphics_toolkit(fig,'qt');
run = simulate('lorenz',struct('tspan',[0,24],'transient',3));
animate_trajectory(run,axes('parent',fig),struct('stride',85,'delay',0,'frame_dir','results/lorenz-frames'));
```

Encode with optional FFmpeg:

```sh
ffmpeg -framerate 8 -pattern_type glob -i 'results/lorenz-frames/frame-*.png' \
  -filter_complex 'scale=560:-1:flags=lanczos,split[a][b];[a]palettegen[p];[b][p]paletteuse' \
  -loop 0 gallery/animations/lorenz.gif
```
