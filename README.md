# WinTweakRunner
Tweaks that I always apply to new installs of windows bundled into a powershell script

Should work with both windows 10 and 11.
Any assumptions made by this script are based on a fresh windows installation.
Reverting a tweak should return stuff to the state it would be in a fresh install, 
if you made some of these tweaks yourself or otherwise have different stuff done, 
this script may revert some of those as well.

All registry tweaks apply under the current user unless listed otherwise (HKCU)
Pressing Enter will skip the current tweak as well


Currently covers:
Show seconds in system clock
Show file extensions
Add Command Prompt to context menu
Disable Aero Peek
Disable search box
Disable Auto Reboot With Logged On Users
Enable Windows Sandbox
