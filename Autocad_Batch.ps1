# --- Configuration: UPDATE THESE PATHS ---
$autocadVersion      = "AutoCAD 2023" # <-- IMPORTANT: Change this to your AutoCAD version
$drawingFolder       = "C:\Users\fcallier\OneDrive - Burns & McDonnell\Desktop\Summit_test_conv" # <-- Folder with DWGs to process
$batchFolder         = "C:\Users\fcallier\Documents\Script" # <-- Folder containing your LSP, SCR, and this PS1 file

# --- Script ---
$acCoreConsolePath = "C:\Program Files\Autodesk\$autocadVersion\accoreconsole.exe"
$scriptPath        = Join-Path $batchFolder "LayerColor.scr"
$logFile           = Join-Path $batchFolder "BatchLog.txt"

# Validate paths
if (-not (Test-Path $acCoreConsolePath)) {
    Write-Error "AutoCAD Core Console not found. Check the 'autocadVersion' variable in this script."
    pause
    return
}
if (-not (Test-Path $drawingFolder)) {
    Write-Error "Drawing folder '$drawingFolder' not found. Please create it or update the path."
    pause
    return
}

Clear-Content $logFile -ErrorAction SilentlyContinue

function Write-Log([string]$Message) {
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    "[$timestamp] $Message" | Add-Content -Path $logFile
}

Write-Host "Starting batch standardization process..."
Write-Log -Message "Starting batch process."

$drawings = Get-ChildItem -Path $drawingFolder -Filter "*PID*.dwg" -File
if ($drawings.Count -eq 0) {
    Write-Warning "No .dwg files found in '$drawingFolder'."
    Write-Log -Message "No .dwg files found in '$drawingFolder'."
    pause
    return
}

Write-Log -Message "Found $($drawings.Count) drawings to process."
$i = 1

foreach ($drawing in $drawings) {
    Write-Host "Processing $($i)/$($drawings.Count): $($drawing.Name)"
    Write-Log -Message "Processing drawing: $($drawing.FullName)"

    $arguments = "/i `"$($drawing.FullName)`" /s `"$scriptPath`" /l en-US"
    
    # Start accoreconsole and wait for it to finish
    $process = Start-Process -FilePath $acCoreConsolePath -ArgumentList $arguments -Wait -PassThru -NoNewWindow
    
    # Check the exit code for errors
    if ($process.ExitCode -ne 0) {
        $errorMessage = "Error processing '$($drawing.Name)'. Exit Code: $($process.ExitCode). Check log for details."
        Write-Error $errorMessage
        Write-Log -Message $errorMessage
    } else {
        Write-Log -Message "Finished processing '$($drawing.Name)' successfully."
    }
    $i++
}

Write-Log -Message "Batch process complete."
Write-Host "Batch process complete. A detailed log is available at: $logFile"
pause
