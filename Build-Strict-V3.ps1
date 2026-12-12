$ErrorActionPreference = 'Stop'
$source = Join-Path $PSScriptRoot 'src\ScrollRevive.cs'
if (!(Test-Path -LiteralPath $source)) { throw 'Copy these files into the extracted ScrollRevive-main folder first.' }
$text = [IO.File]::ReadAllText($source).Replace("`r`n", "`n")
function Replace-Exact([string]$old, [string]$new) {
    $old = $old.Replace("`r`n", "`n")
    $new = $new.Replace("`r`n", "`n")
    if ([regex]::Matches($script:text, [regex]::Escape($old)).Count -ne 1) { throw "Unexpected source version; cannot patch: $old" }
    $script:text = $script:text.Replace($old, $new)
}
Replace-Exact 'private static bool adaptiveMode = true;' 'private static bool adaptiveMode = false;'
Replace-Exact 'catch { return true; }' 'catch { return false; }'
Replace-Exact 'new ToolStripMenuItem("Manual lock time")' 'new ToolStripMenuItem("Strict lock time")'
Replace-Exact 'new[] { 100, 175, 250, 325, 400 }' 'new[] { 100, 150, 175, 250, 325, 400, 600 }'
Replace-Exact '"Adaptive" : "Manual"' '"Adaptive" : "Strict"'
Replace-Exact '"adaptive " : "manual "' '"adaptive " : "strict "'
Replace-Exact 'AssemblyTitle("ScrollRevive")' 'AssemblyTitle("ScrollRevive Strict V3 (unofficial)")'
Replace-Exact 'AssemblyVersion("0.2.0.0")' 'AssemblyVersion("0.2.0.3")'
Replace-Exact 'AssemblyFileVersion("0.2.0.0")' 'AssemblyFileVersion("0.2.0.3")'
Replace-Exact '"ScrollRevive Diagnostics"' '"ScrollRevive Strict V3 Diagnostics"'
# Strict V3: candidate ticks are suppressed, not replayed as synthetic input.
Replace-Exact 'private static int lastAcceptedDirection;' @'
private static int lastAcceptedDirection;
    private static int strictCandidateDirection;
    private static int strictCandidateCount;
    private static long strictCandidateAt;
    private static int strictRequiredTicks = 3;
    private static int strictWindow = 150;
    private const int strictMinimumSpan = 35;
    private const int strictRecoverySpan = 90;
    private static void ClearStrictCandidate()
    {
        strictCandidateDirection = 0;
        strictCandidateCount = 0;
        strictCandidateAt = 0;
    }
'@
Replace-Exact 'menu.Items.Add(timingMenu);' @'
menu.Items.Add(timingMenu);
        var confirmMenu = new ToolStripMenuItem("Strict confirmation ticks");
        foreach (int count in new[] { 2, 3, 4, 5 })
        {
            int selected = count;
            var item = new ToolStripMenuItem(count + " ticks") { Checked = count == strictRequiredTicks };
            item.Click += delegate {
                strictRequiredTicks = selected;
                foreach (ToolStripMenuItem sibling in confirmMenu.DropDownItems)
                    sibling.Checked = ReferenceEquals(sibling, item);
                ResetDirectionState();
            };
            confirmMenu.DropDownItems.Add(item);
        }
        menu.Items.Add(confirmMenu);
        var windowMenu = new ToolStripMenuItem("Strict confirmation window");
        foreach (int duration in new[] { 80, 150, 250 })
        {
            int selected = duration;
            var item = new ToolStripMenuItem(duration + " ms") { Checked = duration == strictWindow };
            item.Click += delegate {
                strictWindow = selected;
                foreach (ToolStripMenuItem sibling in windowMenu.DropDownItems)
                    sibling.Checked = ReferenceEquals(sibling, item);
                ResetDirectionState();
            };
            windowMenu.DropDownItems.Add(item);
        }
        menu.Items.Add(windowMenu);
'@
# Clear strict candidate on all original resets, without altering adaptive processing.
Replace-Exact 'lastAcceptedAt = 0;
            ClearPendingCandidate();' @'
lastAcceptedAt = 0;
            lastRawAt = 0;
            ClearStrictCandidate();
            ClearPendingCandidate();
'@
Replace-Exact 'lastRawAt = 0;
            ClearPendingCandidate();' @'
lastRawAt = 0;
            ClearStrictCandidate();
            ClearPendingCandidate();
'@
Replace-Exact 'if (lastAcceptedDirection == 0)' @'
if (!adaptiveMode)
            {
                if (direction == 0)
                {
                    wheelEvent.Outcome = "accepted: zero delta";
                }
                else if (direction == lastAcceptedDirection)
                {
                    ClearStrictCandidate();
                    wheelEvent.Outcome = "accepted: continuing";
                    AcceptDirection(direction, now);
                }
                else
                {
                    // Track every opposite run; matching accepted ticks clear it.
                    bool eligible = true;
                    if (eligible)
                    {
                        if (strictCandidateDirection != direction || now - strictCandidateAt > strictWindow)
                        {
                            strictCandidateDirection = direction;
                            strictCandidateCount = 0;
                            strictCandidateAt = now;
                        }
                        strictCandidateCount++;
                        if (strictCandidateCount >= strictRequiredTicks &&
                            now - strictCandidateAt >= strictMinimumSpan &&
                            (lastAcceptedDirection == 0 || now - lastAcceptedAt >= activeLock ||
                             (strictCandidateCount >= Math.Max(5, strictRequiredTicks) && now - strictCandidateAt >= strictRecoverySpan)))
                        {
                            wheelEvent.Outcome = "accepted: strict confirmed direction";
                            if (lastAcceptedDirection != 0) totalSustainedReversals++;
                            AcceptDirection(direction, now);
                            ClearStrictCandidate();
                        }
                        else
                        {
                            wheelEvent.Outcome = "BLOCKED: strict candidate " + strictCandidateCount + "/" + strictRequiredTicks + " span " + (now - strictCandidateAt) + " ms";
                            block = true;
                        }
                    }
                    else
                    {
                        ClearStrictCandidate();
                        wheelEvent.Outcome = "BLOCKED: strict direction lock";
                        block = true;
                    }
                    if (block) totalBlocked++;
                }
            }
            else if (lastAcceptedDirection == 0)
'@
Replace-Exact 'report.AppendLine("Recent jank estimate: " + recentJankPercent.ToString("0.0") + "% (confirmed bounces / last " + historyCount + ")");' @'
if (adaptiveMode)
                report.AppendLine("Recent jank estimate: " + recentJankPercent.ToString("0.0") + "% (confirmed bounces / last " + historyCount + ")");
            else
            {
                report.AppendLine("Strict confirmation:  " + strictRequiredTicks + " ticks / " + strictWindow + " ms / min span " + strictMinimumSpan + " ms");
                report.AppendLine("Recent blocked rate:  " + (historyCount == 0 ? 0 : recentBlocked * 100.0 / historyCount).ToString("0.0") + "% (not a measured error rate)");
                report.AppendLine("Strict mode: bounce samples are not classified; reversals count confirmed direction changes.");
            }
'@
# Separate output folder; never overwrite original executable or source.
$out = Join-Path $PSScriptRoot 'strict-v3-dist'
New-Item -ItemType Directory -Force -Path $out | Out-Null
$patched = Join-Path $out 'ScrollRevive.Strict.cs'
[IO.File]::WriteAllText($patched, $text, (New-Object System.Text.UTF8Encoding($true)))
$csc = @("$env:WINDIR\Microsoft.NET\Framework64\v4.0.30319\csc.exe", "$env:WINDIR\Microsoft.NET\Framework\v4.0.30319\csc.exe") | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
if (!$csc) { throw 'Windows .NET Framework compiler not found.' }
$refs = @('/nologo','/optimize+','/platform:anycpu','/reference:System.Windows.Forms.dll','/reference:System.Drawing.dll')
$testSource = Join-Path $PSScriptRoot 'StrictV3Tests.cs'
if (Test-Path -LiteralPath $testSource) {
    $test = Join-Path $out 'StrictTests.exe'
    & $csc @refs '/target:exe' '/define:SCROLLREVIVE_TESTS' '/main:StrictTests' "/out:$test" $patched (Join-Path $PSScriptRoot 'StrictV3Tests.cs')
    if ($LASTEXITCODE -ne 0) { throw 'Test compilation failed.' }
    & $test
    if ($LASTEXITCODE -ne 0) { throw 'Tests failed. Do not use the build.' }
} else {
    Write-Warning 'StrictV3Tests.cs not found; regression tests skipped.'
}
$app = Join-Path $out 'ScrollRevive-Strict-V3.exe'
$icon = Join-Path $PSScriptRoot 'assets\ScrollRevive-Strict-V3.ico'
& $csc @refs '/target:winexe' "/win32icon:$icon" "/out:$app" $patched
if ($LASTEXITCODE -ne 0) { throw 'Application compilation failed.' }
Copy-Item -LiteralPath (Join-Path $PSScriptRoot 'LICENSE') -Destination $out -Force
Write-Host "Built: $app"
Write-Host 'Exit the original ScrollRevive before launching the strict version.'
