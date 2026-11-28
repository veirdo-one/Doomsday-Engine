Doomsday Engine 2.3.3 (Candidate, build 3870) for Windows (64-bit)
===================================================================

Doomsday Engine is a free, portable, enhanced source port of id Software's
Doom and Doom II, and of Raven Software's Heretic and Hexen.

Doomsday Engine is copyright (c) 2003-2021 Jaakko Keränen and contributors.
It is free software released under the GNU General Public License; the Doomsday
libraries are released under the GNU Lesser General Public License. The full
license texts are included with this package:

    GPL-3.0.txt     GNU General Public License, version 3
    LGPL-3.0.txt    GNU Lesser General Public License, version 3

Each source file states the license terms that apply to it. The program comes
with ABSOLUTELY NO WARRANTY; see the license texts for details.

About this package
------------------

This is the upstream "stable" branch of Doomsday Engine (2.3.2, build 3869)
with a few changes. The version number continues the upstream numbering: 2.3.3,
build 3870. The changes to the upstream source are limited to:

  - fixes for building with current compilers (qualified calls to round<int>);
  - audio: streaming support in the SDL_mixer driver (used by the FluidSynth
    music plugin, which is not part of this package);
  - particles: billboard particles can roll (rotate) around the view axis.
    Generator stages have new keys Roll (degrees per second) and
    Roll resistance, and new flags ptf_zeroroll and ptf_rndroll (alias
    ptf_randomroll) for the starting angle; see doomsday/doc/particle-roll.md
    in the source;
  - scripts for building packages (macOS Apple Silicon and Windows).

These modifications are released under the same license as the part of
Doomsday Engine they modify, and no additional restrictions apply to them.
The packager makes no claim of copyright over Doomsday Engine.

Differences from the official 2.3.2 Windows package
---------------------------------------------------

This package is built without the proprietary FMOD library and without the
FluidSynth plugin. Sound effects and music are played through SDL_mixer. MIDI music is played by SDL_mixer through the Windows MIDI synthesizer,
so it may sound different from the official package.

To use FMOD you can copy fmod64.dll (bin) and audio_fmod.dll (bin/plugins) from
the official Doomsday 2.3.2 package into the same folders here. FMOD is not
included because it is proprietary.

The Microsoft Visual C++ runtime DLLs needed by the program are included in the
bin folder.

Source code
-----------

The complete corresponding source code for this package, including the build
scripts and the workflow that built it, is available at:

    https://github.com/veirdo-one/Doomsday-Engine/tree/macos-arm64-3870

The original project source is available at:

    https://github.com/skyjake/Doomsday-Engine

Third-party software
--------------------

This package includes third-party libraries under their own licenses. See
THIRD-PARTY-NOTICES.txt. They are kept as separate DLL files so that they can
be replaced with modified versions.

Game data
---------

This package does not include any game data. You need your own copy of the
original game data (for example the WAD files of Doom, Doom II, Heretic or
Hexen).

Credits
-------

  1. Jaakko Keränen (skyjake): creator and main developer of Doomsday Engine
     since 2003, and author of the engine and its libraries.
     https://dengine.net  https://github.com/skyjake/Doomsday-Engine

  2. The Doomsday contributors: everyone who has contributed code, models,
     textures, translations, testing and ideas to the project over the years.

  3. This package (Windows): packaging, the particle roll feature and the
     related fixes listed above, by Veirdo (requirements, testing and releases),
     with the help of an AI assistant (GitHub Copilot in Visual Studio Code; the
     model selected in the editor was Claude Sonnet 5.5).

Doomsday Engine is copyright (c) 2003-2021 Jaakko Keränen et al. The porter makes
no claim of copyright over it.

Running
-------

Start bin\Doomsday.exe. If Windows SmartScreen warns about an unknown
publisher, choose "More info" and then "Run anyway"; the program is not signed.
