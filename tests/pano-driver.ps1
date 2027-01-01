function Capture-Pano($fileName) {
    $window.UpdateLayout()
    $bitmap = [Windows.Media.Imaging.RenderTargetBitmap]::new([int]$window.ActualWidth,[int]$window.ActualHeight,96,96,[Windows.Media.PixelFormats]::Pbgra32)
    $bitmap.Render($window)
    $encoder = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
    $stream = [IO.File]::Create((Join-Path $env:TEMP $fileName))
    try { $encoder.Save($stream) } finally { $stream.Dispose() }
}
if ($env:NSS_CASE -eq 'en') { $window.Width=940; $window.Height=625 }
$window.ShowInTaskbar = $false
$window.ShowActivated = $false
$window.WindowStartupLocation = 'Manual'
$window.Left = -20000
$window.Top = -20000
$test = @{Step=0; Deadline=[DateTime]::Now.AddSeconds(55)}
$watch = New-Object Windows.Threading.DispatcherTimer
$watch.Interval = [TimeSpan]::FromMilliseconds(150)
function Click-Pano($button) {
    if (!$button.IsEnabled) {throw "Disabled $($button.Name)"}
    $button.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
}
$watch.Add_Tick({
    try {
        if ([DateTime]::Now -gt $test.Deadline) {throw "Timeout $($test.Step)"}
        if ($c.Process -or $c.Pending) {return}
        if (!$c.Ready -or !$ui.Preview.Source) {throw "Missing preview $($ui.Status.Text)"}
        switch ($test.Step) {
            0 { $ui.Eye.SelectedIndex=1; $ui.View.SelectedIndex=1; $ui.Size.SelectedIndex=2; $ui.Seek.Value=0.5 }
            1 {
                if ($ui.Pitch.Value -ne -90) {throw 'Planet orientation'}
                if ($env:NSS_CAPTURE) { Capture-Pano 'pano.png' }
                $ui.View.SelectedIndex=2
                $ui.Projection.SelectedIndex=1
                $ui.Eye.SelectedIndex=1
            }
            2 { $ui.Projection.SelectedIndex=2; $ui.Eye.SelectedIndex=3 }
            3 { $ui.Projection.SelectedIndex=3; $ui.Eye.SelectedIndex=4 }
            4 { $ui.Projection.SelectedIndex=4; $ui.Eye.SelectedIndex=0 }
            5 {
                $ui.Projection.SelectedIndex=0
                $ui.View.SelectedIndex=0
                $ui.Size.SelectedIndex=1
                $ui.Yaw.Value=41
                $ui.Roll.Value=12
                $ui.Zoom.Value=77
                $ui.Eye.SelectedIndex=2
            }
            6 {
                if ($ui.Preview.Source.PixelWidth -ne 396) {throw 'Portrait'}
                Click-Pano $ui.Photo
            }
            7 {
                if ($ui.Reveal.Visibility -ne 'Visible') {throw 'PNG failed'}
                Click-Pano $ui.Save
                Click-Pano $ui.Save
                if ($c.Saving -or $c.Process) {throw 'Cancel failed'}
                Click-Pano $ui.Reset
                $ui.Size.SelectedIndex=3
            }
            8 { Click-Pano $ui.Save }
            9 {
                if ($ui.Reveal.Visibility -ne 'Visible') {throw 'MP4 failed'}
                Write-Host 'SUCCESS export'
                $watch.Stop()
                $window.Close()
            }
        }
        $test.Step++
    } catch {
        Write-Host "FAILED $_ $($_.ScriptStackTrace) $($ui.Status.Text)"
        $watch.Stop()
        Stop-Pano
        $window.Close()
    }
})
$watch.Start()
