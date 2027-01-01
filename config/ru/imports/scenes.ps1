# Invoked by ffmpeg-run.ps1 in a dedicated Windows PowerShell STA process.
[CmdletBinding(PositionalBinding=$false)]
param([Parameter(Mandatory=$true)][string]$SourceFile)
$ErrorActionPreference = 'Stop'
$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
 Title="FFmpeg   /   Нарезка по сценам" Width="1080" Height="690" MinWidth="870" MinHeight="570"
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
  <Grid.RowDefinitions><RowDefinition Height="68"/><RowDefinition/><RowDefinition Height="78"/></Grid.RowDefinitions>
  <DockPanel Background="#191D25">
   <Border Background="#77E8CE" CornerRadius="9" Width="36" Height="36" Margin="22,0,12,0">
    <Path Data="M0,1 H7 V15 H0 Z M13,1 H20 V15 H13 Z M10,-2 V18" Stroke="#112528" StrokeThickness="1.7" HorizontalAlignment="Center" VerticalAlignment="Center"/>
   </Border>
   <TextBlock Text="Нарезка по сценам" FontSize="21" FontWeight="SemiBold"/>
   <TextBlock Name="File" HorizontalAlignment="Right" Foreground="#AEB7C7" Margin="20,0"/>
  </DockPanel>
  <Grid Grid.Row="1" Name="Editor">
   <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="304"/></Grid.ColumnDefinitions>
   <Grid Margin="22,16,22,18">
    <Grid.RowDefinitions><RowDefinition Height="44"/><RowDefinition/><RowDefinition Height="56"/><RowDefinition Height="94"/></Grid.RowDefinitions>
    <DockPanel>
     <TextBlock Text="Проверка склейки" FontWeight="SemiBold" FontSize="17"/>
     <TextBlock Name="Stamp" Foreground="#77E8CE" TextAlignment="Right" FontSize="17" FontFamily="Consolas"/>
    </DockPanel>
    <Grid Grid.Row="1">
     <Border Background="#090C11" CornerRadius="9"><Image Name="Preview" Stretch="Uniform"/></Border>
     <TextBlock Name="Hint" TextWrapping="Wrap" Foreground="#B4C0D4" Margin="26" TextAlignment="Center"/>
     <UniformGrid Name="Labels" Rows="1" Visibility="Collapsed">
      <Border Background="#B011141A" CornerRadius="5" HorizontalAlignment="Left" VerticalAlignment="Top" Padding="10,4" Margin="10"><TextBlock Text="До"/></Border>
      <Border Background="#B011141A" CornerRadius="5" HorizontalAlignment="Right" VerticalAlignment="Top" Padding="10,4" Margin="10"><TextBlock Text="После"/></Border>
     </UniformGrid>
    </Grid>
    <DockPanel Grid.Row="2" Margin="0,10,0,8">
     <Button Name="Remove" DockPanel.Dock="Right" Content="Убрать границу"/>
     <Button Name="Undo" DockPanel.Dock="Right" Margin="0,0,8,0" Content="Вернуть" ToolTip="Вернуть последнюю убранную границу"/>
     <TextBlock Name="Score" Foreground="#B4C0D4"/>
    </DockPanel>
    <Border Grid.Row="3" Background="#1B2029" CornerRadius="9" Padding="16,10">
     <Grid>
      <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition/></Grid.ColumnDefinitions>
      <StackPanel Margin="0,6,12,0">
       <DockPanel><TextBlock Name="Level" DockPanel.Dock="Right" Foreground="#77E8CE"/><TextBlock Text="Чувствительность"/></DockPanel>
       <Slider Name="Sensitivity" Minimum="1" Maximum="100" Value="60" Margin="0,12,0,0" IsSnapToTickEnabled="True" IsMoveToPointEnabled="True" ToolTip="Чем выше, тем больше границ"/>
      </StackPanel>
      <StackPanel Grid.Column="1" Margin="12,6,0,0">
       <DockPanel><TextBlock Name="MinValue" DockPanel.Dock="Right" Foreground="#77E8CE"/><TextBlock Text="Мин. длина сцены"/></DockPanel>
       <Slider Name="Minimum" Maximum="20" TickFrequency="0.5" Value="1" Margin="0,12,0,0" IsSnapToTickEnabled="True" IsMoveToPointEnabled="True"/>
      </StackPanel>
     </Grid>
    </Border>
   </Grid>
   <Border Grid.Column="1" Background="#191D25" Padding="15">
    <DockPanel>
     <DockPanel DockPanel.Dock="Top" Margin="6,8,6,15">
      <TextBlock Text="Сцены" FontSize="18" FontWeight="SemiBold"/>
      <TextBlock Name="Count" TextAlignment="Right" Foreground="#77E8CE"/>
     </DockPanel>
     <TextBlock DockPanel.Dock="Top" Text="Начало                 Длительность" Foreground="#AEB7C7" Margin="10,0,0,10"/>
     <ListBox Name="List" Background="Transparent" BorderThickness="0" Foreground="White" FontFamily="Consolas" FontSize="15" ScrollViewer.HorizontalScrollBarVisibility="Disabled">
      <ListBox.ItemContainerStyle><Style TargetType="ListBoxItem">
       <Setter Property="Padding" Value="10,10"/><Setter Property="Margin" Value="0,1"/>
       <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="ListBoxItem">
        <Border Name="Row" Background="#242936" CornerRadius="6" Padding="{TemplateBinding Padding}"><ContentPresenter/></Border>
        <ControlTemplate.Triggers>
         <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Row" Property="Background" Value="#354356"/></Trigger>
         <Trigger Property="IsSelected" Value="True"><Setter TargetName="Row" Property="Background" Value="#21564F"/></Trigger>
        </ControlTemplate.Triggers>
       </ControlTemplate></Setter.Value></Setter>
      </Style></ListBox.ItemContainerStyle>
     </ListBox>
    </DockPanel>
   </Border>
  </Grid>
  <Border Grid.Row="2" Background="#191D25" Padding="22,0">
   <DockPanel VerticalAlignment="Center">
    <Button Name="Save" DockPanel.Dock="Right" Content="Сохранить сцены" Background="#77E8CE" Foreground="#102726" FontWeight="SemiBold"/>
    <Button Name="Open" DockPanel.Dock="Right" Content="Открыть папку" Margin="0,0,10,0" Visibility="Collapsed"/>
    <StackPanel VerticalAlignment="Center" Margin="0,0,22,0">
     <TextBlock Name="Status" Foreground="#D0DBEB"/>
     <ProgressBar Name="Progress" Height="4" Margin="0,8,0,0" Background="#303744" Foreground="#77E8CE" BorderThickness="0"/>
    </StackPanel>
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
function Read-Frame($path,[int]$limit=0) {
    $stream = [IO.File]::OpenRead($path)
    try {
        $img = New-Object Windows.Media.Imaging.BitmapImage
        $img.BeginInit()
        $img.CacheOption = 'OnLoad'
        $img.StreamSource = $stream
        if ($limit) { $img.DecodePixelWidth = $limit }
        $img.EndInit()
        $img.Freeze()
        return $img
    } finally { $stream.Dispose() }
}

$main = Get-MainVideoIndex $SourceFile
if ($null -eq $main) { throw 'Нет видеопотока или изображения' }
$duration = Get-Duration $SourceFile
# End the last scene at the end of the video even if a soundtrack runs longer.
$probe = ((& $FFprobe -v error -select_streams $main -show_entries 'stream=start_time,duration:format=start_time' -of json $SourceFile 2>$null) -join '') | ConvertFrom-Json
$track = $probe.streams[0]
if ($track.duration -match '^[0-9.]+$' -and [double]$track.duration -gt 0) {
    $duration = [double]$track.duration
    if ($track.start_time -match '^-?[0-9.]+$' -and $probe.format.start_time -match '^-?[0-9.]+$') {
        $duration += [double]$track.start_time - [double]$probe.format.start_time
    }
}
if ($duration -le 0) { throw 'Не удалось определить длину видео' }
$audioCount = @(Get-Streams $SourceFile 'a').Count
$ui.File.Text = [IO.Path]::GetFileName($SourceFile)
$ui.File.ToolTip = $SourceFile
$log = "nss-scenes-$runId.txt"
$report = Join-Path $env:TEMP $log
$framePath = Join-Path $env:TEMP "nss-scenes-$runId.png"
$scene = @{Mode=''; Proc=$null; Ready=$false; Rebuild=$null; Pending=$null; Work=$null; Result=$null
    Marks=[Collections.Generic.List[object]]::new(); Removed=[Collections.Generic.Stack[long]]::new()
    Starts=@(); Index=0; Length=[long][math]::Round($duration*1000000); Selected=0}
function Format-Stamp([long]$us) {
    $span = [TimeSpan]::FromTicks($us*10)
    return '{0:00}:{1:00}:{2:00}.{3:000}' -f [math]::Floor($span.TotalHours),$span.Minutes,$span.Seconds,$span.Milliseconds
}
function Set-Status($message) {
    $ui.Status.ToolTip = $ui.Status.Text = "$message"
}
function Stop-SceneJob {
    $proc = $scene.Proc
    $scene.Proc = $null
    if ($proc) {
        try {
            if (!$proc.HasExited) { try { $proc.Kill() } catch { if (!$proc.HasExited) { throw } } }
            $proc.WaitForExit()
        } finally { $proc.Dispose() }
    }
}
function Clear-SceneWork {
    Stop-SceneJob
    foreach ($path in $framePath,$report) { if ([IO.File]::Exists($path)) { [IO.File]::Delete($path) } }
    if ($scene.Work -and [IO.Directory]::Exists($scene.Work)) {
        # Only remove the numbered files created in this run.
        for ($i=0; $i -le $scene.Index; $i++) {
            [IO.File]::Delete((Join-Path $scene.Work ('scene-{0:0000}.mp4' -f ($i+1))))
        }
        [IO.Directory]::Delete($scene.Work)
    }
    $scene.Work=$null
}
function Start-SceneJob($mode,$options) {
    $scene.Mode=$mode
    $scene.Proc=Start-EncoderProcess (@('-xerror')+$options)
    $scene.Err=$scene.Proc.StandardError.ReadToEndAsync()
    $scene.Line=$scene.Proc.StandardOutput.ReadLineAsync()
}
function Set-SceneMode($mode) {
    $scene.Mode=$mode
    $busy = $mode -in 'scan','export'
    $ui.Editor.IsEnabled = !$busy
    $ui.Progress.Visibility=if ($busy) { 'Visible' } else { 'Collapsed' }
    $ui.Save.Content = if ($busy) { 'Остановить' } elseif (!$scene.Ready) { 'Повторить анализ' } else { 'Сохранить сцены' }
    $ui.Save.IsEnabled = $busy -or !$scene.Ready -or $scene.Starts.Count -gt 1
}
function Start-Analysis {
    $ui.Progress.Value=0
    $ui.Hint.Text='Ищем резкие переходы между кадрами…'
    Set-Status 'Анализ видео…'
    Set-SceneMode 'scan'
    # Keep the original timestamps in microseconds. RGB also catches equal-luma cuts.
    $filter="settb=AVTB,scale=256:256:force_original_aspect_ratio=decrease:force_divisible_by=2,format=rgb24,scdet=threshold=2,metadata=mode=print:key=lavfi.scd.score:value=1.99:function=greater:file=$log"
    Start-SceneJob 'scan' @('-i',$SourceFile,'-map',"0:$main",'-vf',$filter,'-an','-fps_mode','passthrough','-f','null','-')
}
function Read-Marks {
    $scene.Marks.Clear()
    $when = $null
    foreach ($line in [IO.File]::ReadLines($report)) {
        if ($line -match '\bpts:\s*(\d+)') { $when=[long]$Matches[1] }
        elseif ($line -match '^lavfi.scd.score=([0-9.]+)' -and $null -ne $when) {
            $score = [double]::Parse($Matches[1],$inv)
            if ($when -gt 0 -and $when -lt $scene.Length) { $scene.Marks.Add(@{At=$when;Score=$score}) }
            $when=$null
        }
    }
    [IO.File]::Delete($report)
    $scene.Ready=$true
    $ui.Progress.Value=100
}
function Update-Labels {
    $ui.Level.Text = "$($ui.Sensitivity.Value)%"
    $ui.MinValue.Text = (Format-Num $ui.Minimum.Value) + ' s'
}
function Select-Scene {
    $i=$ui.List.SelectedIndex
    if ($i -lt 0) { return }
    $scene.Selected=$i
    $mark=$scene.Starts[$i]
    $ui.Stamp.Text=Format-Stamp $mark.At
    $ui.Remove.IsEnabled=$i -gt 0
    $ui.Score.Text=if ($i) { 'Разница кадров' + '  ' + (Format-Num $mark.Score) + '%' } else { 'Начало видео' }
    $ui.Labels.Visibility='Collapsed'
    $ui.Preview.Source=$null
    $ui.Hint.Text='Загрузка кадра…'
    if ($scene.Mode -eq 'preview') { Stop-SceneJob; $scene.Mode='' }
    $scene.Pending=[DateTime]::Now.AddMilliseconds(120)
}
function Update-Scenes {
    $scene.Rebuild=$null
    $threshold=2+(100-$ui.Sensitivity.Value)*0.2
    $gap=[long]($ui.Minimum.Value*1000000)
    $last=0L
    $scene.Starts=@(
        @{At=0L;Score=0}
        foreach ($m in $scene.Marks) {
            if ($m.Score -lt $threshold -or $m.At -le $last -or $m.At-$last -lt $gap -or $scene.Length-$m.At -lt $gap -or $scene.Removed.Contains($m.At)) {continue}
            $last=$m.At
            $m
        }
    )
    $rows=for ($i=0; $i -lt $scene.Starts.Count; $i++) {
        $at=$scene.Starts[$i].At
        $end=if ($i+1 -lt $scene.Starts.Count) { $scene.Starts[$i+1].At } else { $scene.Length }
        $scene.Starts[$i].End=$end
        (Format-Stamp $at) + '   ' + (Format-Stamp ($end-$at))
    }
    $ui.Count.Text="$($scene.Starts.Count)"
    $ui.List.ItemsSource=[string[]]@($rows)
    $ui.Undo.IsEnabled=$scene.Removed.Count -gt 0
    if ($scene.Mode -eq 'preview') { Stop-SceneJob }
    Set-SceneMode ''
    $ui.List.SelectedIndex=[math]::Min([int]$scene.Selected,($scene.Starts.Count-1))
    $ui.List.ScrollIntoView($ui.List.SelectedItem)
    if ($scene.Starts.Count -eq 1) { Set-Status 'Нет границ. Увеличь чувствительность или уменьши длину сцены.' }
    else { Set-Status 'Выбери сцену для проверки. Сохранение создаст отдельные файлы MP4.' }
}
function Start-ScenePreview {
    $scene.Pending=$null
    $at=$scene.Starts[$scene.Selected].At
    $resize='scale=480:360:force_original_aspect_ratio=decrease:force_divisible_by=2:reset_sar=1,setsar=1'
    $seek=0.0
    $filter=$resize
    if ($at) {
        # Reverse only a small, scaled lead-in to get the last frame before the cut.
        $lead=[math]::Min(1.0,$at/1000000.0)
        $seek=$at/1000000.0-$lead
        $t=Format-Num $lead
        $filter="$resize,split[pre][post];[pre]trim=end=$t,reverse,trim=end_frame=1,setpts=PTS-STARTPTS[left];[post]trim=start=$t,trim=end_frame=1,setpts=PTS-STARTPTS[right];[left][right]hstack=shortest=1"
    }
    Start-SceneJob 'preview' @('-y','-ss',(Format-Num $seek),'-i',$SourceFile,'-map',"0:$main",'-vf',$filter,'-frames:v','1','-update','1',$framePath)
}
function Start-Clip {
    $i=$scene.Index
    $mark=$scene.Starts[$i]
    $scene.Path=Join-Path $scene.Work ('scene-{0:0000}.mp4' -f ($i+1))
    $seek=Format-Num ($mark.At/1000000.0)
    $len=Format-Num (($mark.End-$mark.At)/1000000.0)
    $options=@('-n','-ss',$seek,'-i',$SourceFile,'-t',$len,'-map',"0:$main",'-map','0:a?','-map_chapters','-1','-vf',$evenSize,'-fps_mode','passthrough')
    Set-Status ('Сохранение сцены' + "  $($i+1) / $($scene.Starts.Count)")
    Start-SceneJob 'export' ($options+$scene.Codec+$mp4Audio+@($scene.Path))
}
function Start-SceneExport {
    $scene.Pending=$null
    $scene.Rebuild=$null
    Stop-SceneJob
    $ui.Open.Visibility='Collapsed'
    $ui.Progress.Value=0
    $scene.Index=0
    $scene.Dir=Get-OutDir ([IO.Path]::GetDirectoryName($SourceFile))
    $scene.Codec=Get-VideoArgs 18
    $scene.Work=Join-Path $scene.Dir ('.nss-scenes-'+[guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($scene.Work)
    Set-SceneMode 'export'
    Start-Clip
}
function Complete-Clip {
    if (!(Test-Output $scene.Path 'V:0') -or @(Get-Streams $scene.Path 'a').Count -ne $audioCount) { throw 'Не удалось проверить сохранённую сцену' }
    $scene.Index++
    if ($scene.Index -lt $scene.Starts.Count) { Start-Clip; return }
    $base=[IO.Path]::GetFileNameWithoutExtension($SourceFile)+' (scenes)'
    $target=Join-Path $scene.Dir $base
    $n=2
    while (Test-Path -LiteralPath $target) {
        $target=Join-Path $scene.Dir "$base ($n)"
        $n++
    }
    [IO.Directory]::Move($scene.Work,$target)
    $scene.Work=$null
    $scene.Result=$target
    $ui.Open.Visibility='Visible'
    $ui.Progress.Value=100
    Set-Status ('Сохранено' + "   $target")
    Set-SceneMode ''
    if (!$ui.Preview.Source) { Select-Scene }
}
function Reset-SceneJob($message) {
    $preview=$scene.Mode -eq 'preview'
    Clear-SceneWork
    Set-SceneMode ''
    if ($preview) { $ui.Hint.Text='Не удалось получить кадр'; $ui.Hint.ToolTip=$message }
    else {
        $ui.Progress.Value=0
        Set-Status $message
        if (!$scene.Ready) { $ui.Hint.Text=$message }
        else { Select-Scene }
    }
}
function Update-Job {
    $proc=$scene.Proc
    while ($scene.Line -and $scene.Line.IsCompleted) {
        $text=$scene.Line.Result
        if ($null -eq $text) { $scene.Line=$null; break }
        if ($scene.Mode -ne 'preview' -and $text -match '^out_time_us=(\d+)') {
            $us=[double]$Matches[1]
            if ($scene.Mode -eq 'export') { $us+=$scene.Starts[$scene.Index].At }
            $ui.Progress.Value=[math]::Min(99.9,100*$us/$scene.Length)
        }
        $scene.Line=$proc.StandardOutput.ReadLineAsync()
    }
    if (!$proc.HasExited) { return }
    if ($proc.ExitCode -ne 0) { throw ('Ошибка обработки видео' + ' ' + $scene.Err.Result) }
    Stop-SceneJob
    switch ($scene.Mode) {
        'scan' {
            Read-Marks
            $scene.Selected=1
            Update-Scenes
        }
        'preview' {
            $ui.Preview.Source=Read-Frame $framePath
            [IO.File]::Delete($framePath)
            $ui.Hint.Text=''
            if ($scene.Selected) { $ui.Labels.Visibility='Visible' }
            $scene.Mode=''
        }
        'export' { Complete-Clip }
    }
}
$ui.List.Add_SelectionChanged({ Select-Scene })
foreach ($slider in $ui.Sensitivity,$ui.Minimum) {
    $slider.Add_ValueChanged({
        Update-Labels
        if ($scene.Ready) {
            $ui.Save.IsEnabled=$false
            $scene.Rebuild=[DateTime]::Now.AddMilliseconds(120)
        }
    })
}
$ui.Remove.Add_Click({
    if ($scene.Selected -gt 0) {
        $scene.Removed.Push($scene.Starts[$scene.Selected].At)
        Update-Scenes
    }
})
$ui.Undo.Add_Click({
    if ($scene.Removed.Count) { [void]$scene.Removed.Pop(); Update-Scenes }
})
$ui.Open.Add_Click({ Start-Process explorer.exe -ArgumentList ('"'+$scene.Result+'"') })
$ui.Save.Add_Click({
    try {
        if ($scene.Mode -in 'scan','export') { Reset-SceneJob 'Операция отменена' }
        elseif (!$scene.Ready) { Start-Analysis }
        elseif ($scene.Starts.Count -gt 1) { Start-SceneExport }
    } catch { Reset-SceneJob $_.Exception.Message }
})
$window.Add_Closing({
    if ($scene.Mode -eq 'export' -and [Windows.MessageBox]::Show($window,'Остановить сохранение и закрыть окно?','FFmpeg','YesNo','Question') -ne 'Yes') { $_.Cancel=$true }
})
$timer=New-Object Windows.Threading.DispatcherTimer
$timer.Interval=[TimeSpan]::FromMilliseconds(75)
$timer.Add_Tick({
    try {
        if ($scene.Rebuild -and [DateTime]::Now -ge $scene.Rebuild) { Update-Scenes }
        if ($scene.Pending -and [DateTime]::Now -ge $scene.Pending) { Start-ScenePreview }
        if ($scene.Proc) { Update-Job }
    } catch { Reset-SceneJob $_.Exception.Message }
})
try {
    Update-Labels
    $ui.Remove.IsEnabled=$ui.Undo.IsEnabled=$false
    Start-Analysis
    $timer.Start()
    [void]$window.ShowDialog()
} finally {
    $timer.Stop()
    Clear-SceneWork
}
