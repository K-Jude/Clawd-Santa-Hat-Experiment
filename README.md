# Clawd-Santa-Hat-Experiment
  Attempted to add a Santa hat to Clawd, the Claude Code    mascot.


                                                               ## What I Did
  - Recreated Clawd in SVG with Santa hat                      (`santa-clawd-preview.html`)
  - Patched `claude.exe` binary to change rendering          
  
  ## Key Learnings
  - Clawd = Unicode half-block chars (`▛█▜`) via React/Ink   
  - Binary patch must be **exact same byte length**
  - Adding new rows = impossible without shifting all offsets
   → crash
  - `\u25CF` (●) = double-width in terminal → layout breaks
