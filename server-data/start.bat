
start ../build/FXServer.exe +exec server.cfg +set onesync_enableInfinity 1 +set sv_enforceGameBuild 2802
@echo off
start /min cmd /c "ping 127.0.0.1 -n 20 >nul && cls"


exit
