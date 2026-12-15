@echo off
setlocal

for %%F in (*.wav) do (
    ffmpeg -y -i "%%F" -c:a aac -b:a 192k -vn "%%~nF.mp4"

    if not errorlevel 1 (
        del "%%F"
    ) else (
        echo "error converting %%F"
    )
)
echo Done
pause
