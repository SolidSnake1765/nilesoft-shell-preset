# Invoked by ffmpeg-run.ps1 in a dedicated Windows PowerShell STA process.
[CmdletBinding(PositionalBinding=$false)]
param([Parameter(Mandatory=$true)][string[]]$Sources)
$ErrorActionPreference = 'Stop'
$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
 Title="FFmpeg   /   Сравнение" Width="1120" Height="740" MinWidth="870" MinHeight="570"
 WindowStartupLocation="CenterScreen" Background="#11141A" Foreground="#F5F6F9" FontFamily="Segoe UI" FontSize="14" UseLayoutRounding="True" TextOptions.TextFormattingMode="Display">
 <Window.Resources>
  <Style TargetType="Button">
   <Setter Property="Background" Value="#2B303B"/><Setter Property="Foreground" Value="#F6F8FD"/>
   <Setter Property="Padding" Value="15,8"/><Setter Property="Cursor" Value="Hand"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
    <Border Name="Surface" CornerRadius="7" Background="{TemplateBinding Background}" Padding="{TemplateBinding Padding}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}">
     <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
    </Border>
    <ControlTemplate.Triggers>
     <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="Surface" Property="BorderBrush" Value="#84E6D1"/></Trigger>
     <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Surface" Property="Opacity" Value=".80"/></Trigger>
     <Trigger Property="IsPressed" Value="True"><Setter TargetName="Surface" Property="Opacity" Value=".62"/></Trigger>
     <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Surface" Property="Opacity" Value=".38"/></Trigger>
    </ControlTemplate.Triggers>
   </ControlTemplate></Setter.Value></Setter>
   <Setter Property="BorderThickness" Value="0"/>
  </Style>
  <Style TargetType="TextBlock"><Setter Property="VerticalAlignment" Value="Center"/><Setter Property="TextTrimming" Value="CharacterEllipsis"/></Style>
  <Style TargetType="ScrollBar">
   <Setter Property="Width" Value="9"/>
   <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ScrollBar">
    <Track Name="PART_Track" IsDirectionReversed="True"><Track.Thumb><Thumb><Thumb.Template><ControlTemplate><Border CornerRadius="4" Background="#535968"/></ControlTemplate></Thumb.Template></Thumb></Track.Thumb></Track>
   </ControlTemplate></Setter.Value></Setter>
  </Style>
 </Window.Resources>
 <Grid>
  <Grid.RowDefinitions><RowDefinition Height="68"/><RowDefinition/><RowDefinition Height="72"/></Grid.RowDefinitions>
  <DockPanel Background="#191D25">
   <Border Background="#77E8CE" CornerRadius="9" Width="36" Height="36" Margin="22,0,12,0">
    <Path Data="M0,1 H6 M12,1 H18 V15 H12 M6,15 H0 V1 M9,-2 V18" Stroke="#112528" StrokeThickness="2" HorizontalAlignment="Center" VerticalAlignment="Center"/>
   </Border>
   <TextBlock Text="Сравнение" FontSize="21" FontWeight="SemiBold"/>
   <TextBlock Name="Size" HorizontalAlignment="Right" Foreground="#93DECF" Margin="20,0"/>
  </DockPanel>
  <Grid Grid.Row="1" Name="Editor">
   <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="254"/></Grid.ColumnDefinitions>
   <Grid Margin="20,12,20,10">
    <Grid.RowDefinitions><RowDefinition Height="48"/><RowDefinition/><RowDefinition Height="56"/></Grid.RowDefinitions>
    <Grid Margin="0,0,0,10">
     <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="70"/><ColumnDefinition/></Grid.ColumnDefinitions>
     <DockPanel><TextBlock Foreground="#77E8CE" Text="A" FontWeight="Bold" Margin="0,0,10,0"/><TextBlock Name="First"/></DockPanel>
     <Button Grid.Column="1" Name="Swap" Content="⇄" FontSize="22" Padding="0" Margin="9,0" ToolTip="Поменять местами"/>
     <DockPanel Grid.Column="2"><TextBlock DockPanel.Dock="Right" Foreground="#FFBE91" Text="B" FontWeight="Bold" Margin="10,0,0,0"/><TextBlock Name="Second" TextAlignment="Right"/></DockPanel>
    </Grid>
    <Border Grid.Row="1" Background="#090B10" CornerRadius="9" Name="Stage">
     <Grid Name="Frame" ClipToBounds="True" Background="Black" Cursor="SizeWE" Width="1" Height="1">
      <Image Name="LeftImage" Stretch="Fill"/>
      <Image Name="RightImage" Stretch="Fill"/>
      <Canvas IsHitTestVisible="False">
       <Rectangle Name="Rule" Fill="White"/>
       <Border Name="Grip" Width="36" Height="36" Background="#F8FFFFFF" CornerRadius="18">
        <Path Name="Arrows" Data="M5,0 L0,5 L5,10 M13,0 L18,5 L13,10" Stroke="#152229" StrokeThickness="2" HorizontalAlignment="Center" VerticalAlignment="Center" RenderTransformOrigin=".5,.5"/>
       </Border>
      </Canvas>
     </Grid>
    </Border>
    <DockPanel Grid.Row="2" Margin="0,12,0,0">
     <Button Name="Play" Content="▶" Width="48" Padding="0" ToolTip="Воспроизвести сравнение"/>
     <TextBlock Name="Clock" DockPanel.Dock="Right" Margin="14,0,0,0" Foreground="#D4D9E5" FontSize="13"/>
     <Slider Name="Time" Margin="14,0,0,0" VerticalAlignment="Center" IsMoveToPointEnabled="True"/>
    </DockPanel>
   </Grid>
   <Border Grid.Column="1" Background="#1B2029" Padding="17,18">
    <StackPanel>
     <DockPanel><TextBlock Text="Граница" FontWeight="SemiBold" FontSize="16"/><TextBlock Name="Percent" Foreground="#77E8CE" TextAlignment="Right"/></DockPanel>
     <Slider Name="Split" Maximum="100" Value="50" Margin="0,14" IsMoveToPointEnabled="True"/>
     <UniformGrid Rows="1">
      <Button Name="Vertical" Content="Вертикаль" Padding="2,9" Margin="0,0,3,0"/>
      <Button Name="Horizontal" Content="Горизонталь" Padding="2,9" Margin="3,0,0,0"/>
     </UniformGrid>
     <TextBlock Text="Движение в MP4" Margin="0,22,0,10" FontWeight="SemiBold"/>
     <Button Name="Motion"/>
     <TextBlock Text="Длительность" Name="LengthLabel" Margin="0,18,0,9" FontWeight="SemiBold"/>
     <UniformGrid Rows="1" Name="Length">
      <Button Name="Short" Content="4 с" Padding="0,8" Margin="0,0,4,0"/>
      <Button Name="Medium" Content="6 с" Padding="0,8" Margin="2,0"/>
      <Button Name="Long" Content="10 с" Padding="0,8" Margin="4,0,0,0"/>
     </UniformGrid>
     <TextBlock Text="Звук в MP4" Name="SoundLabel" Margin="0,18,0,9" FontWeight="SemiBold"/>
     <UniformGrid Rows="1" Name="Sound">
      <Button Name="AudioA" Content="A" Margin="0,0,4,0"/>
      <Button Name="AudioB" Content="B" Margin="2,0"/>
      <Button Name="Mute" Content="Выкл." Padding="0,8" Margin="4,0,0,0"/>
     </UniformGrid>
     <TextBlock Text="Перетащи границу на кадре. PNG сохранит её положение." TextWrapping="Wrap" Foreground="#AAB5C6" Margin="0,19,0,0"/>
    </StackPanel>
   </Border>
  </Grid>
  <Border Grid.Row="2" Background="#191D25" Padding="20,0">
   <DockPanel VerticalAlignment="Center">
    <Button DockPanel.Dock="Right" Name="Save" Content="Сохранить MP4" Background="#77E8CE" Foreground="#102726" FontWeight="SemiBold"/>
    <Button DockPanel.Dock="Right" Name="Snap" Content="Кадр PNG" Margin="0,0,10,0"/>
    <Button DockPanel.Dock="Right" Name="Reveal" Content="Показать файл" Visibility="Collapsed" Margin="0,0,10,0"/>
    <TextBlock Name="Status" Foreground="#C5CEDC" Margin="0,0,12,0"/>
   </DockPanel>
  </Border>
 </Grid>
</Window>
"@
$window = [Windows.Markup.XamlReader]::Parse($xaml)
$ui = @{}
foreach ($m in [regex]::Matches($xaml,' Name="(\w+)"')) {
    $key = $m.Groups[1].Value
    $ui[$key] = $window.FindName($key)
}
if ($Sources.Count -ne 2) { throw 'Выбери два изображения или видео' }
$pair = foreach ($src in $Sources) {
    $ext = [IO.Path]::GetExtension($src).TrimStart('.')
    $movie = $videoExt -contains $ext
    if (!$movie -and $ext -notin 'jpg','jpeg','png','webp','avif','bmp','tif','tiff','gif') { throw 'Выбери два изображения или видео' }
    $main = Get-MainVideoIndex $src
    if ($null -eq $main) { throw 'Нет видеопотока или изображения' }
    $meta = ((& $FFprobe -v error -select_streams $main -show_entries 'stream=width,height,duration,sample_aspect_ratio:stream_side_data=rotation' -of json $src 2>$null) -join '') | ConvertFrom-Json
    $s = $meta.streams[0]
    $w = [double]$s.width
    $h = [double]$s.height
    if ($w -lt 1 -or $h -lt 1) { throw 'Нет видеопотока или изображения' }
    if ($s.sample_aspect_ratio -match '^([1-9]\d*):([1-9]\d*)$') { $w *= [double]$Matches[1] / [double]$Matches[2] }
    if (@($s.side_data_list | Where-Object { [int]$_.rotation % 180 }).Count) { $w,$h = $h,$w }
    $duration = 0.0
    if ($movie) {
        $duration = if ($s.duration -match '^\d+(\.\d+)?$' -and [double]$s.duration -gt 0) { [double]$s.duration } else { Get-OutputDuration $src }
        if ($duration -le 0) { throw 'Не удалось определить длину видео' }
    }
    @{File=$src; Index=$main; Movie=$movie; Audio=($movie -and @(Get-Streams $src 'a').Count -gt 0)
      Duration=$duration; W=[int](2*[math]::Max(1.0,[math]::Round($w/2))); H=[int](2*[math]::Max(1.0,[math]::Round($h/2)))}
}
$movies = @($pair | Where-Object Movie)
$c = @{Seconds=6; Sound=-1; Vertical=$true; Motion=0; Playing=$false; Internal=$false; Ready=$false
       Process=$null; Saving=$false; Seek=$null; Order=@(0,1); Time=0.0; Watch=[Diagnostics.Stopwatch]::new()}
if ($movies.Count) {
    $c.Seconds = ($movies | ForEach-Object { $_.Duration } | Measure-Object -Minimum).Minimum
    $ui.Length.Visibility = $ui.LengthLabel.Visibility = 'Collapsed'
}
if ($pair[0].Audio) { $c.Sound=0 } elseif ($pair[1].Audio) { $c.Sound=1 }
else { $ui.Sound.Visibility = $ui.SoundLabel.Visibility = 'Collapsed' }
$width = $pair[0].W
$height = $pair[0].H
$scale = [math]::Min(1.0,[math]::Min(960.0/$width,640.0/$height))
$pw = [int](2*[math]::Max(1.0,[math]::Round($width*$scale/2)))
$ph = [int](2*[math]::Max(1.0,[math]::Round($height*$scale/2)))
$bytes = New-Object byte[] ($pw*$ph*8)
$images = foreach ($i in 0,1) { [Windows.Media.Imaging.WriteableBitmap]::new($pw,$ph,96,96,[Windows.Media.PixelFormats]::Bgr32,$null) }
$ui.Size.Text = "$width × $height   /   30 fps"
$motions = @('Туда и обратно','Один проход','Без движения')
function Set-Active($button,$on) {
    $button.Background = if ($on) { '#22564F' } else { '#2B303B' }
    $button.Foreground = if ($on) { '#8EF6DF' } else { '#F6F8FD' }
}
function Sync-Line {
    $x = $ui.Frame.Width
    $y = $ui.Frame.Height
    $f = $ui.Split.Value/100
    $ui.Percent.Text = "$([math]::Round(100*$f))%"
    if ($c.Vertical) {
        $left = $x*$f; $top = 0
        $ui.Rule.Width = 2; $ui.Rule.Height = $y
    } else {
        $left = 0; $top = $y*$f
        $ui.Rule.Width = $x; $ui.Rule.Height = 2
    }
    $ui.RightImage.Clip = [Windows.Media.RectangleGeometry]::new([Windows.Rect]::new($left,$top,($x-$left),($y-$top)))
    [Windows.Controls.Canvas]::SetLeft($ui.Rule,($left-1))
    [Windows.Controls.Canvas]::SetTop($ui.Rule,($top-1))
    [Windows.Controls.Canvas]::SetLeft($ui.Grip,($left+$ui.Rule.Width/2-18))
    [Windows.Controls.Canvas]::SetTop($ui.Grip,($top+$ui.Rule.Height/2-18))
}
function Sync-Controls {
    $a,$b = $c.Order
    $ui.First.Text = [IO.Path]::GetFileName($pair[$a].File)
    $ui.Second.Text = [IO.Path]::GetFileName($pair[$b].File)
    $ui.First.ToolTip = $pair[$a].File
    $ui.Second.ToolTip = $pair[$b].File
    $ui.LeftImage.Source = $images[$a]
    $ui.RightImage.Source = $images[$b]
    $ui.AudioA.IsEnabled = $pair[$a].Audio
    $ui.AudioB.IsEnabled = $pair[$b].Audio
    Set-Active $ui.AudioA ($c.Sound -eq $a)
    Set-Active $ui.AudioB ($c.Sound -eq $b)
    Set-Active $ui.Mute ($c.Sound -eq -1)
    Set-Active $ui.Vertical $c.Vertical
    Set-Active $ui.Horizontal (!$c.Vertical)
    Set-Active $ui.Short ($c.Seconds -eq 4)
    Set-Active $ui.Medium ($c.Seconds -eq 6)
    Set-Active $ui.Long ($c.Seconds -eq 10)
    $ui.Motion.Content = $motions[$c.Motion]
    $ui.Frame.Cursor = if ($c.Vertical) { 'SizeWE' } else { 'SizeNS' }
    $ui.Arrows.RenderTransform = [Windows.Media.RotateTransform]::new(90*[int](!$c.Vertical))
    $ui.Time.Maximum = $c.Seconds
    Sync-Line
}
function Set-Position([double]$seconds,[bool]$animate) {
    $c.Internal = $true
    try {
        $c.Time = $ui.Time.Value = [math]::Min($seconds,[double]$c.Seconds)
        $ui.Clock.Text = '{0:0.00} / {1:0.00} s' -f $c.Time,$c.Seconds
        if ($animate -and $c.Motion -ne 2) {
            $ui.Split.Value = 50+50*[math]::Cos((2-$c.Motion)*[math]::PI*$c.Time/$c.Seconds)
        }
    } finally { $c.Internal=$false }
}
function Get-CompareArgs($mode) {
    $preview = $mode -eq 'preview'
    $video = $mode -eq 'mp4'
    $loop = $video -or ($preview -and $c.Playing -and $movies.Count)
    $x,$y,$fps = if ($preview) { $pw,$ph,15 } else { $width,$height,30 }
    $options = @()
    $graph = ''
    foreach ($i in 0,1) {
        $p = $pair[$i]
        if (!$video -and $p.Movie -and $c.Time -gt 0) {
            $options += @('-ss',(Format-Num ([math]::Max(0.0,[math]::Min($c.Time,($c.Seconds-0.1))))))
        }
        $options += @('-i',$p.File)
        $graph += "[$($i):$($p.Index)]setpts=PTS-STARTPTS,scale=$($x):$($y):force_original_aspect_ratio=decrease:force_divisible_by=2:reset_sar=1,pad=$($x):$($y):(ow-iw)/2:(oh-ih)/2,setsar=1"
        if ($loop) {
            if (!$p.Movie) { $graph += ",trim=end_frame=1,loop=loop=-1:size=1:start=0,settb=AVTB,setpts=N/($fps*TB)" }
            $graph += ",tpad=stop_mode=clone:stop_duration=0.1,fps=$fps"
        }
        $graph += ",format=gbrp[v$i];"
    }
    if ($preview) {
        $graph += '[v0][v1]vstack=shortest=1[out]'
        $options += @('-filter_complex',$graph,'-map','[out]')
        if (!$loop) { $options += @('-frames:v','1') }
        else { $options += @('-t',(Format-Num ($c.Seconds-$c.Time))) }
        return $options + @('-pix_fmt','bgr0','-f','rawvideo','pipe:1')
    }
    $a,$b = $c.Order
    $axis,$size = if ($c.Vertical) { 'X','W' } else { 'Y','H' }
    $time = Format-Num $c.Seconds
    $pos = Format-Num ($ui.Split.Value/100)
    if ($video -and $c.Motion -ne 2) { $pos = "(0.5+0.5*cos($(2-$c.Motion)*PI*T/$time))" }
    $line = [math]::Max(1,[int]([math]::Min($width,$height)/720))
    $edge = "$size*$pos"
    $graph += "[v$a][v$b]blend=shortest=1:all_expr='if(lt(abs($axis-$edge),$line),255,if(lt($axis,$edge),A,B))'[out]"
    $options += @('-filter_complex',$graph,'-map','[out]')
    if (!$video) { return $options + @('-frames:v','1','-update','1','-pix_fmt','rgb24') }
    if ($c.Sound -ge 0) { $options += @('-map',"$($c.Sound):a:0") + $mp4Audio }
    return $options + (Get-VideoArgs 18) + @('-t',$time)
}
function Stop-Worker {
    $proc = $c.Process
    $c.Process = $null
    if ($proc) {
        try {
            if (!$proc.HasExited) { try { $proc.Kill() } catch { if (!$proc.HasExited) { throw } } }
            $proc.WaitForExit()
        } finally { $proc.Dispose() }
    }
    if ($c.Temp -and $script:owned.ContainsKey($c.Temp)) {
        [IO.File]::Delete($c.Temp)
        $script:owned.Remove($c.Temp)
    }
    $c.Temp = $null
}
function Pause-Preview {
    $c.Playing = $false
    $c.Watch.Reset()
    $ui.Play.Content = '▶'
    if (!$c.Saving -and $c.Process) {
        Stop-Worker
        # A canceled pipe read may still own its destination buffer.
        $script:bytes = New-Object byte[] ($pw*$ph*8)
    }
}
function Set-Busy($saving) {
    $c.Saving = $saving
    $ui.Editor.IsEnabled = !$saving
    $ui.Play.IsEnabled = $c.Ready
    $ui.Snap.IsEnabled = !$saving -and $c.Ready
    $ui.Save.Content = if ($saving) { 'Остановить' } else { 'Сохранить MP4' }
    $ui.Save.IsEnabled = $saving -or $c.Ready
}
function Show-Failure($message) {
    Stop-Worker
    Pause-Preview
    Set-Busy $false
    $ui.Status.ToolTip = $ui.Status.Text = "$message"
    $ui.Play.IsEnabled = $true
}
function Start-Preview {
    Stop-Worker
    $c.Seek = $null
    $c.Start = $c.Time
    $c.Number = 0
    $c.Offset = 0
    $c.Watch.Reset()
    if (!$movies.Count -and $c.Ready) { $c.Watch.Start(); return }
    $c.Ready = $false
    Set-Busy $false
    $ui.Status.Text = 'Загрузка кадра…'
    $c.Process = Start-EncoderProcess (Get-CompareArgs 'preview') -RawPreview
    $c.Err = $c.Process.StandardError.ReadToEndAsync()
    $c.Read = $c.Process.StandardOutput.BaseStream.ReadAsync($bytes,0,$bytes.Length)
}
function Read-Preview {
    if (!$c.Process -or !$c.Read.IsCompleted) { return }
    if ($c.Number/15.0 -gt $c.Watch.Elapsed.TotalSeconds) { return }
    while ($c.Read.IsCompleted) {
        $n = $c.Read.Result
        if (!$n) {
            $c.Process.WaitForExit()
            $msg = $c.Err.Result
            if (!$c.Number -or $c.Process.ExitCode -ne 0) { throw ('Не удалось получить кадр' + ' ' + $msg) }
            Set-Position $c.Seconds $true
            Pause-Preview
            return
        }
        $c.Offset += $n
        if ($c.Offset -eq $bytes.Length) {
            foreach ($i in 0,1) {
                $images[$i].WritePixels([Windows.Int32Rect]::new(0,0,$pw,$ph),$bytes,($pw*4),($i*$pw*$ph*4))
            }
            $c.Offset = 0
            if (!$c.Ready) {
                $ui.Status.Text = 'Предпросмотр без звука'
                $ui.Status.ToolTip = $null
                $c.Ready = $true
                Set-Busy $false
                $c.Watch.Restart()
            }
            if (!$c.Playing -or !$movies.Count) { Stop-Worker; return }
            Set-Position ($c.Start+$c.Number/15.0) $true
            $c.Number++
            $c.Read = $c.Process.StandardOutput.BaseStream.ReadAsync($bytes,0,$bytes.Length)
            return
        }
        $c.Read = $c.Process.StandardOutput.BaseStream.ReadAsync($bytes,$c.Offset,($bytes.Length-$c.Offset))
    }
}
function Save-Comparison($ext) {
    try {
        if ($c.Saving) {
            Stop-Worker
            Set-Busy $false
            $ui.Status.Text = 'Сохранение отменено'
            return
        }
        Pause-Preview
        $ui.Reveal.Visibility = 'Collapsed'
        $dir = Get-OutDir ([IO.Path]::GetDirectoryName($Sources[0]))
        $name = [IO.Path]::GetFileNameWithoutExtension($Sources[0]) + '_compare'
        $c.Temp = New-Output (Get-FreePath $dir $name $ext)
        $c.Ext = $ext
        Set-Busy $true
        $ui.Status.Text = 'Сохранение…'
        $c.Process = Start-EncoderProcess ((Get-CompareArgs $ext) + @($c.Temp))
        $c.Err = $c.Process.StandardError.ReadToEndAsync()
        $c.Line = $c.Process.StandardOutput.ReadLineAsync()
    } catch { Show-Failure $_.Exception.Message }
}
function Read-Export {
    while ($c.Line -and $c.Line.IsCompleted) {
        $line = $c.Line.Result
        if ($null -eq $line) { $c.Line=$null; break }
        if ($line -match '^out_time_us=(\d+)') {
            $ui.Status.Text = 'Сохранение…' + ' ' + [math]::Min(100.0,[math]::Round([double]$Matches[1]/10000/$c.Seconds)) + '%'
        }
        $c.Line = $c.Process.StandardOutput.ReadLineAsync()
    }
    if (!$c.Process.HasExited) { return }
    if ($c.Process.ExitCode -ne 0 -or !(Test-Output $c.Temp 'V:0')) { throw ('Не удалось получить кадр' + ' ' + $c.Err.Result) }
    if ($c.Ext -eq 'mp4' -and $c.Sound -ge 0 -and !(Test-Output $c.Temp 'a:0')) { throw 'Не все звуковые дорожки сохранены' }
    Publish-Output $c.Temp
    Stop-Worker
    Set-Busy $false
    $ui.Status.Text = 'Сохранено' + '   ' + [IO.Path]::GetFileName($script:lastOutput)
    $ui.Status.ToolTip = $script:lastOutput
    $ui.Reveal.Visibility = 'Visible'
}
function Move-Line($point) {
    if ($c.Vertical) { $ui.Split.Value = 100*$point.X/$ui.Frame.Width }
    else { $ui.Split.Value = 100*$point.Y/$ui.Frame.Height }
}
$ui.Frame.Add_MouseLeftButtonDown({
    [void]$ui.Frame.CaptureMouse()
    Move-Line ($_.GetPosition($ui.Frame))
})
$ui.Frame.Add_MouseMove({ if ($ui.Frame.IsMouseCaptured) { Move-Line ($_.GetPosition($ui.Frame)) } })
$ui.Frame.Add_MouseLeftButtonUp({ $ui.Frame.ReleaseMouseCapture() })
$ui.Stage.Add_SizeChanged({
    $ratio = [math]::Min($ui.Stage.ActualWidth/$width,$ui.Stage.ActualHeight/$height)
    $ui.Frame.Width = $width*$ratio
    $ui.Frame.Height = $height*$ratio
    Sync-Line
})
$ui.Split.Add_ValueChanged({
    if (!$c.Internal -and $c.Playing -and $c.Ready) { Pause-Preview }
    Sync-Line
})
$ui.Swap.Add_Click({ [array]::Reverse($c.Order); Sync-Controls })
$ui.Vertical.Add_Click({ $c.Vertical=$true; Sync-Controls })
$ui.Horizontal.Add_Click({ $c.Vertical=$false; Sync-Controls })
$ui.AudioA.Add_Click({ $c.Sound=$c.Order[0]; Sync-Controls })
$ui.AudioB.Add_Click({ $c.Sound=$c.Order[1]; Sync-Controls })
$ui.Mute.Add_Click({ $c.Sound=-1; Sync-Controls })
$ui.Motion.Add_Click({ $c.Motion=($c.Motion+1)%3; Sync-Controls })
foreach ($button in $ui.Short,$ui.Medium,$ui.Long) {
    $button.Add_Click({
        Pause-Preview
        $c.Seconds = @{Short=4;Medium=6;Long=10}[$this.Name]
        Set-Position 0 $false
        Sync-Controls
    })
}
$ui.Time.Add_ValueChanged({
    if (!$c.Internal) {
        Pause-Preview
        Set-Position $ui.Time.Value $true
        if ($movies.Count) {
            $c.Ready=$false
            Set-Busy $false
            $c.Seek=[DateTime]::Now.AddMilliseconds(120)
        }
    }
})
$ui.Play.Add_Click({
    try {
        if ($c.Playing) { Pause-Preview; return }
        if ($c.Time -ge $c.Seconds-0.1) { Set-Position 0 $false }
        $c.Playing=$true
        $ui.Play.Content='Ⅱ'
        Set-Position $c.Time $true
        Start-Preview
    } catch { Show-Failure $_.Exception.Message }
})
$ui.Snap.Add_Click({ Save-Comparison 'png' })
$ui.Save.Add_Click({ Save-Comparison 'mp4' })
$ui.Reveal.Add_Click({ Start-Process explorer.exe -ArgumentList ('/select,"' + $script:lastOutput + '"') })
$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(16)
$timer.Add_Tick({
    try {
        if ($c.Saving) { Read-Export; return }
        if ($c.Seek -and [DateTime]::Now -ge $c.Seek) { Start-Preview }
        Read-Preview
        if ($c.Playing -and !$movies.Count -and $c.Ready) {
            Set-Position ($c.Start+$c.Watch.Elapsed.TotalSeconds) $true
            if ($c.Time -ge $c.Seconds) { Pause-Preview }
        }
    } catch { Show-Failure $_.Exception.Message }
})
$window.Add_Closing({
    if ($c.Saving -and [Windows.MessageBox]::Show($window,'Остановить сохранение и закрыть окно?','FFmpeg','YesNo','Question') -ne 'Yes') { $_.Cancel=$true }
})
try {
    Sync-Controls
    Set-Position 0 $false
    Start-Preview
    $timer.Start()
    [void]$window.ShowDialog()
} finally {
    $timer.Stop()
    Stop-Worker
}
