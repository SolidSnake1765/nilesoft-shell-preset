# Invoked by ffmpeg-run.ps1 in a dedicated Windows PowerShell STA process.
[CmdletBinding(PositionalBinding=$false)]
param([Parameter(Mandatory=$true)][string[]]$Sources)
$ErrorActionPreference = 'Stop'
$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
 Title="FFmpeg   /   Умный монтаж" Width="1140" Height="760" MinWidth="940" MinHeight="625"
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
  <Grid.RowDefinitions><RowDefinition Height="64"/><RowDefinition/><RowDefinition Height="72"/></Grid.RowDefinitions>
  <DockPanel Background="#191D25">
   <Border Background="#77E8CE" CornerRadius="9" Width="36" Height="36" Margin="22,0,12,0">
    <Path Data="M0,1 L20,15 V1 L0,15 Z" Stroke="#112528" StrokeThickness="1.7" HorizontalAlignment="Center" VerticalAlignment="Center"/>
   </Border>
   <TextBlock Text="Умный монтаж" FontSize="21" FontWeight="SemiBold"/>
   <TextBlock Name="Summary" HorizontalAlignment="Right" Foreground="#8EF6DF" Margin="20,0"/>
  </DockPanel>
  <Grid Grid.Row="1" Name="Editor">
   <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="316"/></Grid.ColumnDefinitions>
   <Grid Margin="20,0,20,12">
    <Grid.RowDefinitions><RowDefinition Height="50"/><RowDefinition/><RowDefinition Height="52"/><RowDefinition Height="47"/><RowDefinition Height="112"/><RowDefinition Height="42"/></Grid.RowDefinitions>
    <DockPanel>
     <TextBlock Text="Предпросмотр перехода" FontWeight="SemiBold" FontSize="16"/>
     <TextBlock Name="Pair" TextAlignment="Right" Foreground="#AEB7C7" Margin="14,0,0,0"/>
    </DockPanel>
    <Border Grid.Row="1" Background="#080A0F" CornerRadius="9">
     <Grid>
      <Image Name="Preview" Stretch="Uniform"/>
      <TextBlock Name="Hint" TextWrapping="Wrap" Foreground="#B4C0D4" Margin="26" TextAlignment="Center"/>
     </Grid>
    </Border>
    <DockPanel Grid.Row="2" Margin="0,10,0,4">
     <Button Name="Play" Content="▶" Width="46" Padding="0" ToolTip="Пуск или пауза"/>
     <TextBlock DockPanel.Dock="Right" Text="Без звука" Foreground="#ABB3C3" Margin="12,0,0,0"/>
     <Slider Name="Time" VerticalAlignment="Center" Margin="14,0,0,0" IsMoveToPointEnabled="True" IsSnapToTickEnabled="True"/>
    </DockPanel>
    <DockPanel Grid.Row="3">
     <Button Name="All" DockPanel.Dock="Right" Content="Применить ко всем" Padding="12,6" VerticalAlignment="Center"/>
     <TextBlock Name="Title" FontSize="16" FontWeight="SemiBold"/>
    </DockPanel>
    <UniformGrid Name="Styles" Grid.Row="4" Columns="4" Rows="3"/>
    <DockPanel Grid.Row="5" Margin="0,6,0,0">
     <TextBlock Text="Длительность" Margin="0,0,14,0"/>
     <TextBlock Name="Seconds" DockPanel.Dock="Right" Foreground="#8EF6DF" Margin="14,0,0,0"/>
     <Slider Name="Length" Minimum="0.2" Maximum="3" TickFrequency="0.1" IsSnapToTickEnabled="True" IsMoveToPointEnabled="True" VerticalAlignment="Center"/>
    </DockPanel>
   </Grid>
   <Border Grid.Column="1" Background="#191D25" Padding="15">
    <DockPanel>
     <DockPanel DockPanel.Dock="Top" Margin="4,0,4,10">
      <Button DockPanel.Dock="Right" Name="Down" Content="↓" ToolTip="Переместить ниже" Padding="12,6"/>
      <Button DockPanel.Dock="Right" Name="Up" Content="↑" ToolTip="Переместить выше" Padding="12,6" Margin="0,0,6,0"/>
      <TextBlock Name="Count" FontSize="17" FontWeight="SemiBold"/>
     </DockPanel>
     <StackPanel DockPanel.Dock="Bottom">
      <TextBlock Text="Выбери клип, чтобы настроить переход к следующему." TextWrapping="Wrap" Margin="4,10,0,14" Foreground="#ABB3C3"/>
      <TextBlock Text="Формат кадра" FontWeight="SemiBold" Margin="4,0,0,8"/>
      <UniformGrid Rows="1">
       <Button Name="Auto" Content="Авто" Margin="2" Padding="0,8" ToolTip="По первому клипу"/>
       <Button Name="Wide" Content="16:9" Margin="2" Padding="0,8"/>
       <Button Name="Tall" Content="9:16" Margin="2" Padding="0,8"/>
       <Button Name="Square" Content="1:1" Margin="2" Padding="0,8"/>
      </UniformGrid>
      <Button Name="Sound" Margin="2,12,2,2"/>
     </StackPanel>
     <ListBox Name="List" Background="Transparent" BorderThickness="0" Foreground="White" ScrollViewer.HorizontalScrollBarVisibility="Disabled">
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
  <Border Grid.Row="2" Background="#191D25" Padding="20,0">
   <DockPanel VerticalAlignment="Center">
    <Button Name="Save" DockPanel.Dock="Right" Content="Сохранить MP4" Background="#77E8CE" Foreground="#102726" FontWeight="SemiBold"/>
    <Button Name="Reveal" DockPanel.Dock="Right" Content="Показать файл" Margin="0,0,10,0" Visibility="Collapsed"/>
    <StackPanel VerticalAlignment="Center" Margin="0,0,20,0">
     <TextBlock Name="Status" Foreground="#C5CEDC"/>
     <ProgressBar Name="Progress" Height="4" Visibility="Collapsed" Margin="0,8,0,0" Background="#303744" Foreground="#77E8CE" BorderThickness="0"/>
    </StackPanel>
   </DockPanel>
  </Border>
 </Grid>
</Window>
"@
$window=[Windows.Markup.XamlReader]::Parse($xaml)
$ui=@{}
foreach ($m in [regex]::Matches($xaml,' Name="(\w+)"')) {
    $key=$m.Groups[1].Value
    $ui[$key]=$window.FindName($key)
}
if ($Sources.Count -lt 2) { throw 'Выбери хотя бы два видео' }
$styles=[ordered]@{
    fade='Смешивание'; fadeblack='Через чёрный'; fadewhite='Через белый'; dissolve='Растворение'
    wipeleft='Шторка'; smoothleft='Сдвиг'; circleopen='Круг'; radial='По кругу'
    zoomin='Наезд'; hblur='Размытие'; pixelize='Пиксели'; cut='Без перехода'
}
$clips=@(foreach ($path in ($Sources | Sort-Object)) {
    if ([IO.Path]::GetExtension($path).TrimStart('.') -notin $videoExt) { throw 'Выбери только видеофайлы' }
    $json=(& $FFprobe -v error -show_entries 'format=duration:stream=index,codec_type,width,height,duration,color_transfer,sample_aspect_ratio,start_time:stream_disposition=attached_pic:stream_side_data=rotation' -of json $path 2>$null) -join ''
    $meta=$json | ConvertFrom-Json
    $v=$meta.streams | Where-Object { $_.codec_type -eq 'video' -and !$_.disposition.attached_pic } | Select-Object -First 1
    if (!$v -or !$v.width -or !$v.height) { throw ('Нет видеопотока или изображения' + ' — ' + $path) }
    if ($v.color_transfer -in 'smpte2084','arib-std-b67') { throw ('Сначала преобразуй HDR в SDR' + ' — ' + $path) }
    $audio=$meta.streams | Where-Object { $_.codec_type -eq 'audio' } | Select-Object -First 1
    $delay=0
    if ($audio.start_time -match '^-?[0-9.]+$' -and $v.start_time -match '^-?[0-9.]+$') {
        $delay=[long][math]::Round(48000*([double]$audio.start_time-[double]$v.start_time))
    }
    $seconds=if ($v.duration -match '^[0-9.]+$') { [double]$v.duration } else { Get-Duration $path }
    $frames=[long][math]::Round($seconds*30)
    if ($frames -lt 1) { throw ('Не удалось определить длину видео' + ' — ' + $path) }
    $w=[double]$v.width
    $h=[double]$v.height
    if ($v.sample_aspect_ratio -match '^([1-9]\d*):([1-9]\d*)$') { $w *= [double]$Matches[1]/[double]$Matches[2] }
    if (@($v.side_data_list | Where-Object { [int]$_.rotation % 180 }).Count) { $w,$h=$h,$w }
    @{File=$path; Video=$v.index; Audio=[bool]$audio; Delay=$delay; Frames=$frames
      Width=[int](2*[math]::Max(1.0,[math]::Round($w/2))); Height=[int](2*[math]::Max(1.0,[math]::Round($h/2)))
      Style='fade'; Wanted=24; Overlap=0}
})
$hasSound=[bool]($clips | Where-Object { $_.Audio })
$edit=@{Mode='Auto'; Sound=$hasSound; Index=0; Sync=$false; Playing=$false; Saving=$false; Proc=$null
    Due=$null; Cache=[Collections.Generic.List[object]]::new(); Clock=[Diagnostics.Stopwatch]::new()}
$ui.Count.Text='Клипы' + "   $($clips.Count)"
$ui.Sound.IsEnabled=$hasSound
function Format-Length([long]$frames) {
    $time=[TimeSpan]::FromSeconds($frames/30.0)
    return '{0:00}:{1:00}:{2:00}.{3:00}' -f [math]::Floor($time.TotalHours),$time.Minutes,$time.Seconds,[math]::Floor($time.Milliseconds/10)
}
function Update-Plan {
    $edit.Width,$edit.Height=switch ($edit.Mode) {
        'Wide' { 1920,1080 }
        'Tall' { 1080,1920 }
        'Square' { 1080,1080 }
        default { $clips[0].Width,$clips[0].Height }
    }
    $edit.Total=0L
    for ($i=0; $i -lt $clips.Count; $i++) {
        $clip=$clips[$i]
        $clip.Overlap=0
        if ($i -lt $clips.Count-1 -and $clip.Style -ne 'cut') {
            # Reserve at least half of each clip for the other edge.
            $limit=[math]::Floor([math]::Min($clip.Frames,$clips[$i+1].Frames)/2)
            $clip.Overlap=[int][math]::Min([double]$clip.Wanted,$limit)
        }
        $edit.Total+=$clip.Frames-$clip.Overlap
    }
    $ui.Summary.Text="$($edit.Width) × $($edit.Height)   /   30 fps   /   $(Format-Length $edit.Total)"
}
function Get-MontageArgs([bool]$preview) {
    $rows=$clips
    $w,$h=$edit.Width,$edit.Height
    $sound=$edit.Sound -and !$preview
    if ($preview) {
        $rows=@($clips[$edit.Index],$clips[$edit.Index+1])
        $scale=[math]::Min(480.0/$w,270.0/$h)
        $w=[int](2*[math]::Max(1.0,[math]::Round($w*$scale/2)))
        $h=[int](2*[math]::Max(1.0,[math]::Round($h*$scale/2)))
        $edit.W=$w
        $edit.H=$h
    }
    $options=@('-xerror','-filter_complex_threads','4')
    $filters=@()
    $total=0L
    for ($i=0; $i -lt $rows.Count; $i++) {
        $clip=$rows[$i]
        $n=$clip.Frames
        if ($preview) {
            $n=[math]::Min([long]$n,[long](24+$rows[0].Overlap))
            if (!$i -and $clip.Frames -gt $n) { $options+=@('-ss',(Format-Num (($clip.Frames-$n)/30.0))) }
        }
        $options+=@('-threads','2','-i',$clip.File)
        $fit="scale=$($w):$($h):force_original_aspect_ratio=decrease:force_divisible_by=2:reset_sar=1,pad=$($w):$($h):(ow-iw)/2:(oh-ih)/2,setsar=1"
        $filters+="[$($i):$($clip.Video)]setpts=PTS-STARTPTS,fps=30,$fit,format=yuv444p,tpad=stop_mode=clone:stop=-1,trim=end_frame=$n,settb=1/30,setpts=N[v$i]"
        if ($sound) {
            $samples=$n*1600
            $track='anullsrc=r=48000:cl=stereo'
            if ($clip.Audio) {
                $track="[$($i):a:0]aresample=48000,aformat=sample_fmts=fltp:channel_layouts=stereo,asetpts=N/SR/TB"
                if ($clip.Delay -gt 0) { $track+=",adelay=$($clip.Delay)S:all=1" }
                if ($clip.Delay -lt 0) { $track+=",atrim=start_sample=$(-$clip.Delay)" }
                $track+=',apad'
            }
            $filters+="$track,atrim=end_sample=$samples,aformat=sample_fmts=fltp,asetpts=N/SR/TB[a$i]"
        }
        if (!$i) { $total=$n; $video='v0'; $audio='a0'; continue }
        $prev=$rows[$i-1]
        $over=$prev.Overlap
        $total-=$over
        if ($over) {
            $join="xfade=transition=$($prev.Style):duration=$(Format-Num ($over/30.0)):offset=$(Format-Num ($total/30.0))"
            $mix="acrossfade=ns=$($over*1600):c1=qsin:c2=qsin"
        } else {
            $join='concat=n=2:v=1:a=0'
            $mix='concat=n=2:v=0:a=1'
        }
        $filters+="[$video][v$i]$join,settb=1/30,setpts=N,fps=30[j$i]"
        if ($sound) { $filters+="[$audio][a$i]$mix,asetpts=N/SR/TB[m$i]" }
        $video="j$i"
        $audio="m$i"
        $total+=$n
    }
    $options+=@('-filter_complex',($filters -join ';'),'-map',"[$video]")
    if ($preview) { return $options+@('-an','-pix_fmt','bgr0','-f','rawvideo','pipe:1') }
    if ($sound) { $options+=@('-map',"[$audio]",'-c:a','aac','-b:a','192k') }
    return $options+(Get-VideoArgs 18)+@('-movflags','+faststart','-n',$edit.Temp)
}
function Notice($text) {
    $ui.Status.ToolTip=$ui.Status.Text="$text"
}
function Stop-Render {
    $proc=$edit.Proc
    $edit.Proc=$null
    if ($proc) {
        try {
            if (!$proc.HasExited) { try { $proc.Kill() } catch { if (!$proc.HasExited) { throw } } }
            $proc.WaitForExit()
        } finally { $proc.Dispose() }
    }
    if ($edit.Stream) { $edit.Stream.Dispose(); $edit.Stream=$null; $edit.Read=$null }
    if ($edit.Temp -and $script:owned.ContainsKey($edit.Temp)) {
        [IO.File]::Delete($edit.Temp)
        $script:owned.Remove($edit.Temp)
    }
    $edit.Temp=$null
}
function Set-Saving($busy) {
    $edit.Saving=$busy
    $ui.Editor.IsEnabled=!$busy
    $ui.Save.Content=if ($busy) { 'Остановить' } else { 'Сохранить MP4' }
    $ui.Progress.Visibility=if ($busy) { 'Visible' } else { 'Collapsed' }
}
function Set-Playing($play) {
    $edit.Playing=$play
    $ui.Play.Content=if ($play) { 'Ⅱ' } else { '▶' }
    $edit.From=$ui.Time.Value
    $edit.Clock.Restart()
}
function Queue-Preview {
    Stop-Render
    Set-Playing $false
    $edit.Cache.Clear()
    $ui.Preview.Source=$null
    $ui.Play.IsEnabled=$ui.Time.IsEnabled=$false
    $ui.Hint.Text='Подготовка перехода…'
    $edit.Due=[DateTime]::Now.AddMilliseconds(180)
}
function Set-Accent($button,$active) {
    $button.Background=if ($active) { '#22564F' } else { '#2B303B' }
    $button.Foreground=if ($active) { '#8EF6DF' } else { '#F6F8FD' }
}
function Sync-Montage([int]$index) {
    $edit.Sync=$true
    try {
        Update-Plan
        $edit.Index=[math]::Min($index,($clips.Count-2))
        $clip=$clips[$edit.Index]
        $ui.Pair.Text="$($edit.Index+1)   →   $($edit.Index+2)"
        $ui.Title.Text='Переход'+'   '+$ui.Pair.Text
        $ui.Up.IsEnabled=$index -gt 0
        $ui.Down.IsEnabled=$index -lt $clips.Count-1
        $ui.Length.Value=$clip.Wanted/30.0
        $ui.Length.IsEnabled=$clip.Style -ne 'cut'
        $ui.Seconds.Text=(Format-Num ([math]::Round($clip.Overlap/30.0,2)))+' s'
        foreach ($b in $ui.Styles.Children) { Set-Accent $b ($b.Tag -eq $clip.Style) }
        foreach ($key in 'Auto','Wide','Tall','Square') { Set-Accent $ui[$key] ($edit.Mode -eq $key) }
        $ui.Sound.Content=if ($edit.Sound) { 'Звук включён' } else { 'Без звука' }
        Set-Accent $ui.Sound $edit.Sound
        $ui.List.Items.Clear()
        for ($i=0; $i -lt $clips.Count; $i++) {
            $row=$clips[$i]
            $panel=New-Object Windows.Controls.StackPanel
            $panel.ToolTip=$row.File
            $name=New-Object Windows.Controls.TextBlock
            $name.Text="$($i+1)   "+[IO.Path]::GetFileName($row.File)
            $name.Width=230
            $sub=New-Object Windows.Controls.TextBlock
            $sub.Foreground='#BDD5D8'
            $sub.FontSize=12
            $sub.Margin='0,4,0,0'
            $sub.Text=Format-Length $row.Frames
            if ($i -lt $clips.Count-1) {
                $label=if ($row.Overlap) { $styles[$row.Style] } else { $styles.cut }
                $sub.Text+="   →   $label"
            }
            [void]$panel.Children.Add($name)
            [void]$panel.Children.Add($sub)
            [void]$ui.List.Items.Add($panel)
        }
        $ui.List.SelectedIndex=$index
        $ui.List.ScrollIntoView($ui.List.SelectedItem)
        if ($clip.Style -ne 'cut' -and $clip.Overlap -lt $clip.Wanted) { Notice 'Переход сокращён по длине соседних клипов' }
        else { Notice 'Оригиналы сохранятся. Предпросмотр показывает только выбранный стык.' }
        Queue-Preview
    } finally { $edit.Sync=$false }
}
function Move-Clip($delta) {
    $i=$ui.List.SelectedIndex
    $j=$i+$delta
    if ($j -lt 0 -or $j -ge $clips.Count) {return}
    $clips[$i],$clips[$j]=$clips[$j],$clips[$i]
    Sync-Montage $j
}
function Start-Transition {
    $edit.Due=$null
    $options=Get-MontageArgs $true
    $edit.Proc=Start-EncoderProcess $options -RawPreview
    $edit.Err=$edit.Proc.StandardError.ReadToEndAsync()
    # At most 24 frames on either side plus a 3 s transition.
    $edit.Stream=[IO.MemoryStream]::new()
    $edit.Read=$edit.Proc.StandardOutput.BaseStream.CopyToAsync($edit.Stream)
}
function Read-Transition {
    $proc=$edit.Proc
    if (!$edit.Read.IsCompleted -or !$proc.HasExited) { return }
    $edit.Read.GetAwaiter().GetResult() | Out-Null
    $size=$edit.W*$edit.H*4
    $length=$edit.Stream.Length
    if ($proc.ExitCode -or !$length -or $length%$size) { throw ('Не удалось получить кадр'+' '+$edit.Err.Result) }
    $bytes=New-Object byte[] $size
    $edit.Stream.Position=0
    while ($edit.Stream.Read($bytes,0,$size) -eq $size) {
        $bmp=[Windows.Media.Imaging.BitmapSource]::Create($edit.W,$edit.H,96,96,[Windows.Media.PixelFormats]::Bgr32,$null,$bytes,($edit.W*4))
        $bmp.Freeze()
        $edit.Cache.Add($bmp)
    }
    Stop-Render
    $ui.Time.Maximum=$edit.Cache.Count-1
    $ui.Time.Value=0
    $ui.Play.IsEnabled=$ui.Time.IsEnabled=$true
    $ui.Preview.Source=$edit.Cache[0]
    $ui.Hint.Text=''
    Set-Playing $true
}
function Save-Montage {
    $edit.Due=$null
    Stop-Render
    Set-Playing $false
    $ui.Reveal.Visibility='Collapsed'
    $ui.Progress.Value=0
    $dir=Get-OutDir ([IO.Path]::GetDirectoryName($clips[0].File))
    $name=[IO.Path]::GetFileNameWithoutExtension($clips[0].File)+' (montage)'
    $edit.Temp=New-Output (Get-FreePath $dir $name 'mp4')
    Set-Saving $true
    Notice 'Сохранение…'
    $edit.Proc=Start-EncoderProcess (Get-MontageArgs $false)
    $edit.Err=$edit.Proc.StandardError.ReadToEndAsync()
    $edit.Line=$edit.Proc.StandardOutput.ReadLineAsync()
}
function Read-Montage {
    while ($edit.Line -and $edit.Line.IsCompleted) {
        $line=$edit.Line.Result
        if ($null -eq $line) { $edit.Line=$null; break }
        if ($line -match '^out_time_us=(\d+)') { $ui.Progress.Value=3000.0*[double]$Matches[1]/1000000/$edit.Total }
        $edit.Line=$edit.Proc.StandardOutput.ReadLineAsync()
    }
    if (!$edit.Proc.HasExited) { return }
    if ($edit.Proc.ExitCode -or !(Test-Output $edit.Temp 'V:0')) { throw ('Ошибка обработки видео'+' '+$edit.Err.Result) }
    if ($edit.Sound -and !(Test-Output $edit.Temp 'a:0')) { throw 'В файле нет звука' }
    $length=Get-Duration $edit.Temp
    if ([math]::Abs($length-$edit.Total/30.0) -gt 0.1) { throw 'Длительность монтажа не совпадает с расчётом' }
    Publish-Output $edit.Temp
    Stop-Render
    Set-Saving $false
    if (!$edit.Cache.Count) { Queue-Preview }
    Notice ('Сохранено'+"   $script:lastOutput")
    $ui.Reveal.Visibility='Visible'
}
function Reset-Montage($message) {
    Stop-Render
    if ($edit.Saving) {
        Set-Saving $false
        if (!$edit.Cache.Count) { Queue-Preview }
    } else { $ui.Hint.Text='Не удалось получить кадр' }
    Notice $message
}
foreach ($key in $styles.Keys) {
    $b=New-Object Windows.Controls.Button
    $b.Tag=$key
    $b.Content=$styles[$key]
    $b.Padding='2,4'
    $b.Margin='2'
    $b.FontSize=13
    $b.Add_Click({ $clips[$edit.Index].Style=$this.Tag; Sync-Montage $ui.List.SelectedIndex })
    [void]$ui.Styles.Children.Add($b)
}
foreach ($key in 'Auto','Wide','Tall','Square') {
    $ui[$key].Add_Click({ $edit.Mode=$this.Name; Sync-Montage $ui.List.SelectedIndex })
}
$ui.All.Add_Click({
    $chosen=$clips[$edit.Index]
    foreach ($row in $clips) { $row.Style=$chosen.Style; $row.Wanted=$chosen.Wanted }
    Sync-Montage $ui.List.SelectedIndex
})
$ui.Up.Add_Click({ Move-Clip -1 })
$ui.Down.Add_Click({ Move-Clip 1 })
$ui.Sound.Add_Click({
    $edit.Sound=!$edit.Sound
    $ui.Sound.Content=if ($edit.Sound) { 'Звук включён' } else { 'Без звука' }
    Set-Accent $ui.Sound $edit.Sound
})
$ui.List.Add_SelectionChanged({ if (!$edit.Sync -and $ui.List.SelectedIndex -ge 0) { Sync-Montage $ui.List.SelectedIndex } })
$ui.Length.Add_ValueChanged({
    if (!$edit.Sync) {
        $clips[$edit.Index].Wanted=[int]($ui.Length.Value*30)
        Sync-Montage $ui.List.SelectedIndex
    }
})
$ui.Play.Add_Click({
    if (!$edit.Playing -and $ui.Time.Value -eq $ui.Time.Maximum) { $ui.Time.Value=0 }
    Set-Playing (!$edit.Playing)
})
$ui.Time.Add_ValueChanged({
    if (!$edit.Sync -and $edit.Cache.Count) {
        Set-Playing $false
        $ui.Preview.Source=$edit.Cache[[int]$ui.Time.Value]
    }
})
$ui.Save.Add_Click({
    try {
        if ($edit.Saving) { Reset-Montage 'Сохранение отменено' }
        else { Save-Montage }
    } catch { Reset-Montage $_.Exception.Message }
})
$ui.Reveal.Add_Click({ Start-Process explorer.exe -ArgumentList ('/select,"'+$script:lastOutput+'"') })
$window.Add_Closing({
    if ($edit.Saving -and [Windows.MessageBox]::Show($window,'Остановить сохранение и закрыть окно?','FFmpeg','YesNo','Question') -ne 'Yes') { $_.Cancel=$true }
})
$timer=New-Object Windows.Threading.DispatcherTimer
$timer.Interval=[TimeSpan]::FromMilliseconds(16)
$timer.Add_Tick({
    try {
        if ($edit.Saving) { Read-Montage; return }
        if ($edit.Due -and [DateTime]::Now -ge $edit.Due) { Start-Transition }
        if ($edit.Proc) { Read-Transition }
        if ($edit.Playing) {
            $pos=[int][math]::Min([double]($edit.Cache.Count-1),($edit.From+$edit.Clock.Elapsed.TotalSeconds*30))
            $edit.Sync=$true
            $ui.Time.Value=$pos
            $edit.Sync=$false
            $ui.Preview.Source=$edit.Cache[$pos]
            if ($pos -eq $edit.Cache.Count-1) { Set-Playing $false }
        }
    } catch { Reset-Montage $_.Exception.Message }
})
try {
    Sync-Montage 0
    $timer.Start()
    [void]$window.ShowDialog()
} finally {
    $timer.Stop()
    Stop-Render
}
