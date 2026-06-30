# BrickBlast FPGA

BrickBlast is a hardware implementation of the classic brick breaker game built in VHDL for an FPGA development board. The design generates VGA video output and implements the paddle, ball, bricks, collision detection, game states, and input handling directly in digital logic.

Unlike a software game running on a processor, the gameplay and rendering logic are synthesized onto the FPGA.

## Features

1. VGA output at a 640 × 480 visible resolution
2. Four rows of eight destructible bricks
3. Player controlled paddle
4. Ball movement and wall collision detection
5. Paddle collision detection
6. Brick collision detection
7. Pause functionality
8. Start, gameplay, win, and game over states
9. Pushbutton controls for starting and restarting
10. ADXL345 accelerometer interface
11. Accelerometer output displayed on the seven segment displays
12. Modular VHDL architecture

## Gameplay

The player controls a paddle positioned near the bottom of the screen. The objective is to keep the ball in play while destroying all 32 bricks.

The ball changes direction when it collides with:

1. The left or right wall
2. The top of the screen
3. The paddle
4. An active brick

When the ball hits a brick, that brick is removed from the display.

The player wins when all bricks have been destroyed. The game ends if the ball passes below the paddle.

## Game States

The project uses a finite state machine with four states.

### Start

The game begins on the start screen and waits for the start pushbutton.

### Play

The paddle, ball, brick collisions, and game conditions are updated once per video frame.

### Game Over

The game enters the game over state when the ball reaches the bottom of the screen.

### Win

The game enters the win state when no active bricks remain.

## Display Colors

| Object or State | Color |
|---|---|
| Background | Black |
| Paddle | White |
| Ball | Yellow |
| Bricks | Cyan |
| Start screen | Blue |
| Game over screen | Red |
| Win screen | Green |

## Controls

| Input | Function |
|---|---|
| `KEY0` | Start the game |
| `KEY1` | Restart after winning or losing |
| `SW0` | Move paddle right |
| `SW1` | Move paddle left |
| `SW5` | Pause gameplay |

The switches are active high. Gameplay remains paused while `SW5` is enabled.

## Game Dimensions

### Paddle

| Property | Value |
|---|---:|
| Width | 80 pixels |
| Height | 12 pixels |
| Vertical position | 440 pixels |
| Movement speed | 8 pixels per frame |

### Ball

| Property | Value |
|---|---:|
| Size | 10 × 10 pixels |
| Starting position | `(315, 300)` |
| Horizontal speed | 2 pixels per frame |
| Vertical speed | 2 pixels per frame |

### Bricks

| Property | Value |
|---|---:|
| Rows | 4 |
| Columns | 8 |
| Total bricks | 32 |
| Brick width | 70 pixels |
| Brick height | 20 pixels |
| Gap between bricks | 6 pixels |
| Starting position | `(25, 40)` |

## Hardware Architecture

The project is divided into several VHDL components.

### `vga_lib.vhd`

Defines shared constants used throughout the design, including:

1. VGA timing values
2. Horizontal and vertical display limits
3. Game state encodings
4. Paddle dimensions and speed
5. Ball dimensions and speed
6. Brick grid dimensions and spacing

### `vga_sync_gen.vhd`

Generates the VGA timing signals:

1. Horizontal pixel counter
2. Vertical line counter
3. Horizontal synchronization
4. Vertical synchronization
5. Visible video enable signal

### `vga.vhd`

Contains the main game and rendering logic:

1. Finite state machine
2. Paddle movement
3. Ball position and direction
4. Wall collision detection
5. Paddle collision detection
6. Brick collision detection
7. Brick state storage
8. Win and loss detection
9. RGB pixel generation

The game state is updated on the rising edge of the vertical synchronization signal, producing one gameplay update per display frame.

### `top_level.vhd`

Connects the internal modules to the FPGA board:

1. VGA outputs
2. Board switches
3. Pushbuttons
4. Clock divider
5. ADXL345 accelerometer interface
6. Seven segment displays

### `adxl345_spi.vhd`

Communicates with the onboard ADXL345 accelerometer using SPI and outputs the measured X axis acceleration value.

The accelerometer value is displayed in hexadecimal across four seven segment displays. The current game implementation still uses switches for paddle movement.

### `decoder7seg.vhd`

Converts four bit hexadecimal values into seven segment display patterns.

### `clk_div.vhd`

Divides the board clock to generate the clock required by the VGA timing logic.

## Project Structure

```text
BrickBlast/
├── src/
│   ├── adxl345_spi.vhd
│   ├── clk_div.vhd
│   ├── decoder7seg.vhd
│   ├── top_level.vhd
│   ├── vga.vhd
│   ├── vga_lib.vhd
│   └── vga_sync_gen.vhd
├── archfile_brickblast/
└── README.md