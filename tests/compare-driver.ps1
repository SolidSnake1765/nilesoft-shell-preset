function Capture-Comparison($fileName) {
    $window.UpdateLayout()
    $bitmap = [Windows.Media.Imaging.RenderTargetBitmap]::new([int]$window.ActualWidth,[int]$window.ActualHeight,96,96,[Windows.Media.PixelFormats]::Pbgra32)
    $bitmap.Render($window)
    $encoder = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
    $stream = [IO.File]::Create((Join-Path $env:TEMP $fileName))
    try { $encoder.Save($stream) } finally { $stream.Dispose() }
}
if ($env:NSS_CASE -eq 'mixed') { $window.Width=870; $window.Height=570 }
$window.ShowInTaskbar = $false
$window.ShowActivated = $false
$window.WindowStartupLocation = 'Manual'
$window.Left = -20000
$window.Top = -20000
$test = @{Step=0; Deadline=[DateTime]::Now.AddSeconds(55)}
$watch = New-Object Windows.Threading.DispatcherTimer
$watch.Interval = [TimeSpan]::FromMilliseconds(150)
function Click-Button($button) {
    if (!$button.IsEnabled) { throw "Disabled $($button.Name)" }
    $button.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
}
$watch.Add_Tick({
    try {
        if ([DateTime]::Now -gt $test.Deadline) {throw "Timeout $($test.Step) $($ui.Status.Text)"}
        if ($c.Saving) { return }
        if (!$c.Ready) {
            if (!$c.Process -and !$c.Seek) {throw $ui.Status.Text}
            return
        }
        switch ($test.Step) {
            0 {
                if ($env:NSS_CAPTURE) { Capture-Comparison 'compare.png' }
                if (!$movies.Count) { Click-Button $ui.Short }
                Click-Button $ui.Play
            }
            1 {
                if ($c.Time -lt 0.1) {return}
                if (!$c.Playing -or $ui.Split.Value -le 50) {throw 'Playback failed'}
                Click-Button $ui.Play
                $ui.Time.Value = 0.5
            }
            2 {
                Click-Button $ui.Horizontal
                Click-Button $ui.Swap
                Move-Line ([Windows.Point]::new(0,($ui.Frame.Height/4)))
                if ([math]::Abs($ui.Split.Value-25) -gt 0.1) { throw 'Drag failed' }
                Click-Button $ui.Snap
            }
            3 {
                if (!$script:lastOutput.EndsWith('.png')) { throw $ui.Status.Text }
                Click-Button $ui.Save
                Click-Button $ui.Save
                if ($c.Process -or $c.Saving) {throw 'Cancel failed'}
                Click-Button $ui.Vertical
                Click-Button $ui.Swap
                if ($env:NSS_CASE -eq 'mixed') { Click-Button $ui.Motion; Click-Button $ui.Mute }
                if ($env:NSS_CASE -eq 'video') {
                    Click-Button $ui.AudioB
                    Click-Button $ui.Swap
                    if ($c.Sound -ne $c.Order[0]) { throw 'Audio did not follow the source' }
                }
                Click-Button $ui.Save
            }
            4 {
                if (!$script:lastOutput.EndsWith('.mp4')) { throw $ui.Status.Text }
                Write-Host 'SUCCESS export'
                $watch.Stop()
                $window.Close()
            }
        }
        $test.Step++
    } catch {
        Write-Host "FAILED $_ $($_.ScriptStackTrace)"
        $watch.Stop()
        Stop-Worker
        $c.Saving=$false
        $window.Close()
    }
})
$watch.Start()
