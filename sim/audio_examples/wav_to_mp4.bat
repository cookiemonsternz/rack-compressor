@echo off
setlocal

for %%F in (*.wav) do (
    ffmpeg -y -f lavfi -i color=c=black:s=640x360:r=30 -i "%%F" -c:v libx264 -preset medium -crf 23 -pix_fmt yuv420p -profile:v baseline -level 3.0 -c:a aac -b:a 192k -ar 44100 -movflags +faststart -shortest "%%~nF.mp4"

    if not errorlevel 1 (
        echo "ok converting %%F"
    ) else (
        echo "error converting %%F"
    )
)
echo Done
pause
