function Capture-Scenes($fileName) {
    $window.UpdateLayout()
    $bitmap = [Windows.Media.Imaging.RenderTargetBitmap]::new([int]$window.ActualWidth,[int]$window.ActualHeight,96,96,[Windows.Media.PixelFormats]::Pbgra32)
    $bitmap.Render($window)
    $encoder = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
    $stream = [IO.File]::Create((Join-Path $env:TEMP $fileName))
    try { $encoder.Save($stream) } finally { $stream.Dispose() }
}
if ($env:NSS_CASE -eq 'en') { $window.Width=870; $window.Height=570 }
$window.ShowInTaskbar = $false
$window.ShowActivated = $false
$window.WindowStartupLocation = 'Manual'
$window.Left = -20000
$window.Top = -20000
$test = @{Step=0; Deadline=[DateTime]::Now.AddSeconds(55)}
$watch = New-Object Windows.Threading.DispatcherTimer
$watch.Interval = [TimeSpan]::FromMilliseconds(150)
function Click-Scene($button) {
    if (!$button.IsEnabled) {throw "Disabled $($button.Name)"}
    $button.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
}
$watch.Add_Tick({
    try {
        if ([DateTime]::Now -gt $test.Deadline) {throw "Timeout $($test.Step) $($scene.Mode)"}
        if ($scene.Proc -or $scene.Pending -or $scene.Rebuild) {return}
        if (!$scene.Ready -or !$ui.Preview.Source) {throw "Missing preview $($ui.Hint.ToolTip) $($ui.Hint.Text)"}
        switch ($test.Step) {
            0 {
                if ($env:NSS_CASE -eq 'flat') {
                    if ($ui.Save.IsEnabled -or $scene.Starts.Count -ne 1) {throw 'Expected no cuts'}
                    Write-Host 'SUCCESS flat'
                    $watch.Stop()
                    $window.Close()
                    return
                }
                if ($scene.Starts.Count -ne 3 -or $scene.Selected -ne 1) {throw "Cuts $($scene.Starts.Count) $($scene.Selected)"}
                if ($env:NSS_CASE -eq 'soft') {
                    $ui.Sensitivity.Value=1
                    $test.Step=9
                    return
                }
                if ($env:NSS_CAPTURE) { Capture-Scenes 'scenes.png' }
                $ui.Minimum.Value=3
            }
            9 {
                if ($scene.Starts.Count -ne 1 -or $ui.Save.IsEnabled) {throw 'Sensitivity failed'}
                Write-Host 'SUCCESS sensitivity'
                $watch.Stop()
                $window.Close()
                return
            }
            1 {
                if ($scene.Starts.Count -ne 1 -or $ui.Save.IsEnabled) {throw 'Minimum length failed'}
                $ui.Minimum.Value=0.5
                $ui.Sensitivity.Value=100
            }
            2 {
                if ($scene.Starts.Count -ne 3) {throw 'Restore failed'}
                $ui.List.SelectedIndex=2
            }
            3 {
                Click-Scene $ui.Remove
                if ($scene.Starts.Count -ne 2) {throw 'Remove failed'}
                Click-Scene $ui.Undo
                if ($scene.Starts.Count -ne 3) {throw 'Undo failed'}
            }
            4 {
                Click-Scene $ui.Save
                if (!$scene.Work) {throw 'Export failed'}
                $tempScene=$scene.Work
                Click-Scene $ui.Save
                if ($scene.Proc -or [IO.Directory]::Exists($tempScene)) {throw 'Cancel failed'}
            }
            5 { Click-Scene $ui.Save }
            6 {
                if (!$scene.Result -or $ui.Open.Visibility -ne 'Visible') {throw 'Missing export'}
                Write-Host 'SUCCESS clips'
                $watch.Stop()
                $window.Close()
            }
        }
        $test.Step++
    } catch {
        Write-Host "FAILED $_ $($_.ScriptStackTrace) $($ui.Status.Text)"
        $watch.Stop()
        $scene.Mode=''
        $window.Close()
    }
})
if ($env:NSS_CASE -eq 'flat') {
    Click-Scene $ui.Save
    if ($scene.Proc -or $scene.Ready) {throw 'Scan cancellation failed'}
    Click-Scene $ui.Save
}
$watch.Start()
