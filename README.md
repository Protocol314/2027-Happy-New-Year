# 2027 New Year Fireworks in MATLAB

A single-file 3D particle animation script in MATLAB that celebrates the New Year with sequential fireworks spelling out **`2027`** and **`HAPPY NEW YEAR !!`**, exported directly as a 1080p MP4 video.

## Features

- **3D Particle Simulation:** Vectorized spring-damper physics, glowing dual-layer particles, and dynamic 3D camera movement.
- **Sequential Choreography:** 
  1. Four golden rockets launch into 3D space and burst sequentially into `2` → `0` → `2` → `7`.
  2. Sixteen white mini-rockets rapidly fire from the bottom to form `HAPPY NEW YEAR !!`.
- **True 1080p Off-Screen Rendering:** Uses `print('-RGBImage')` so the output video maintains a crisp `1920x1080` resolution regardless of your monitor's DPI scaling or window resizing during execution.
- **Zero Dependencies:** No external toolboxes, image assets, or font files required. All digit and alphabet strokes are procedurally generated.

## Requirements

- **MATLAB** (R2018b or newer recommended)
- No additional toolboxes needed (Note: if `imresize` triggers a toolbox warning on non-100% DPI setups, standard MATLAB base functions handle the rest).

## Usage

1. Clone this repository or download `fireworks_2027.m`.
2. Open MATLAB and run the script:
   ```matlab
   fireworks_2027
   ```
3. Choose your desired save location and filename in the file dialog prompt.
4. Wait for the animation loop to finish rendering (an 11-second video at 30 FPS, 330 frames total). You can freely move or resize the preview window while it renders.

## Customization

You can easily tweak the animation parameters inside `fireworks_2027.m`:
- **Frame Rate & Duration:** Adjust `fps` (default: `30`) and `nFrames` (default: `fps * 11`).
- **Colors:** Modify the RGB matrix `colors` to change the palette of the `2027` fireworks.
- **Text & Digits:** Update `digs` or `msg` (supported characters are defined in `getDigitStroke` and `getCharStroke`).

## License

This project is open-source and available under the [MIT License](LICENSE).
