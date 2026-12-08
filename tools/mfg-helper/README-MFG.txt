LARPSTOOP - Frame Generation on RTX 20/30 (MFG Unlocker helper)
===============================================================

WHAT THIS IS
  Step-by-step setup to run DLSS Frame Generation on RTX 20/30 cards
  with LARPSTOOP, using the MFG Unlocker. The base fps stays capped at
  30 (that is the project target); the display fps runs at ~2x base.

FILES
  menu_style.ini.example   reference settings - copy the mfg_unlocker line

STEPS
  1. Close the game.
  2. Open data\<game-id>\menu_style.ini in your Larp install (one folder
     per game install). Set:
        mfg_unlocker = 1
     (see menu_style.ini.example for the full reference)
  3. Install the external "MFG Unlocker" tool following its own
     instructions (not included here - we do not redistribute it).
  4. In game, open the F10 menu and enable frame_generation.
  5. Launch. The perf overlay (F10) shows base fps and FG display fps,
     e.g. base 24 -> display ~49.

WARNINGS - READ BEFORE PLAYING
  * On RTX 20/30, the unlocker's NGX detours can make the DLSS upscaler
    fail with 0xBAD00004. If the image breaks or the upscaler errors,
    set mfg_unlocker = 0 and restart. (Streamline frame generation
    still works; DLSS Super Resolution is the part that can break.)
  * Do NOT combine with Reflex = boost: reported deadlock risk with
    the unlocker. Keep Reflex off or normal while testing.
  * Check logs\errors.log after every session with FG enabled.

HOW TO REVERT
  1. data\<game-id>\menu_style.ini -> mfg_unlocker = 0
  2. Remove the external unlocker the way its author documents.
  3. Everything else in your install stays untouched.
