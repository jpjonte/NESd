# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).

## [Unreleased]

### Added
- Bindable Next Frame action
- Android: Touch controls vibrate on press, enabled by default
- Games can be marked as favorite, showing up first in the main menu
- Added setting to remove the sprite limit
- Desktop and web: Drop a ROM onto the window to open it
- Added support for Waixing MMC3 (Mappers 74 and 192) and TQROM (Mapper 119)
- Added support for BNROM / NINA-001 (Mapper 34) and BxROM with WRAM (Mapper 241)
- The file picker can be sorted by name, last played or last modified
- Added support for Bandai discrete boards (Mappers 70 and 152)
- Added support for Nanjing FC-001 (Mapper 163)
- Added support for Jaleco J87 (Mapper 87)
- Settings export and import
- Added support for CNROM with CHR-ROM copy protection (Mapper 185)
- Added a performance graph page to the website

### Changed
- The website moved to https://nesd.app, and the web app to https://nesd.app/play/

### Fixed
- Opening an invalid ROM while a game is running no longer ends that game without saving
- Fixed battery save RAM for Namco 163
- Fixed colors in vertically flipped 8x16 sprites
- DMA reads now handle bus conflicts like real hardware
- Improved DMC DMA accuracy
- DMC sample rate changes take effect at the same moment as on real hardware
- Improved PPU read/write timing
- Improved sprite rendering accuracy

## [0.21.3] - 2026-10-01

### Added
- Bindable hard reset (power cycle) action
- VT03 CPU opcode scrambling

### Fixed
- ROMs with a PlayChoice-10 console type in the header can now be loaded
- Fixed incorrect palette colors in VT03 games

## [0.21.2] - 2026-09-29

### Added
- AppImages now contain update information

### Fixed
- On Linux, the window no longer opens larger than the screen

## [0.21.1] - 2026-09-28

### Changed
- AppImages are now named `nesd.<version>.x86_64.AppImage` / `nesd.<version>.aarch64.AppImage`

### Fixed
- NESd runs on Ubuntu 22.04 and other older distros again

## [0.21.0] - 2026-09-26

> NESd is now available on Google Play! 🥳 Get it at https://play.google.com/store/apps/details?id=dev.jpj.nesd

### Added
- Color Dreams (mapper 11) support
- AVE NINA-03/NINA-06 (mapper 79) and Sachen 3015 (mapper 146) support
- Undo Load State
- Screenshot action (F12 by default) that saves the current frame 
- The web version can be installed to the home screen with offline support
- OAM corruption: sprites glitch like on real hardware
- The web version can start a ROM from a link

### Changed
- Improved emulation performance

### Fixed
- Fixed minor bugs in multiple CPU instructions
- Fixed an issue with the open bus implementation
- More accurate APU frame interrupt flag
- Fixed an inaccuracy in the controller input implementation
- More accurate PPU implementation
- More accurate sprite evaluation

## [0.20.0] - 2026-09-16

### Added
- Konami VRC2 and VRC4 (mappers 21, 22, 23, 25) support
- Sunsoft FME-7 (mapper 69) support
- In-app palette editor with live preview and export
- Search field in Settings
- Auto save now also saves when quitting a game or quitting NESd
- Most screens now show input hints for the current input method
- The Previous Tab and Next Tab actions now page through the recent ROMs and save states
- All settings can now be changed with the keyboard or a gamepad

### Changed
- The main menu and file picker now show that they're loading a ROM
- Improved gamepad and keyboard menu navigation
- Improved file picker list speed on Android
- Increased process priority on macOS
- The privacy policy now describes the website's statistics

### Fixed
- Battery saves, save states, and thumbnails are matched to a ROM and not its filename
- Cheats and breakpoints are matched to a ROM and not its filename
- UNROM (mapper 2) games larger than 256 KiB now reach all of their banks
- Short Zapper trigger pulls are no longer ignored
- Two ROMs with the same file name no longer share their saves, save states, and breakpoints
- Quitting NESd no longer loses the SRAM save it was writing
- The file picker now stays open when a ROM fails to load
- Fixed the file picker freezing on Android in large directories
- The web version now has sound on plain HTTP
- Fixed APU length counter halt and reload write timing
- Fixed DMC DMA idle cycle reads
- Fixed the sprite overflow flag set timing

## [0.19.0] - 2026-09-06

> **One more Android tester needed!**  
> 
> Tell your friends, tell your mom, tell your dog!
> Once we have twelve testers, the 14-day period begins, and we'll be on the final stretch to the Play Store.
> 
> Sign up in [Discussions](https://github.com/jpjonte/NESd/discussions/322)!

### Added
- Implemented UNROM 512 (mapper 30)
- Implemented VT03 OneBus (mapper 256)
- Rewind now has a timeline scrubber
- Added multiple color palettes
- Palettes can now be imported from `.pal` files
- ROMs can now be loaded from `.7z` archives
- Added an xBR-style upscaling filter
- Gamepads now work out of the box with a default mapping
- Added an audio mixer
- Folders inside an archive can now be browsed
- Implemented open bus for the CPU and PPU

### Changed
- The emulator now runs on the fastest CPU cores on Android
- Decluttered the settings screen
- Gamepad bindings now name a slot ("Gamepad 1") instead of a device. Existing bindings are migrated
- Controls settings show the detected gamepads
- Reset now behaves like the console's reset button

### Fixed
- Fixed audio underruns on devices that read audio in large bursts
- Fixed audio underruns and slowdown with rewind enabled on lower-end devices
- Broken save states no longer stop games from starting
- Broken save states are marked in the save state picker
- Fixed the logo being cut off on the Android splash screen
- Fixed a crash when a game writes a full 256 bytes to the PPU's OAM data register
- Fixed the PPU skipping a cycle on odd frames while rendering is turned off
- Turning NMI on while the PPU is already in vblank now triggers an NMI right away
- Fixed skipped IRQs on MMC3 games
- Fixed MMC3 scanline counter being off by one
- Fixed sprite data getting discarded while rendering is off
- Fixed color emphasis applying an inverted tint
- Fixed color emphasis on PAL
- ROM and archive file extensions are now matched case-insensitively
- Fixed opening a ROM from inside a zip archive on Windows
- Fixed inconsistent zip archive handling depending on how you opened it
- Fixed broken settings crashing NESd on start
- Fixed some dummy reads occurring at the wrong address
- Fixed APU frame counter timing
- Fixed DMC samples playing one CPU cycle per bit too slowly
- Fixed NMI timing
- Fixed sprite DMA finishing one CPU cycle early
- Fixed DMC sample fetches stalling the CPU for the wrong number of cycles
- Fixed palette reads through PPUDATA
- PPU addresses 0x3000-0x3eff now mirror the nametables like real hardware

## [0.18.0] - 2026-08-30

**Two more Android testers needed!**  
Google Play requires 12 testers to opt in and use an app for 14 days before it can be published. 10 people have signed up so far! If you'd like to help NESd reach the Play Store, sign up in [Discussions](https://github.com/jpjonte/NESd/discussions/322).

### Added
- Play NESd in the browser at https://nesd.jpj.dev/play/, with a self-hostable Docker image (ghcr.io/jpjonte/nesd)
- Implemented GPU rendering on Linux and Windows
- Added Turbo for the A and B buttons on both controllers, with a configurable speed
- Fast-forward speed is configurable: 2x (default), 3x, 4x, max (without audio)
- Fast-forward now plays audio
- The file picker now supports letter skipping on a gamepad: the Previous/Next Tab actions jump to the previous/next starting letter
- Added a Swap Duty Cycles toggle to the Audio settings
- Added a Low Pass Filter toggle to the Audio settings
- Added overscan settings, configurable per side, 8px top and bottom by default
- Multiple video filters can now be activated at once
- The debug overlay now includes a frame time graph, splitting each frame into emulation work and pacing sleep
- Added an Audio settings tool
- Emulator tools can now be navigated with a gamepad
- Tools can now be focused using the "Focus Tools" action
- The log viewer now colors log levels and channels and supports text search
- Nightly and branch builds now show a build id in the About dialog and the startup log

### Changed
- Video filters (CRT, smooth) can now run on top of the GPU renderer instead of forcing a fallback to the CPU renderer
- Updated default settings for new users: Auto load is enabled and scaling is set to "smooth"
- The main menu buttons now sit in a single row below the recent ROM list, so the ROM grid gets more rows on wide screens like the Steam Deck
- Recent ROM thumbnails now fade in and show a progress indicator when they take a while to load
- Holding a gamepad button in menus now speeds up the repeat rate over time
- Cancel on a gamepad (Escape on the keyboard) in the file picker now goes back one directory
- The log viewer now opens at the Info level and tags telemetry lines as Debug
- The About button moved from the main menu to the General settings tab
- The "Quit NESd" button is no longer shown on Android
- Flatpak nightlies are now published to the main jpj.dev Flatpak repo. Existing nightly installs show a message pointing at the new repo

### Fixed
- Fixed the Zapper registering hits on the wrong target
- Fixed the CRT filter's scanlines rendering as one giant scanline
- Fixed constant audio crackling on some Android devices
- Fixed audio stutters due to inconsistent timers
- Fixed the "Save states" entry in the recent ROM context menu doing nothing when no game is running
- Fixed controller focus getting stuck in the file picker's search bar
- Fixed Escape quitting to the main menu instead of opening the in-game menu after resuming the game with Enter
- The Android status and navigation bars are now hidden by default
- Keys that are not bound to anything no longer trigger UI shortcuts while in game
- Fixed the main menu logo appearing late
- Fixed ROMs being loaded before the ROM database is ready
- Fixed emulator tools swallowing input and Escape quitting to main menu instead of opening the in-game menu
- Fixed not all architectures being published to the Flatpak repo
- Fixed a ROM path passed on the command line not starting automatically

## [0.17.0] - 2026-08-23

**Looking for Android testers!**  
Google Play requires 12 testers to opt in and actually use the app for 14 days before a new app can be published. If you'd like to help NESd get onto the Play Store, sign up in [Discussions](https://github.com/jpjonte/NESd/discussions/322).

### Added
- Built in graphics filters: CRT and smooth
- Display tool: adjust filter, scaling, aspect ratio and border while the game is running
- Support for mapper 45 (GA23C), used by MMC3-based multicart cartridges
- Fuzzy matching in the file picker search bar, with the best matches listed first
- A log viewer (Settings → Debug → View log) with per-line context, copy and file export, plus a rolling log file

### Changed
- Nightly Linux builds are now a separate `dev` flavor. Existing nightly Flatpak installs are migrated automatically
- Debug tools are now opened from the in-game menu under "Tools" instead of the Debug settings tab, and can be bound to keys or gamepad buttons. Panels you had open are carried over
- The execution log now shares the debug tool column instead of taking a column of its own
- Gamepad input now uses the upstream gamepads plugin with normalized button and axis names on all platforms. Saved gamepad bindings are translated automatically where possible
- Upgraded to Flutter 3.47 and Dart 3.13. The minimum supported macOS version is now 12.0 (Monterey)

### Fixed
- Fixed control binders on touch screens deactivating right after being tapped, making it impossible to assign a binding by touch
- Fixed the ROM grid on the main menu and the save state screen overflowing on phones and narrow windows
- Fixed opening a debug tool in a narrow window squeezing the game display down to nothing
- Fixed the debug tools overlapping each other when several are open at once
- Fixed the arm64 deb and flatpak missing from release pages because the x64 files overwrote them
- Fixed rewind on macOS being unavailable on Intel Macs and on macOS older than 26.4, because the bundled LZ4 library was built only for Apple Silicon. It is now a universal binary that runs on macOS 12.0 and later
- Fixed GPU rendering on macOS silently falling back to the CPU renderer
- Fixed rewinding showing black frames and flickering
- Fixed graphics corrupting in battery-backed games when a save state was loaded by starting the game from the main menu
- Fixed ROM thumbnails staying black on Android

## [0.16.0] - 2026-08-07

### Added
- APU visualization: per-channel waveforms and parameters (Settings → Debug → Show APU visualization)
- MMC5 expansion audio: Additional audio channels used by Japanese MMC5 games
- Namco 163 expansion audio: Additional audio channels used by Japanese Namco 163 games
- Mapper 176 support: Chinese multicarts and educational cartridges using the 8025 enhanced MMC3 chipset

### Fixed
- Fixed the second pulse channel following the first one's enable bit, so it could fall silent or keep playing along with the wrong channel
- Fixed ROM tiles frequently showing a blank thumbnail after returning from a game
- Fixed MMC5 games showing a black screen or freezing
- Fixed MMC5 games with battery-backed save RAM having no working memory at all, which also meant their saves were never written
- Fixed a crash in MMC5 games that use ExRAM attribute mode
- Fixed the first audio sample after a reset being slightly too loud
- Fixed Namco 163 games glitching or freezing whenever the game wrote to its sound hardware
- Fixed controls being dead after opening a ROM from the file picker, until the game was closed and started again
- Fixed opening a ROM via the "File → Open..." menu leaving the game running behind the main menu, with the controls dead
- Fixed a game briefly continuing to run in the background when it finished loading while another screen was open
- Fixed cancelling the "Open ROM" file picker resuming the game behind the in-game menu instead of leaving it paused
- Fixed NES 2.0 ROMs with more than 4 MiB of PRG ROM or 2 MiB of CHR ROM loading at the wrong size, which showed as blank or corrupt graphics
- Fixed NES 2.0 ROMs getting the wrong amount of work RAM, save RAM and CHR RAM, which could show as blank or garbled graphics and lost saves

## [0.15.1] - 2026-07-31

### Changed
- NESd can now handle the audio output disappearing (e.g. headphones unplugged)
- Replaced the unmaintained third-party audio backend with a custom audio plugin
- Error notifications no longer show raw stack traces
- Notifications are now deduplicated and capped, so a repeating error no longer floods the screen
- A failed settings save now shows a warning instead of silently reverting the changes on the next launch

### Fixed
- Fixed rewind crashing on Windows: the LZ4 compression library was missing from the Windows builds since 0.14.0

## [0.15.0] - 2026-07-23

### Added
- Added support for Bandai FCG (mapper 16)

### Changed
- The emulator display can now fill the entire screen
- Improved compatibility with Android and macOS
- Greatly reduced the performance cost of the rewind feature, especially on lower-end devices
- The emulator core now runs on a dedicated background thread, reducing stutter and making emulation smoother
- Volume hotkeys now adjust the persisted volume setting instead of a session-only value
- Emulation speed now locks to actual audio playback, fixing gradual audio drift and pops after stutters
- Frames are now presented in sync with the display refresh, reducing judder
- Audio recovers from underruns faster
- Fast-forward now mutes audio instead of producing crackling
- Improved emulation core performance
- Frames are now uploaded directly to the display surface on Android, removing a per-frame bitmap copy and render pass
- Auto-save and save states no longer cause a periodic hitch (async file IO)
- Console reset no longer restarts the audio device
- Further improved emulation performance on low-end devices by batching PPU background rendering and reducing per-cycle overhead
- Debug overlay now shows the audio underrun count and minimum buffer fill
- Reduced rewind snapshot capture rate on mobile, improving performance on lower-end devices
- Rewind playback now paces against the audio buffer like normal play

### Fixed
- Fixed the menu button being covered by the status bar on Android
- Fixed the recent ROM list showing an error instead of the ROMs when a single thumbnail failed to load
- Fixed zapper hits not being detected reliably
- Fixed uninitialized framebuffer memory being visible in areas the PPU never draws
- Fixed some settings getting cut off on Android in portrait mode
- Fixed touch controls not getting enabled when enabling them for the first time
- Fixed battery-backed save RAM not being restored when loading a game
- Fixed a memory leak that slowly increased memory usage during play while rewind was enabled
- Fixed CHR RAM not being writable for iNES 1.0 ROMs without CHR banks
- Fixed a race condition in the native audio buffer that could cause crackling audio
- Fixed multiple corruption issues in save states
- Fix return address bookkeeping in the debugger, fixing step-out
- Fixed a crash when reading save RAM that's smaller than 1 KB
- Unexpected errors no longer kill the emulator thread, and a load that times out now restarts the emulator instead of failing forever

## [0.14.0] - 2026-03-16

### Added
- Added support for Game Genie cheats (thanks @hamed-rezaee!)

### Added
- Added a GPU rendering mode that renders the PPU output to a texture, which should improve performance on supported systems
- Added a settings toggle for rewind
- Added tools and scripts for measuring performance
- Added an option for the pixel aspect ratio:
  - **Auto** selects NTSC or PAL based on the game's region
  - **NTSC** (8 / 7)
  - **PAL** (11 / 8)
  - **Square** (1.0)
  - **Stretch** (unlimited, fills the screen)
  - **Custom** (select a value between 0.5 and 2.0)

### Changed
- Greatly improved performance across many internal components
- Updated dependencies

### Fixed
- Fixed the game menu not having a transparent background
- Fixed an issue where increasing the window size could lead to a blank page in the main menu
- Fixed a bug in the noise channel leading to incorrect sounds

## [0.13.0] - 2025-09-16

### Added
- Added support for TxSROM (Mapper 118)
- Added an AppImage build for Linux
- Added arm64 builds for Linux
- Added an option to customize the theme mode (system, light, dark)

### Changed
- Improved the design of the light mode (work in progress)
- Improved performance of the PPU, mapper, and APU code

### Fixed
- Fixed gamepad inputs not being saved on Windows
- Fixed an issue where the frame rate would drop to less than 1 FPS after running for a while

## [0.12.1] - 2025-05-03

### Fixed
- Added missing compression libraries to the Windows, Linux, and Android builds (#107, #113)
- Fixed fast-forward not working (#108)
- Fixed window resizing not working on Windows (thanks to the fix in the [gamepads](https://github.com/flame-engine/gamepads/) library) (#109)
- Fixed ROM images not reloading after quitting a game

## [0.12.0] - 2025-04-30

### Added

- Added support for rewinding to a previous state in the emulator
- ROMs can now be launched directly from the command line: `NESd <path/to/rom.nes>`
- Added an adaptive icon for Android
- Added licenses for the used fonts

### Changed

- Key bindings can now be set to "hold" (default) or "toggle"
- Refactored the file picker, improving search
- Optimized UI performance
- Switched from the default font to Inter
- Improved test coverage so issues can be found more quickly
- Updated the logo for the nightly builds
- Replaced the SAF plugin (Android Storage Access Framework) with a custom native implementation, making file browsing and access more reliable
- Colorized all parts of disassembly in the debugger

### Fixed

- Fixed an issue where the file picker would not work on Android
- Fixed minor issues with the UI
- Fixed a performance issue with rendering the emulator
- Fixed an issue where loading the state for an MMC5 ROM would not work correctly

## [0.11.0] - 2025-04-06

### Added

- Added support for the light gun / Zapper
- Added support for Namco 163 (Mapper 19; without additional audio for now)
- Added a search bar to the file picker
- Added a separate logo for nightly / dev builds
- Added some more colors to the disassembly in the debugger
- Added the ability to select lines in the disassembly by clicking

### Changed

- Upgraded dependencies
- If the recent ROM list is empty, the NESd logo is shown instead
- Nightly builds can now be installed alongside the stable version on Android
- Improved the design of the DMG for macOS builds
- Memory values in the debugger are now always updated when they change
- Made the debugger more compact
- Lines in the disassembly are now selected automatically when you go to them (go to PC, go to address, etc.)

### Fixed

- Fixed file picker permissions on macOS
- Fixed an issue where games would not pause when NESd lost focus
- Fixed an issue where the disassembly would jump around when stepping through the code

## [0.10.0] - 2025-03-27

### Added

- Added support for PAL ROMs
- Added region auto-detection
- Added a flatpak build for linux
- Created a flatpak repo: https://jpjonte.github.io/flatpak/jpj.flatpakrepo

### Changed

- Improved performance by completely changing the implementation of cycle accuracy

### Fixed

- Android: Fixed an issue where the file picker would always crash with an error

## [0.9.0] - 2025-03-17

### Added

- MMC1: Improved accuracy by ignoring writes in consecutive cycles
- Show interrupt status in debugger
- Added frame count in the debug overlay
- Unofficial operations are now highlighted in red
- When an error occurs during emulation, an error toast message is shown
- Added a button to remove a ROM from the recent ROM list
- Added a button to delete a save state from the save states menu
- Added a button to create a new save state from the save states menu
- Gamepad inputs are now repeated when held down for easier menu navigation
- Added the option to remove a ROM from the recent ROM list if it could not be found while loading

### Changed

- Made the CPU implementation cycle accurate
  - Should improve compatibility in general
  - Battletoads is now playable
- Increased the limit of operations the disassembler will disassemble in one go from 100 to 200
- Improved usability of breakpoint dialogs
- Improved performance of the PPU code
- Improved test coverage and fixed some small bugs

### Fixed

- Fixed CNROM ROMs not starting up
- Fixed an issue where the disassembler would disassemble non-code data when encountering a BRK instruction
- Fixed an issue where multiple breakpoints could be added for the same address

## [0.8.0] - 2025-02-18

### Added

- Added support for MMC5 (mapper 5; without additional audio for now)

### Changed

- Upgraded to Flutter 3.29 and Dart 3.7
- Upgraded dependencies

### Removed

- Removed legacy save state serialization

### Fixed

- Fixed broken layout in the file picker
- Fixed constant reloading in the recent ROM list
- Fixed sprites leaking from the bottom of the screen into the first scanline
- Fixed missing garbage nametable fetches in the PPU
- Fixed inaccuracies in sprite rendering
- Fixed IRQs being acknowledged too early
- Fixed tile viewer affecting code execution

## [0.7.0] - 2024-11-01

### Added

- Added an editor for the touch controls
  - Controls can be added, moved, resized, and removed
  - Controls can be assigned any action
- Added a file picker for ZIPs that contain multiple ROMs

## [0.6.0] - 2024-09-08

### Added

- The stack can now be viewed in the debugger by hovering over the stack pointer
- Added support for the GxROM mapper
- Added thumbnails to the list of recent ROMs
- Added page navigation to the list of recent ROMs
- Added an overview page for the save states of a ROM (can be accessed from the pause menu or by long pressing the preview in the recent ROMs list)

### Changed

- Replaced the save state file format with a more robust, future-proof format
- Save states in the old format can be loaded for the next two releases

## [0.5.0] - 2024-08-26

### Added

- Added a setting to toggle the debugger
- Added support for the MMC2 mapper
- Added support for the greyscale and color emphasis bits in the PPU
- Added a button to reset control bindings to default
- Added support for the Namco108 mapper
- Added an option to automatically load the latest save state when a ROM is loaded

### Changed

- Cleaned up code for all mappers
- Upgraded all dependencies
- NESd now remembers breakpoints set for each ROM
- Breakpoints can now be disabled and enabled by long-pressing the line in the disassembly or ticking the checkbox in the breakpoint list
- Breakpoints can be set to be disabled or removed after being hit

### Removed

- Removed event time and events per second from the debug overlay

## [0.4.0] - 2024-08-18

### Added

- A hover overlay to the tile debug view
  - shows various parameters of the highlighted tile
  - can be locked and unlocked by clicking on the tile
- A basic debugger
  - bytecode and disassembly
  - current register values
  - step into, step over, step out, run to address
  - breakpoints
- An execution log
  - Records instructions as they are executed
  - Can be saved to a file

### Changed

- Games are now stopped completely if emulation crashes
- Improved performance of the CPU and the tile debug view

### Fixed

- Fixed an issue where the last opened directory was not saved
- Fixed file picker not correctly detecting directories on Android
- Fixed a bug in memory reads performed by the CPU
- Fixed graphical glitches on level start in Super Mario Bros. 3
- Fixed not all parts of nightly releases being updated

## [0.3.0] - 2024-07-28

### Added

- Android support
- Performance improvements
- Support for small and narrow screens
- Touch screen controls
- Debug overlay

### Fixed

- Autosave now only occurs when autosave is enabled and the game is running

## [0.2.0] - 2024-07-23

### Added

- This changelog!
- Support for ROMs loaded from a zip file
- Actions to pause the game and open the menu
- Support for multiple bindings per action
- Made menus navigable by gamepad
- Added a menu screen before the settings screen when in game
- Linux support
- Windows support
- Added a list of recently played ROMs
- Added toast messages for information and errors
- Added an about dialog
- Implemented a fast-forward action
- Added a menu button to the main screen when in game
- Automated builds and releases

### Fixed

- Bomberman title screen now works and the game is playable
- Fixed an issue where keyboard inputs where ignored until the arrow keys were pressed
- Fixed a crash that occurred if the last opened directory was no longer present

## [0.1.0] - 2024-06-28

### Added

- Gamepad support
- Customizable gamepad bindings
- "Open ROM" and Settings buttons on the main screen

## [0.0.1] - 2024-06-23

### Added

- CPU emulation
- PPU emulation
- APU emulation
- Customizable keyboard bindings
- SRAM saves
- Save states
- Autosave of SRAM
- Support for NROM (Mapper 0)
- Support for MMC1 (Mapper 1)
- Support for UNROM (Mapper 2)
- Support for CNROM (Mapper 3)
- Support for MMC3 (Mapper 4)
- Support for AxROM (Mapper 7)
- Support for BR909x (Mapper 71)
- Debug view for tiles and scrolling
- Detailed information about the loaded ROM
