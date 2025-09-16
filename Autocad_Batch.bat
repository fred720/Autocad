@echo off
cls
echo
echo
echo
echo
echo
echo
echo
echo
echo
pause
FOR %%f in (C:\Users\fcallier\"OneDrive - Burns & McDonnell"\Desktop\Summit_test_conv\*PID*.dwg) do START /WAIT C:\"Program Files"\Autodesk\"AutoCAD 2023"\accoreconsole.exe /i "%%f" /s C:\Users\fcallier\Documents\Script\LayerColor.scr /l en-us