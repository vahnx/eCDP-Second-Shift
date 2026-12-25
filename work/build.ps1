$ErrorActionPreference='Stop'
$old='C:\Users\fishf\Documents\Codex\2026-12-24\stackshift-native'
$godot=(Get-Item "$old/work/godot/*console.exe").FullName
$p='outputs/source'
& $godot --headless --path $p --import >work/import.log
& $godot --headless --path $p -- --test
foreach($target in 'Web','Windows','Android'){$mode=if($target -eq 'Android'){'--export-debug'}else{'--export-release'}; & $godot --headless --path $p $mode $target > work/$target.log; "$target $LASTEXITCODE" }
$env:JAVA_HOME='C:\Program Files\Microsoft\jdk-17.0.19.10-hotspot'
& "$env:LOCALAPPDATA/Android/Sdk/build-tools/35.0.0/apksigner.bat" verify --verbose outputs/StackShift.apk | Select-Object -First 4
$r=Start-Process -FilePath (Resolve-Path outputs/StackShift.exe) -ArgumentList '--headless --log-file "work/native.log" -- --test' -WindowStyle Hidden -PassThru
$r.WaitForExit(7000)
Get-Content work/native.log
python work/package.py
