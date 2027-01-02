function Capture-Gallery($fileName) {
    $window.UpdateLayout()
    $bitmap = [Windows.Media.Imaging.RenderTargetBitmap]::new([int]$window.ActualWidth,[int]$window.ActualHeight,96,96,[Windows.Media.PixelFormats]::Pbgra32)
    $bitmap.Render($window)
    $encoder = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
    $stream = [IO.File]::Create((Join-Path $env:TEMP $fileName))
    try { $encoder.Save($stream) } finally { $stream.Dispose() }
}
if ($env:NSS_CASE -eq 'close') { $window.Width=870; $window.Height=570 }
$window.ShowInTaskbar = $false
$window.ShowActivated = $false
$window.WindowStartupLocation = 'Manual'
$window.Left = -20000
$window.Top = -20000
$test = @{Step=0; Deadline=[DateTime]::Now.AddSeconds(150)}
$watch = New-Object Windows.Threading.DispatcherTimer
$watch.Interval = [TimeSpan]::FromMilliseconds(80)
function Click-Control($button) {
    if (!$button.IsEnabled) { throw "Disabled $($button.Name)" }
    $button.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
}
$watch.Add_Tick({
    try {
        if ([DateTime]::Now -gt $test.Deadline -or $g.Bad -or $g.Failed) { throw 'Timeout or gallery error' }
        if (!$g.Current -or !$g.Ready -or $m.Due -or $g.Active.motion -or $g.Export) { return }
        if ($env:NSS_CASE -eq 'all') {
            if (!$test.Ids) {
                $test.Ids=@($catalog.Keys)
                $test.Next=0
            }
            if ($test.Step -eq 0) {
                Set-Profile $test.Ids[$test.Next]
                $test.Step=1
            } elseif ($test.Step -eq 1) {
                Click-Control $ui.Play
                $test.Step=2
            } else {
                if (!$m.Playing -or $m.Clip.Files.Count -lt 2 -or $m.Cache.Count -gt 3) {throw "Playback failed $($g.Id)"}
                $test.Next++
                if ($test.Next -eq $test.Ids.Count) {
                    Write-Host "SUCCESS $($test.Next)"
                    $watch.Stop()
                    $window.Close()
                }
                $test.Step=0
            }
            return
        }
        switch ($test.Step) {
            0 {
                if ($ui.Motion.Visibility -ne 'Visible') { throw 'No playback controls' }
                $ui.Length.SelectedIndex=0
                $ui.Seek.Value=0.25
                Click-Control $ui.Play
                if (!$g.Active.motion) { throw 'No job' }
                Click-Control $ui.Play
                if ($g.Active.motion) { throw 'Cancel failed' }
                Click-Control $ui.Play
            }
            1 {
                if (!$m.Playing -or $m.Clip.Files.Count -ne 72) { throw "Bad length $($m.Clip.Files.Count)" }
                if ($m.Index -lt 3) { return }
                Click-Control $ui.Compare
                $ui.Strength.Value=63
                if (!$ui.EffectLayer.Clip -or $ui.After.Opacity -ne 0.63) { throw 'Compare failed' }
                $window.UpdateLayout()
                $edge = $ui.EffectLayer.TranslatePoint([Windows.Point]::new($ui.EffectLayer.Clip.Rect.X,0),$ui.Stage)
                $line = $ui.Rule.TranslatePoint([Windows.Point]::new($ui.Rule.Width/2,0),$ui.Stage)
                if ([math]::Abs($edge.X-$line.X) -gt 0.5) {throw 'Playback divider offset'}
                $test.Folder=$m.Clip.Folder
                $test.Frame=$ui.Before.Source
                if ($env:NSS_CAPTURE) { Capture-Gallery 'motion.png' }
                Click-Control $ui.Play
                $test.Index=$m.Index
            }
            2 {
                if ($m.Playing -or $test.Index -ne $m.Index) {throw 'Pause failed'}
                Click-Control $ui.Play
            }
            3 {
                if ($m.Index -eq $test.Index) {return}
                if ($ui.Before.Source -eq $test.Frame) {throw 'Frame did not advance'}
                $ui.Seek.Value=2
                $ui.Seek.Value=3.45
                $ui.Quality.SelectedIndex=1
            }
            4 {
                if (!$m.Playing -or $m.Clip.Files.Count -gt 15) {throw "Seek failed $($m.Playing) $($m.Clip.Files.Count) $($ui.Seek.Value) $($m.Resume)"}
                if ($m.Watch.Elapsed.TotalSeconds -lt 0.8) {return}
                Click-Control $ui.Loop
            }
            5 {
                if ($m.Playing) {return}
                if ($m.Index -ne $m.Clip.Files.Count-1) {throw 'Loop off failed'}
                $ui.Quality.SelectedIndex=0
                $ui.Seek.Value=0.25
                Click-Control $ui.Play
                if ($m.Clip.Folder -ne $test.Folder) {throw 'Cache miss'}
                Set-Profile 't4x1'
            }
            6 {
                if ($m.Playing -or $m.Clip) {throw 'Unexpected auto flash'}
                Set-Profile 'vhs'
            }
            7 {
                $ui.Seek.Value=0
                $ui.Length.SelectedIndex=2
                $ui.Quality.SelectedIndex=2
                Click-Control $ui.Play
            }
            8 {
                if (!$m.Playing -or $m.Clip.Files.Count -lt 2) {throw 'VHS failed'}
                if ($env:NSS_CASE -eq 'close') {
                    $ui.Seek.Value=1
                    Click-Control $ui.Play
                    $watch.Stop()
                    if (!$g.Active.motion) {throw "No active job on close"}
                    Write-Host 'SUCCESS motion'
                    $window.Close()
                    return
                }
                if ($m.Clip.Files.Count -lt 94 -or $ui.Before.Source.PixelWidth -ne 640) {throw 'Truncated clip or wrong size'}
                Click-Control $ui.Save
                if ($m.Playing -or !$g.Export) { throw 'Export failed' }
            }
            9 {
                if (!$g.Last) {throw 'Missing export'}
                Write-Host 'SUCCESS motion'
                $watch.Stop()
                $window.Close()
            }
        }
        $test.Step++
    } catch {
        Write-Host "FAILED $_ $($test.Step) $($_.ScriptStackTrace) $($ui.Status.Text)"
        $watch.Stop()
        if ($g.Export) { Stop-Export }
        $window.Close()
    }
})
$watch.Start()
