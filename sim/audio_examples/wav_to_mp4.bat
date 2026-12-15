@echo off
setlocal

for %%F in (*.wav) do (
    ffmpeg -y -f lavfi -i color=c=black:s=64x64:r=5 -i "%%F" -c:v libx264 -crf 0 -pix_fmt yuv420p -c:a aac -b:a 192k -shortest "%%~nF.mp4"

    if not errorlevel 1 (
        echo "ok converting %%F"
    ) else (
        echo "error converting %%F"
    )
)
echo Done
pause
