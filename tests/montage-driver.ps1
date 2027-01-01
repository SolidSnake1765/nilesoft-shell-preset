function Capture-Montage($fileName) {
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
function Click-Montage($button) {
    if (!$button.IsEnabled) {throw "Disabled $($button.Name)"}
    $button.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
}
$watch.Add_Tick({
    try {
        if ([DateTime]::Now -gt $test.Deadline) {throw "Timeout $($test.Step) $($test.Style) $($edit.Cache.Count)"}
        if ($edit.Proc -or $edit.Due) {return}
        if (!$edit.Cache.Count -or !$ui.Preview.Source) {throw "Missing preview $($ui.Status.Text)"}
        switch ($test.Step) {
            0 {
                if ($edit.Total -ne 120) {throw "Length $($edit.Total)"}
                $ui.Time.Value=[int]($edit.Cache.Count/2)
                if ($env:NSS_CAPTURE) { Capture-Montage 'montage.png' }
                Click-Montage $ui.Down
                if ($ui.List.SelectedIndex -ne 1 -or $clips[0].Audio) {throw 'Down failed'}
                Click-Montage $ui.Up
                if ($ui.List.SelectedIndex -ne 0 -or !$clips[0].Audio) {throw 'Up failed'}
                $ui.Length.Value=3
                if ($clips[0].Overlap -ne 15) {throw 'Short clip'}
                $ui.Length.Value=0.4
                Click-Montage $ui.All
                if ($clips[1].Overlap -ne 12) {throw 'Apply all'}
                Click-Montage $ui.Tall
                if ($edit.Width -ne 1080 -or $edit.Height -ne 1920) {throw 'Canvas'}
                Click-Montage $ui.Auto
                $test.Style=0
            }
            1 {
                if ($env:NSS_CASE -eq 'ru' -and $test.Style -lt $ui.Styles.Children.Count) {
                    Click-Montage $ui.Styles.Children[$test.Style]
                    $test.Style++
                    return
                }
                Click-Montage $ui.Styles.Children[0]
                if ($env:NSS_CASE -eq 'ru') { $ui.List.SelectedIndex=1 }
                Click-Montage $ui.Styles.Children[11]
                if ($edit.Total -ne 138) {throw "Mixed cut $($edit.Total)"}
                if ($env:NSS_CASE -eq 'en') { Click-Montage $ui.Sound }
            }
            2 {
                Click-Montage $ui.Save
                if (!$edit.Saving) {throw $ui.Status.Text}
                $tempFile=$edit.Temp
                Click-Montage $ui.Save
                if ($edit.Proc -or [IO.File]::Exists($tempFile)) {throw 'Cancel failed'}
                Click-Montage $ui.Save
            }
            3 {
                if (!$script:lastOutput -or $ui.Reveal.Visibility -ne 'Visible') {throw 'Missing export'}
                Write-Host 'SUCCESS export'
                $watch.Stop()
                $window.Close()
            }
        }
        $test.Step++
    } catch {
        Write-Host "FAILED $_ $($_.ScriptStackTrace) $($ui.Status.Text)"
        $watch.Stop()
        $edit.Saving=$false
        $window.Close()
    }
})
$watch.Start()
