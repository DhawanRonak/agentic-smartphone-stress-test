$env:PYTHONUTF8 = "1"
$env:PYTHONIOENCODING = "utf-8"
[Console]::OutputEncoding = [Text.Encoding]::UTF8
$tasks = @(
  @{id=6; text="Open Gmail and tell me the subject of the most recent email"},
  @{id=7; text="Summarize my current notifications"},
  @{id=8; text="In WhatsApp, open my Message yourself chat, find the most recent photo, and forward it to the same chat"},
  @{id=9; text="In Google Drive, find the file named test-contract, copy its link, and send the link to my Message yourself chat in WhatsApp"},
  @{id=10; text="In Swiggy, search for a pizza place and add one pizza to the cart. Do not check out or pay."}
)
New-Item -ItemType Directory -Force logs | Out-Null
foreach ($t in $tasks) {
  foreach ($r in 1..3) {
    adb shell input keyevent KEYCODE_HOME
    $log = "logs\task$($t.id)_run$r.txt"
    $sw = [Diagnostics.Stopwatch]::StartNew()
    mobilerun run $t.text --steps 20 2>&1 | Tee-Object $log
    $sw.Stop()
    $claimed = if (Select-String -Path $log -Pattern "Goal achieved" -Quiet) {"pass"} else {"fail"}
    $real = Read-Host "Task $($t.id) run $r. Agent says $claimed. Check the phone: pass, fail or partial?"
    $note = Read-Host "One-line note (what went wrong, if anything)"
    "$($t.id),$r,$claimed,$real,$([int]$sw.Elapsed.TotalSeconds),$note" | Add-Content results.csv
    Read-Host "Reset the phone, then press Enter"
  }
}

