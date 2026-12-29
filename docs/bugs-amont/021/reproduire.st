"Changing the window icon frees the new surface, which is freed again by the finalization. Needs a display.
Expected: the surface kept by the window still has its handle, and is not freed twice (the VM may crash)."
[
| window |
window := World worldState worldRenderer osWindow backendWindow.
20 timesRepeat: [ window icon: (Form extent: 32 @ 32 depth: 32) ].
Stdio stdout << 'icon changed 20 times'; lf.
10 timesRepeat: [ Smalltalk garbageCollect. (Delay forMilliseconds: 200) wait ].
Stdio stdout << 'no crash this time'; lf.
Smalltalk snapshot: false andQuit: true ] fork
