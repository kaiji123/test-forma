$ErrorActionPreference = 'Stop'
foreach ($pair in @(@('gate','017','090'),@('rotor','217','270'))) {
    $name,$game,$detail = $pair
    ffmpeg -loglevel error -y -i "cache/0_$game.png" -i "cache/1_$game.png" -i "cache/0_$detail.png" -i "cache/1_$detail.png" -filter_complex "[0][1]hstack[top];[2][3]hstack[bottom];[top][bottom]vstack,scale=1920:1080" -frames:v 1 "media/$name.png"
    if ($LASTEXITCODE) { throw 'Still export failed' }
}
ffmpeg -loglevel error -y -framerate 30 -i 'cache/0_%03d.png' -framerate 30 -i 'cache/1_%03d.png' -filter_complex 'hstack,scale=1920:540' -c:v libx264 -preset fast -crf 16 -pix_fmt yuv420p -movflags +faststart media/comparison.mp4
if ($LASTEXITCODE) { throw 'Video export failed' }
