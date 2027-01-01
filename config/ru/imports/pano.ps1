# Invoked by ffmpeg-run.ps1 in a dedicated Windows PowerShell STA process.
[CmdletBinding(PositionalBinding=$false)]
param([Parameter(Mandatory=$true)][string]$SourceFile)
$ErrorActionPreference = 'Stop'
$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
 Title="FFmpeg   /   Панорамное видео" Width="1140" Height="760" MinWidth="940" MinHeight="625"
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
  <Grid.RowDefinitions><RowDefinition Height="62"/><RowDefinition/><RowDefinition Height="70"/></Grid.RowDefinitions>
  <DockPanel Background="#191D25">
   <TextBlock Text="360°" FontWeight="Bold" FontSize="24" Foreground="#77E8CE" Margin="22,0,14,0"/>
   <TextBlock Text="Панорамное видео" FontWeight="SemiBold" FontSize="19"/>
   <TextBlock Name="File" TextAlignment="Right" Foreground="#B6BFD1" Margin="20,0"/>
  </DockPanel>
  <Grid Grid.Row="1" Name="Controls" Margin="18,16">
   <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="310"/></Grid.ColumnDefinitions>
   <Grid Margin="0,0,16,0">
    <Grid.RowDefinitions><RowDefinition/><RowDefinition Height="42"/><RowDefinition Height="32"/></Grid.RowDefinitions>
    <Border Background="#080A0F" CornerRadius="10" Padding="4">
     <Image Name="Preview" Stretch="Uniform" Cursor="Hand"/>
    </Border>
    <DockPanel Grid.Row="1">
     <TextBlock Name="Time" Foreground="#77E8CE" Margin="0,0,14,0"/>
     <Slider Name="Seek" VerticalAlignment="Center" IsMoveToPointEnabled="True"/>
    </DockPanel>
    <TextBlock Grid.Row="2" Text="Тяни кадр мышью для поворота • Колесо меняет угол обзора" Foreground="#ABB6CA" FontSize="13"/>
   </Grid>
   <Border Grid.Column="1" Background="#1B202A" CornerRadius="10" Padding="18,12,10,12">
    <ScrollViewer VerticalScrollBarVisibility="Auto">
     <StackPanel Margin="0,0,8,0">
      <StackPanel.Resources><Style TargetType="ComboBox"><Setter Property="Padding" Value="8,5"/><Setter Property="Margin" Value="0,6,0,0"/></Style></StackPanel.Resources>
      <TextBlock Text="Исходная проекция" FontWeight="SemiBold" Foreground="#77E8CE"/>
      <ComboBox Name="Projection" SelectedIndex="0">
       <ComboBoxItem Content="360° · Equirectangular"/><ComboBoxItem Content="180° · Half equirectangular"/><ComboBoxItem Content="Cubemap 3 × 2"/><ComboBoxItem Content="EAC · YouTube 360°"/><ComboBoxItem Content="Dual fisheye"/>
      </ComboBox>
      <ComboBox Name="Eye" SelectedIndex="0">
       <ComboBoxItem Content="Моно"/><ComboBoxItem Content="SBS · Левый глаз"/><ComboBoxItem Content="SBS · Правый глаз"/><ComboBoxItem Content="TB · Верхний кадр"/><ComboBoxItem Content="TB · Нижний кадр"/>
      </ComboBox>
      <Border Height="1" Background="#374050" Margin="0,16,0,12"/>
      <DockPanel><Button Name="Reset" DockPanel.Dock="Right" Padding="10,4" Content="Сбросить"/><TextBlock Text="Ракурс" Foreground="#77E8CE" FontWeight="SemiBold"/></DockPanel>
      <ComboBox Name="View" SelectedIndex="0"><ComboBoxItem Content="Обычный объектив"/><ComboBoxItem Content="Маленькая планета"/><ComboBoxItem Content="Рыбий глаз"/></ComboBox>
     <DockPanel Margin="0,10,0,4"><TextBlock Name="YawLabel" Foreground="#77E8CE" DockPanel.Dock="Right"/><TextBlock Text="Поворот"/></DockPanel>
     <Slider Name="Yaw" Minimum="-180" Maximum="180" Value="0" IsSnapToTickEnabled="True" IsMoveToPointEnabled="True"/>
     <DockPanel Margin="0,10,0,4"><TextBlock Name="PitchLabel" Foreground="#77E8CE" DockPanel.Dock="Right"/><TextBlock Text="Наклон"/></DockPanel>
     <Slider Name="Pitch" Minimum="-90" Maximum="90" Value="0" IsSnapToTickEnabled="True" IsMoveToPointEnabled="True"/>
     <DockPanel Margin="0,10,0,4"><TextBlock Name="RollLabel" Foreground="#77E8CE" DockPanel.Dock="Right"/><TextBlock Text="Горизонт"/></DockPanel>
     <Slider Name="Roll" Minimum="-180" Maximum="180" Value="0" IsSnapToTickEnabled="True" IsMoveToPointEnabled="True"/>
     <DockPanel Margin="0,10,0,4"><TextBlock Name="ZoomLabel" Foreground="#77E8CE" DockPanel.Dock="Right"/><TextBlock Text="Угол обзора"/></DockPanel>
     <Slider Name="Zoom" Minimum="30" Maximum="145" Value="90" IsSnapToTickEnabled="True" IsMoveToPointEnabled="True"/>

      <TextBlock Text="Размер кадра" Foreground="#77E8CE" Margin="0,15,0,0" FontWeight="SemiBold"/>
      <ComboBox Name="Size" SelectedIndex="0"><ComboBoxItem Content="1920 × 1080     16:9"/><ComboBoxItem Content="1080 × 1920     9:16"/><ComboBoxItem Content="1080 × 1080     1:1"/><ComboBoxItem Content="1280 × 720       16:9"/><ComboBoxItem Content="3840 × 2160     16:9"/></ComboBox>
     </StackPanel>
    </ScrollViewer>
   </Border>
  </Grid>
  <DockPanel Grid.Row="2" Background="#191D25" LastChildFill="True">
   <Button Name="Save" DockPanel.Dock="Right" Content="Сохранить MP4" Margin="10,15,18,15" Background="#77E8CE" Foreground="#102626" FontWeight="SemiBold"/>
   <Button Name="Photo" DockPanel.Dock="Right" Content="Кадр PNG" Margin="0,15"/>
   <Button Name="Reveal" DockPanel.Dock="Right" Content="Показать файл" Margin="0,15,10,15" Visibility="Collapsed"/>
   <TextBlock Name="Status" Margin="20,0" Foreground="#C3CEE0"/>
  </DockPanel>
 </Grid>
</Window>
"@
$window = [Windows.Markup.XamlReader]::Parse($xaml)
$ui = @{}
foreach ($m in [regex]::Matches($xaml,' Name="(\w+)"')) {
    $key=$m.Groups[1].Value
    $ui[$key]=$window.FindName($key)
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

$main = Get-MainVideoIndex $SourceFile
if ($null -eq $main) { throw 'Нет видеопотока или изображения' }
$duration = Get-Duration $SourceFile
if ($duration -le 0) { throw 'Не удалось определить длину видео' }
$info = Get-HdrInfo $SourceFile $main
if ($info.Stream.color_transfer -in 'smpte2084','arib-std-b67' -or ($info.Side | Where-Object { $_.dv_profile -eq 5 })) {
    throw 'Сначала преобразуй HDR в SDR'
}
$audioCount = @(Get-Streams $SourceFile 'a').Count
$ui.File.Text = [IO.Path]::GetFileName($SourceFile)
$ui.File.ToolTip = $SourceFile
$ui.Seek.Maximum = [math]::Max(0.0, $duration-0.1)
$framePath = Join-Path $env:TEMP "nss-pano-$runId.png"
$c = @{ Saving=$false; Process=$null; Pending=$null; Drag=$null; Ready=$false }
$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(45)

function Get-PanoFilter($preview) {
    $projection = @('e','he','c3x2','eac','dfisheye')[$ui.Projection.SelectedIndex]
    $crop = @('','crop=iw/2:ih:0:0,','crop=iw/2:ih:iw/2:0,','crop=iw:ih/2:0:0,','crop=iw:ih/2:0:ih/2,')[$ui.Eye.SelectedIndex]
    $view = @('flat','sg','fisheye')[$ui.View.SelectedIndex]
    $i = $ui.Size.SelectedIndex
    $w = @(1920,1080,1080,1280,3840)[$i]
    $h = @(1080,1920,1080,720,2160)[$i]
    if ($preview) {
        $w = @(960,396,704,960,960)[$i]
        $h = @(540,704,704,540,540)[$i]
    }
    # Match the focal length on both axes for each projection.
    $hf = $ui.Zoom.Value
    $deg = 180 / [math]::PI
    $vf = switch ($view) {
        'flat' { 2*$deg*[math]::Atan([math]::Tan($hf/(2*$deg))*$h/$w) }
        'sg'   { 4*$deg*[math]::Atan([math]::Tan($hf/(4*$deg))*$h/$w) }
        'fisheye' { $hf*$h/$w }
    }
    $filter = $crop + "v360=input=$($projection):output=$($view):w=$($w):h=$h"
    $filter += ":yaw=$($ui.Yaw.Value):pitch=$($ui.Pitch.Value):roll=$($ui.Roll.Value):h_fov=$($hf):v_fov=$(Format-Num $vf)"
    return $filter + ',setsar=1,sidedata=mode=delete:type=SPHERICAL,sidedata=mode=delete:type=STEREO3D'
}
function Set-PanoStatus($message) {
    $ui.Status.Text=$message
    $ui.Status.ToolTip=$message
}
function Set-PanoBusy($busy) {
    $c.Saving = $busy
    $ui.Controls.IsEnabled = !$busy
    $ui.Photo.IsEnabled = !$busy -and $c.Ready
    $ui.Save.IsEnabled = $busy -or $c.Ready
    $ui.Save.Content = if ($busy) { 'Остановить' } else { 'Сохранить MP4' }
}
function Request-Frame {
    foreach ($k in 'Yaw','Pitch','Roll','Zoom') { $ui[$k+'Label'].Text = "$($ui[$k].Value)°" }
    $ui.Time.Text = '{0:hh\:mm\:ss\.f} / {1:hh\:mm\:ss\.f}' -f [TimeSpan]::FromSeconds($ui.Seek.Value),[TimeSpan]::FromSeconds($duration)
    if (!$c.Pending) { $c.Pending = [DateTime]::UtcNow.AddMilliseconds(100) }
    $c.Ready = $false
    Set-PanoBusy $false
    Set-PanoStatus 'Обновление кадра…'
}
function Start-PanoJob($ext) {
    $c.Ext=$ext
    $preview=$ext -eq 'preview'
    $options=@('-n')
    if ($ext -ne 'mp4') { $options+=@('-ss',(Format-Num $ui.Seek.Value)) }
    $options+=@('-i',$SourceFile,'-map',"0:$main",'-map_metadata','-1','-map_metadata:s:v:0','-1','-vf',(Get-PanoFilter $preview))
    if ($ext -eq 'mp4') {
        $options+=@('-map','0:a?','-fps_mode','passthrough') + (Get-VideoArgs 18) + (Get-KeepAudioArgs $SourceFile) + @(Get-TrackNameArgs $SourceFile)
    } else {
        $options+=@('-frames:v','1','-update','1')
    }
    if ($preview) {
        $dest=$framePath
    } else {
        $dir=Get-OutDir ([IO.Path]::GetDirectoryName($SourceFile))
        $name=[IO.Path]::GetFileNameWithoutExtension($SourceFile)+'_pano'
        $c.Temp=New-Output (Get-FreePath $dir $name $ext)
        $dest=$c.Temp
        $ui.Reveal.Visibility='Collapsed'
        Set-PanoBusy $true
        Set-PanoStatus 'Сохранение…'
    }
    $c.Process=Start-EncoderProcess ($options+@($dest))
    $c.Err=$c.Process.StandardError.ReadToEndAsync()
    $c.Line=$c.Process.StandardOutput.ReadLineAsync()
}
function Stop-Pano {
    Stop-Worker
    [IO.File]::Delete($framePath)
    Set-PanoBusy $false
}
function Read-PanoJob {
    while ($c.Line -and $c.Line.IsCompleted) {
        $line=$c.Line.Result
        if ($null -eq $line) { $c.Line=$null; break }
        if ($c.Ext -eq 'mp4' -and $line -match '^out_time_us=(\d+)') {
            Set-PanoStatus ('Сохранение…' + ' ' + [math]::Min(100.0,[math]::Round([double]$Matches[1]/10000/$duration)) + '%')
        }
        $c.Line=$c.Process.StandardOutput.ReadLineAsync()
    }
    if (!$c.Process.HasExited) { return }
    if ($c.Pending) {
        # Keep showing intermediate frames during continuous dragging.
        if ($c.Process.ExitCode -eq 0 -and [IO.File]::Exists($framePath)) {
            $ui.Preview.Source=Read-Frame $framePath
        }
        Stop-Pano
        return
    }
    if ($c.Process.ExitCode -ne 0) { throw ('Ошибка обработки видео' + ' ' + $c.Err.Result) }
    if ($c.Saving) {
        if (!(Test-Output $c.Temp 'V:0')) { throw 'Не удалось получить кадр' }
        if ($c.Ext -eq 'mp4' -and @(Get-Streams $c.Temp 'a').Count -ne $audioCount) { throw 'Не все звуковые дорожки сохранены' }
        Publish-Output $c.Temp
        Set-PanoStatus ('Сохранено' + '   ' + [IO.Path]::GetFileName($script:lastOutput))
        $ui.Reveal.Visibility='Visible'
    } else {
        if (![IO.File]::Exists($framePath)) { throw 'Не удалось получить кадр' }
        $ui.Preview.Source=Read-Frame $framePath
        $c.Ready=$true
        Set-PanoStatus 'MP4 сохранит выбранный ракурс на весь ролик'
    }
    Stop-Pano
}

function Reset-View {
    $ui.Yaw.Value=0
    $ui.Roll.Value=0
    $ui.Pitch.Value=0
    $ui.Zoom.Maximum=145
    $ui.Zoom.Value=90
    if ($ui.View.SelectedIndex -eq 1) {
        $ui.Pitch.Value=-90
        $ui.Zoom.Maximum=340
        $ui.Zoom.Value=280
    } elseif ($ui.View.SelectedIndex -eq 2) {
        $ui.Zoom.Maximum=180
        $ui.Zoom.Value=180
    }
    Request-Frame
}
function Fail-Pano($message) {
    Stop-Pano
    if (!$c.Ready) { $ui.Preview.Source=$null }
    Set-PanoStatus $message
}
foreach ($k in 'Projection','Eye','Size') { $ui[$k].Add_SelectionChanged({ Request-Frame }) }
foreach ($k in 'Yaw','Pitch','Roll','Zoom','Seek') { $ui[$k].Add_ValueChanged({ Request-Frame }) }
$ui.View.Add_SelectionChanged({ Reset-View })
$ui.Reset.Add_Click({ Reset-View })
$ui.Preview.Add_MouseLeftButtonDown({
    param($sender,$e)
    $c.Drag = @{ Origin=$e.GetPosition($sender); X=$ui.Yaw.Value; Y=$ui.Pitch.Value; Scale=$ui.Zoom.Value/$sender.ActualWidth }
    [void]$sender.CaptureMouse()
})
$ui.Preview.Add_MouseMove({
    param($sender,$e)
    if (!$c.Drag) { return }
    $p=$e.GetPosition($sender)
    $yaw=$c.Drag.X - ($p.X-$c.Drag.Origin.X)*$c.Drag.Scale
    $ui.Yaw.Value=[math]::Round((($yaw%360+540)%360)-180)
    $ui.Pitch.Value=[math]::Round($c.Drag.Y + ($p.Y-$c.Drag.Origin.Y)*$c.Drag.Scale)
})
$ui.Preview.Add_MouseLeftButtonUp({ $ui.Preview.ReleaseMouseCapture() })
$ui.Preview.Add_LostMouseCapture({ $c.Drag=$null })
$ui.Preview.Add_MouseWheel({ param($sender,$e) $ui.Zoom.Value-=5*[math]::Sign($e.Delta) })
$ui.Save.Add_Click({
    try {
        if ($c.Saving) { Stop-Pano; Set-PanoStatus 'Сохранение отменено' }
        elseif ($c.Ready) { Start-PanoJob 'mp4' }
    } catch { Fail-Pano $_.Exception.Message }
})
$ui.Photo.Add_Click({ try { Start-PanoJob 'png' } catch { Fail-Pano $_.Exception.Message } })
$ui.Reveal.Add_Click({ Start-Process explorer.exe -ArgumentList ('/select,"' + $script:lastOutput + '"') })
$timer.Add_Tick({
    try {
        if ($c.Process) { Read-PanoJob }
        if (!$c.Process -and $c.Pending -and [DateTime]::UtcNow -ge $c.Pending) {
            $c.Pending=$null
            Start-PanoJob 'preview'
        }
    } catch { Fail-Pano $_.Exception.Message }
})
$window.Add_Closing({
    param($sender,$e)
    if ($c.Saving -and [Windows.MessageBox]::Show($window,'Остановить сохранение и закрыть окно?','FFmpeg','YesNo') -ne 'Yes') {
        $e.Cancel=$true
    }
})
try {
    Request-Frame
    $timer.Start()
    [void]$window.ShowDialog()
} finally {
    $timer.Stop()
    Stop-Pano
}
