function Test-DividerPixels {
    $original,$effect = $ui.Before.Source,$ui.After.Source
    $strength,$split = $ui.Strength.Value,$g.Split
    $ui.Strength.Value = 100
    foreach ($w in 90,160) {
        $h = 250-$w
        $ui.Before.Source = [Windows.Media.Imaging.BitmapSource]::Create($w,$h,96,96,[Windows.Media.PixelFormats]::Bgr32,$null,[int[]](@(0xff0000)*($w*$h)),4*$w)
        $ui.After.Source = [Windows.Media.Imaging.BitmapSource]::Create($w,$h,96,96,[Windows.Media.PixelFormats]::Bgr32,$null,[int[]](@(0x0000ff)*($w*$h)),4*$w)
        $window.UpdateLayout()
        $left = $ui.After.TranslatePoint([Windows.Point]::new(0,0),$ui.Stage).X
        foreach ($fraction in 0.25,0.5,0.75) {
            $g.Split = ($left+$ui.After.ActualWidth*$fraction)/$ui.Stage.ActualWidth
            Sync-Preview
            $window.UpdateLayout()
            # Sample the rendered frame just outside the white line, above the grip.
            $point = $ui.Rule.TranslatePoint([Windows.Point]::new($ui.Rule.Width/2,$ui.Rule.Height/2-32),$window)
            $bitmap = [Windows.Media.Imaging.RenderTargetBitmap]::new([int]$window.ActualWidth,[int]$window.ActualHeight,96,96,[Windows.Media.PixelFormats]::Pbgra32)
            $bitmap.Render($window)
            $pixels = [byte[]]::new(36)
            $bitmap.CopyPixels([Windows.Int32Rect]::new(([int]$point.X-4),[int]$point.Y,9,1),$pixels,36,0)
            if ($pixels[2] -lt 240 -or $pixels[17] -lt 100 -or $pixels[32] -lt 240) {
                throw "Divider mismatch ${w}x$h at $fraction (image offset $left): $pixels"
            }
        }
    }
    $ui.Before.Source,$ui.After.Source = $original,$effect
    $ui.Strength.Value,$g.Split = $strength,$split
    Sync-Preview
}

function Capture-Gallery($fileName) {
    $window.UpdateLayout()
    $bitmap = [Windows.Media.Imaging.RenderTargetBitmap]::new([int]$window.ActualWidth,[int]$window.ActualHeight,96,96,[Windows.Media.PixelFormats]::Pbgra32)
    $bitmap.Render($window)
    $encoder = New-Object Windows.Media.Imaging.PngBitmapEncoder
    $encoder.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($bitmap))
    $stream = [IO.File]::Create((Join-Path $env:TEMP $fileName))
    try { $encoder.Save($stream) } finally { $stream.Dispose() }
}
if ($env:NSS_CASE -eq 'small') { $window.Width=870; $window.Height=570 }
$window.ShowInTaskbar = $false
$window.ShowActivated = $false
$window.WindowStartupLocation = 'Manual'
$window.Left = -20000
$window.Top = -20000
$test = @{Step=0; Deadline=[DateTime]::Now.AddSeconds(55)}
$watch = New-Object Windows.Threading.DispatcherTimer
$watch.Interval = [TimeSpan]::FromMilliseconds(150)
$watch.Add_Tick({
    try {
        if ($env:NSS_CASE -eq 'bad' -and !$timer.IsEnabled -and $g.Started -and !$g.Ready) {
            if ($ui.Save.IsEnabled -or !$ui.Status.Text) {throw 'No error state'}
            Write-Host 'SUCCESS bad input'
            $watch.Stop()
            $window.Close()
            return
        }
        if ($env:NSS_CASE -eq 'early' -and $g.Frame) {
            Write-Host 'SUCCESS early close'
            $watch.Stop()
            $window.Close()
            return
        }
        if ([DateTime]::Now -gt $test.Deadline -or ($g.Started -and !$timer.IsEnabled -and !$g.Ready) -or $g.Failed -or $g.Bad) {
            throw "$($ui.Status.Text) $($g.Failed) $($g.Done) $($g.Bad) $($g.Active.Keys) $($g.Current)"
        }
        if ($test.Step -eq 0 -and $g.Done -eq $catalog.Count -and $g.Current -eq 'pal') {
            if ($ui.Tiles.Children[1].TranslatePoint([Windows.Point]::new(0,0),$ui.Tiles).X -lt 100) { throw 'Single column' }
            Capture-Gallery 'gallery.png'
            $ui.Strength.Value=0
            if ($ui.After.Opacity -ne 0) {throw 'Zero opacity'}
            $ui.Reset.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
            if ($ui.After.Opacity -ne 1) {throw 'Reset'}
            $ui.Strength.Value=63
            $ui.Compare.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
            $test.Step=1
        } elseif ($test.Step -eq 1) {
            Capture-Gallery 'compare.png'
            if (!$g.Compare -or !$ui.EffectLayer.Clip -or $ui.After.Opacity -ne 0.63) {throw 'Comparison failed'}
            $g.Split=0.25
            Sync-Preview
            if ([math]::Abs($ui.EffectLayer.Clip.Rect.X - $ui.Stage.ActualWidth/4) -gt 1) {throw 'Divider'}
            Test-DividerPixels
            $g.Holding=$true
            Sync-Preview
            if ($ui.After.Opacity -ne 0 -or $ui.EffectLayer.Clip) {throw 'Hold original'}
            $g.Holding=$false
            foreach ($profile in 'teal','pencil') {
                Show-Group $catalog[$profile].Group
                if ($g.Id -ne $profile -or $catalog[$profile].Button.Visibility -ne 'Visible') {throw 'New group failed'}
                if (@($catalog.Values | Where-Object { $_.Button.Visibility -eq 'Visible' }).Count -ne 8) {throw 'Group size'}
            }
            $ui.Tabs.Children[2].RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
            if ($catalog['pal'].Button.Visibility -ne 'Collapsed') {throw 'Category not filtered'}
            Set-Profile 'amber'
            Update-Gallery
            Set-Profile 'apple'
            Update-Gallery
            $catalog['ibm'].Button.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
            $test.Step=2
        } elseif ($test.Step -eq 2 -and $g.Current -eq 'ibm') {
            $ui.Save.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
            if (!$g.Export) {throw $ui.Status.Text}
            $tmpOutput=$g.Export
            $ui.Cancel.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
            if ($g.Export -or [IO.File]::Exists($tmpOutput)) {throw 'Cancel failed'}
            $ui.Save.RaiseEvent([Windows.RoutedEventArgs]::new([Windows.Controls.Button]::ClickEvent))
            if (!$g.Export) {throw $ui.Status.Text}
            $test.Step=3
        } elseif ($test.Step -eq 3 -and !$g.Export) {
            if (!$g.Last) {throw $ui.Status.Text}
            if ($ui.Reveal.Visibility -ne 'Visible') {throw 'Missing reveal button'}
            Write-Host "SUCCESS $($g.Done) $($g.Last)"
            $watch.Stop()
            $window.Close()
        }
    } catch {
        Write-Host "FAILED $_ $($_.ScriptStackTrace)"
        $watch.Stop()
        if ($g.Export) { Stop-Export }
        $window.Close()
    }
})
$watch.Start()
