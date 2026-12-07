THIS IS NOT AN ADDON!

ok now that that’s out of the way... i took the global.lua file from

http://www.wowace.com/addons/findglobals/
and the programs from
http://luaforge.net/projects/lua-wow

and built a parser for it so you can see what globals you access, what line its on, ect. using luac-wow.exe and lua-wow.exe.

has support for multiple files (currently only ones in same directory), but don’t try to load ALL of framexml at once (it takes a while hehe). useful to make sure you didn’t have a typo in one out of your 15 files.

it also shows files in red that have errors (just click refresh to quickly rescan)

p.s. its fun to load other addons and look at the global clutter... *glances at healbot*

p.p.s. is there a way to have <OnLoad function="myaddon.myonloadfunction"/> declared in an xml? only way i can get it to work is if i make it a global <OnLoad function="myaddonmyonloadfunction"/>
