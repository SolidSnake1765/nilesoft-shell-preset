# Invoked by ffmpeg-run.ps1 in a dedicated Windows PowerShell STA process.
[CmdletBinding(PositionalBinding=$false)]
param([Parameter(Mandatory=$true)][string]$SourceFile)
$ErrorActionPreference = 'Stop'
$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
 Title="FFmpeg   /   Галерея эффектов" Width="1190" Height="780" MinWidth="870" MinHeight="570"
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
  <Grid.RowDefinitions><RowDefinition Height="72"/><RowDefinition/><RowDefinition Height="78"/></Grid.RowDefinitions>
  <Border Background="#191D25" BorderBrush="#303540" BorderThickness="0,0,0,1" Padding="24,0">
   <DockPanel>
    <Border DockPanel.Dock="Left" Background="#77E8CE" CornerRadius="10" Width="38" Height="38">
     <Path Stroke="#122A28" StrokeThickness="2.2" StrokeStartLineCap="Round" StrokeEndLineCap="Round" HorizontalAlignment="Center" VerticalAlignment="Center" Data="M0,4 H5 M11,4 H20 M0,15 H10 M16,15 H20 M8,1 A3,3 0 1 1 7.99,1 M13,12 A3,3 0 1 1 12.99,12"/>
    </Border>
    <TextBlock DockPanel.Dock="Left" Text="Галерея эффектов" Margin="13,0,24,0" FontSize="21" FontWeight="SemiBold"/>
    <TextBlock Name="OutputType" DockPanel.Dock="Right" FontWeight="SemiBold" Foreground="#84E6D1" Margin="15,0,0,0"/>
    <TextBlock Name="FileName" Foreground="#B4BCC9" TextAlignment="Right" TextTrimming="CharacterEllipsis"/>
   </DockPanel>
  </Border>
  <Grid Grid.Row="1">
   <Grid.ColumnDefinitions><ColumnDefinition/><ColumnDefinition Width="384"/></Grid.ColumnDefinitions>
   <Grid Margin="24,16,24,16">
    <Grid.RowDefinitions><RowDefinition Height="48"/><RowDefinition/><RowDefinition Height="Auto"/><RowDefinition Height="66"/></Grid.RowDefinitions>
    <DockPanel Margin="0,0,0,12">
     <Button DockPanel.Dock="Right" Name="Compare" ToolTip="Перетащи разделитель. Удерживай пробел для просмотра оригинала">
      <StackPanel Orientation="Horizontal"><Path Stroke="#C4EFE7" StrokeThickness="1.5" Data="M0,2 H5 M9,2 H14 V14 H9 M5,14 H0 V2 M7,0 V16" Margin="0,0,9,0"/><TextBlock Text="Сравнить"/></StackPanel>
     </Button>
     <TextBlock Name="Profile" FontWeight="SemiBold" FontSize="18" Margin="0,0,8,0"/>
    </DockPanel>
    <Border Grid.Row="1" Background="#080A0F" BorderBrush="#313641" BorderThickness="1" CornerRadius="10" Padding="2">
     <Grid Name="Stage" Background="Transparent" ClipToBounds="True">
      <Image Name="Before" RenderOptions.BitmapScalingMode="HighQuality"/>
      <Grid Name="EffectLayer" IsHitTestVisible="False">
       <Image Name="After" RenderOptions.BitmapScalingMode="HighQuality"/>
      </Grid>
      <Canvas Name="Divider" Visibility="Collapsed" IsHitTestVisible="False">
       <Rectangle Name="Rule" Width="2" Fill="#F6FFFF"/>
       <Border Name="Grip" Width="36" Height="36" Background="#F4FFFD" CornerRadius="18">
        <Path HorizontalAlignment="Center" VerticalAlignment="Center" Stroke="#122124" StrokeThickness="2" Data="M6,0 L1,5 L6,10 M12,0 L17,5 L12,10"/>
       </Border>
      </Canvas>
      <Border Name="LeftTag" HorizontalAlignment="Left" VerticalAlignment="Top" Background="#CB141820" CornerRadius="5" Margin="12" Padding="10,5" Visibility="Collapsed" IsHitTestVisible="False"><TextBlock Text="Оригинал" FontSize="12"/></Border>
      <Border Name="RightTag" HorizontalAlignment="Right" VerticalAlignment="Top" Background="#CB141820" CornerRadius="5" Margin="12" Padding="10,5" Visibility="Collapsed" IsHitTestVisible="False"><TextBlock Text="Эффект" FontSize="12"/></Border>
      <TextBlock Name="Loading" Background="#CD141820" Padding="12,7" HorizontalAlignment="Center" Text="Подготовка кадра…" Foreground="#C0C9D7" TextWrapping="Wrap" Margin="30"/>
     </Grid>
    </Border>
    <StackPanel Grid.Row="2" Name="Motion" Visibility="Collapsed" Margin="0,10,0,0" IsEnabled="False">
     <DockPanel Height="30">
      <Button Name="Play" Content="▶" Width="42" Padding="0" Background="#77E8CE" Foreground="#102824" ToolTip="Пуск или пауза"/>
      <Button Name="Loop" Content="↻" Width="34" Padding="0" FontSize="19" Margin="6,0" Background="#216354" ToolTip="Повторять фрагмент"/>
      <ComboBox Name="Quality" DockPanel.Dock="Right" Width="85" SelectedIndex="0" Padding="6,4" ToolTip="Размер предпросмотра">
       <ComboBoxItem Content="480 px"/><ComboBoxItem Content="720 px"/><ComboBoxItem Content="960 px"/>
      </ComboBox>
      <ComboBox Name="Length" DockPanel.Dock="Right" Width="62" SelectedIndex="1" Margin="0,0,6,0" Padding="6,4" ToolTip="Длина фрагмента">
       <ComboBoxItem Content="3 s"/><ComboBoxItem Content="5 s"/><ComboBoxItem Content="10 s"/>
      </ComboBox>
      <TextBlock Name="Clock" FontFamily="Consolas" Foreground="#98EBD9" FontSize="13" Margin="5,0" TextAlignment="Center"/>
     </DockPanel>
     <DockPanel Height="29" Margin="0,4,0,0">
      <TextBlock Text="Начало" FontSize="12" Foreground="#B4BCC9" Margin="0,0,9,0"/>
      <Slider Name="Seek" VerticalAlignment="Center" IsMoveToPointEnabled="True" ToolTip="Выбери начало фрагмента"/>
     </DockPanel>
     <ProgressBar Name="Position" Height="3" BorderThickness="0" Background="#343C48" Foreground="#77E8CE" Maximum="1"/>
    </StackPanel>
    <Grid Grid.Row="3" Margin="0,12,0,0">
     <Grid.ColumnDefinitions><ColumnDefinition Width="Auto"/><ColumnDefinition/><ColumnDefinition Width="60"/><ColumnDefinition Width="38"/></Grid.ColumnDefinitions>
     <TextBlock Text="Интенсивность" FontWeight="SemiBold"/>
     <Slider Grid.Column="1" Name="Strength" Minimum="0" Maximum="100" Value="100" TickFrequency="1" IsSnapToTickEnabled="True" IsMoveToPointEnabled="True" VerticalAlignment="Center" Margin="16,0,0,0" Cursor="Hand">
      <Slider.Template><ControlTemplate TargetType="Slider">
       <Grid Height="28" Background="Transparent">
        <Border Background="#383F4E" Height="5" CornerRadius="3"/>
        <Track Name="PART_Track">
         <Track.DecreaseRepeatButton><RepeatButton Command="Slider.DecreaseLarge"><RepeatButton.Template><ControlTemplate><Border Height="5" CornerRadius="3" Background="#77E8CE"/></ControlTemplate></RepeatButton.Template></RepeatButton></Track.DecreaseRepeatButton>
         <Track.Thumb><Thumb Width="18" Height="18"><Thumb.Template><ControlTemplate><Ellipse Fill="#77E8CE" Stroke="#16262A" StrokeThickness="2"/></ControlTemplate></Thumb.Template></Thumb></Track.Thumb>
         <Track.IncreaseRepeatButton><RepeatButton Command="Slider.IncreaseLarge" Opacity="0"/></Track.IncreaseRepeatButton>
        </Track>
       </Grid>
      </ControlTemplate></Slider.Template>
     </Slider>
     <TextBlock Grid.Column="2" Name="Percent" Foreground="#82EAD3" FontWeight="SemiBold" HorizontalAlignment="Center"/>
     <Button Grid.Column="3" Name="Reset" Content="↺" FontSize="19" Padding="0" Height="32" ToolTip="Вернуть 100%"/>
    </Grid>
   </Grid>
   <Border Grid.Column="1" Background="#191D25" BorderBrush="#303540" BorderThickness="1,0,0,0" Padding="16,16,8,0">
    <DockPanel>
     <DockPanel DockPanel.Dock="Top" Margin="2,2,12,12">
      <TextBlock DockPanel.Dock="Right" Name="Count" Foreground="#AEB7C7" FontSize="13"/>
      <TextBlock Text="Коллекция" FontWeight="SemiBold" FontSize="18"/>
     </DockPanel>
     <WrapPanel DockPanel.Dock="Top" Name="Tabs" Margin="0,0,0,9"/>
     <ScrollViewer Name="Scroll" HorizontalScrollBarVisibility="Disabled" VerticalScrollBarVisibility="Visible" CanContentScroll="False">
      <WrapPanel Name="Tiles" ItemWidth="169"/>
     </ScrollViewer>
    </DockPanel>
   </Border>
  </Grid>
  <Border Grid.Row="2" Background="#191D25" BorderBrush="#303540" BorderThickness="0,1,0,0" Padding="24,0">
   <DockPanel>
    <Button Name="Save" DockPanel.Dock="Right" Background="#77E8CE" Foreground="#102824" FontWeight="SemiBold" Content="Сохранить копию" Height="41" Padding="22,0" IsEnabled="False"/>
    <Button Name="Cancel" DockPanel.Dock="Right" Content="Закрыть" Height="41" Margin="0,0,10,0"/>
    <Button Name="Reveal" DockPanel.Dock="Right" Content="Показать файл" Height="41" Margin="0,0,10,0" Visibility="Collapsed"/>
    <StackPanel VerticalAlignment="Center" Margin="0,0,18,0">
     <TextBlock Name="Status" Text="Оригинал останется без изменений" Foreground="#C6CEDC"/>
     <TextBlock Name="Hint" TextWrapping="Wrap" Text="Удерживай пробел для просмотра оригинала" Foreground="#99A5B9" FontSize="12" Margin="0,4,0,0"/>
     <ProgressBar Name="Progress" Height="4" Minimum="0" Maximum="100" Visibility="Collapsed" Margin="0,8,0,0" BorderThickness="0" Background="#394251" Foreground="#77E8CE"/>
    </StackPanel>
   </DockPanel>
  </Border>
 </Grid>
</Window>
"@
$window = [Windows.Markup.XamlReader]::Parse($xaml)
$ui = @{}
foreach ($match in [regex]::Matches($xaml,' Name="(\w+)"')) { $ui[$match.Groups[1].Value] = $window.FindName($match.Groups[1].Value) }
$bounds = [Windows.SystemParameters]::WorkArea
$window.Width = [math]::Min($window.Width,$bounds.Width)
$window.Height = [math]::Min($window.Height,$bounds.Height)
if ($bounds.Width -lt 900 -or $bounds.Height -lt 590) { $window.WindowState = 'Maximized' }

$ext = [IO.Path]::GetExtension($SourceFile).TrimStart('.').ToLowerInvariant()
$isVideo = $videoExt -contains $ext
$ui.FileName.Text = [IO.Path]::GetFileName($SourceFile)
$ui.FileName.ToolTip = $SourceFile
$ui.OutputType.Text = if ($isVideo) { 'MP4' } else { 'PNG' }
$ui.Strength.Value = if ($cfg.FxStrength -in @('25','50','75')) { [int]$cfg.FxStrength } else { 100 }
$ui.Percent.Text = "$($ui.Strength.Value)%"
$catalog = [ordered]@{}
$groups = [ordered]@{'*'='Все'}
foreach ($line in [IO.File]::ReadLines((Join-Path $PSScriptRoot 'ffmpeg.nss'))) {
    if ($line -notmatch '^\s*// FX\|([a-z0-9]+)\|([^|]+)\|(.+)$') { continue }
    $code,$group,$label = $Matches[1],$Matches[2].Trim([char]39),$Matches[3].Trim([char]39)
    $flash = $code -in @('t4x1','t4x2','t8x2','t16x2')
    if ($flash -and !$isVideo) { continue }
    $groups[$group] = $group
    $catalog[$code] = @{Name=$label; Group=$group; Flash=$flash; Id=$code; Bitmap=$null; Error=''}
}
if (!$catalog.Count) { throw 'Не удалось прочитать список эффектов' }
$g = @{
    Id=''; Group='*'; Split=0.5; Compare=$false; Holding=$false; Ready=$false; Started=$false
    Active=@{}; Todo=New-Object Collections.ArrayList; Done=0; Bad=0; Export=$null
    Last=''; Duration=0.0; Frame=$null; Current=''; Failed=''
    Path=(Join-Path $env:TEMP ('NSS-Gallery-' + [guid]::NewGuid().ToString('N')))
}
$timer = New-Object Windows.Threading.DispatcherTimer
$timer.Interval = [TimeSpan]::FromMilliseconds(55)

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

function Set-Notice($text,[bool]$errorState=$false) {
    $ui.Status.Text = $text
    $ui.Status.ToolTip = $text
    $ui.Status.Foreground = if ($errorState) { '#FFAA98' } else { '#C6CEDC' }
}

function Sync-Preview {
    $stage = $ui.Stage
    $width = $stage.ActualWidth
    $height = $stage.ActualHeight
    $x = [math]::Round($width * $g.Split)
    $split = $g.Compare -and !$g.Holding -and $ui.After.Source
    $ui.After.Opacity = if ($g.Holding) { 0.0 } else { $ui.Strength.Value/100.0 }
    $ui.EffectLayer.Clip = if ($split) {
        [Windows.Media.RectangleGeometry]::new([Windows.Rect]::new($x,0,($width-$x),$height))
    } else { $null }
    $stage.Cursor = if ($split) { 'SizeWE' } else { 'Arrow' }
    $ui.Compare.IsEnabled = [bool]$ui.After.Source
    $ui.Compare.Background = if ($g.Compare) { '#216354' } else { '#2B303B' }
    $ui.Divider.Visibility = $ui.RightTag.Visibility = if ($split) { 'Visible' } else { 'Collapsed' }
    $ui.LeftTag.Visibility = if ($split -or $g.Holding) { 'Visible' } else { 'Collapsed' }
    $ui.Rule.Height = $height
    [Windows.Controls.Canvas]::SetLeft($ui.Rule,$x-1)
    [Windows.Controls.Canvas]::SetLeft($ui.Grip,$x-18)
    [Windows.Controls.Canvas]::SetTop($ui.Grip,$height/2-18)
    $ui.Percent.Text = "$([int]$ui.Strength.Value)%"
    $ui.Motion.IsEnabled = $ui.Save.IsEnabled = [bool]($g.Ready -and $g.Current -eq $g.Id -and !$g.Export)
}

# Cache paired JPEGs per window. Both halves share timestamps and WPF
# blends the effect over the original without re-encoding on slider changes.
$m = @{
    Cache=New-Object Collections.ArrayList
    Watch=New-Object Diagnostics.Stopwatch
    Clip=$null; Index=0; Loop=$true; Due=$null; Playing=$false
    Fps=24; Base=$null; Effect=$null
}
$playback = New-Object Windows.Threading.DispatcherTimer
$playback.Interval = [TimeSpan]::FromMilliseconds(16)

function Update-Clock {
    $time = $ui.Seek.Value + $m.Index/$m.Fps
    $ui.Clock.Text = '{0:hh\:mm\:ss\.f} / {1:hh\:mm\:ss}' -f [TimeSpan]::FromSeconds($time),[TimeSpan]::FromSeconds($g.Duration)
    $ui.Position.Value = if ($m.Clip) { ($m.Index+1)/$m.Clip.Files.Count } else { 0 }
}
function Pause-Motion {
    $playback.Stop()
    $m.Watch.Reset()
    $m.Playing=$false
    $ui.Play.Content='▶'
}
function Reset-Motion {
    Pause-Motion
    $m.Due=$null
    if ($g.Active.motion) {
        $folder=$g.Active.motion.Folder
        Stop-Task 'motion'
        if ($folder) { [IO.Directory]::Delete($folder,$true) }
    }
    if ($m.Base) {
        $ui.Before.Source=$m.Base
        $ui.After.Source=$m.Effect
        $m.Base=$m.Effect=$null
    }
    $m.Clip=$null
    $m.Index=0
    $ui.Loading.Visibility='Collapsed'
    Update-Clock
}
function Show-Pair([int]$index) {
    $pair = Read-Frame $m.Clip.Files[$index]
    $w=[int]($pair.PixelWidth/2)
    $h=$pair.PixelHeight
    $ui.Before.Source=[Windows.Media.Imaging.CroppedBitmap]::new($pair,[Windows.Int32Rect]::new(0,0,$w,$h))
    $ui.After.Source=[Windows.Media.Imaging.CroppedBitmap]::new($pair,[Windows.Int32Rect]::new($w,0,$w,$h))
    $m.Index=$index
    Update-Clock
}
function Play-Clip {
    if ($m.Index -ge $m.Clip.Files.Count-1) { Show-Pair 0 }
    if ($m.Clip.Files.Count -le 1) { return }
    $m.First=$m.Index
    $m.Playing=$true
    $ui.Play.Content='Ⅱ'
    $m.Watch.Restart()
    $playback.Start()
}
function Use-Clip($clip,$play) {
    if (!$m.Base) { $m.Base=$ui.Before.Source; $m.Effect=$ui.After.Source }
    $m.Clip=$clip
    $ui.Loading.Visibility='Collapsed'
    Pause-Motion
    Show-Pair 0
    Sync-Preview
    if ($play) { Play-Clip }
}
function Start-Motion([bool]$play) {
    Reset-Motion
    $limit=@(480,720,960)[$ui.Quality.SelectedIndex]
    $length=@(3,5,10)[$ui.Length.SelectedIndex]
    $start=Format-Num $ui.Seek.Value
    $token="$($g.Id)-$start-$length-$limit"
    foreach ($clip in @($m.Cache)) {
        if ($clip.Token -eq $token) {
            $m.Cache.Remove($clip)
            [void]$m.Cache.Add($clip)
            Use-Clip $clip $play
            return
        }
    }
    $factor=[math]::Min(1.0,$limit/[math]::Max($g.Frame.width,$g.Frame.height))
    $w=[int](2*[math]::Max(1.0,[math]::Round($factor*$g.Frame.width/2)))
    $h=[int](2*[math]::Max(1.0,[math]::Round($factor*$g.Frame.height/2)))
    $plan=Get-EffectJob @{} $SourceFile $ext $g.Id @{width=$w;height=$h} 100
    $graph="scale=$($w):$($h):flags=area,setsar=1,split[original][processed];[original]$($plan.Base)[left];[processed]$($plan.Graph),format=gbrp[right];[left][right]hstack=inputs=2"
    $count=1
    if ($play) {
        $count=$length*$m.Fps
        $graph+=",fps=$($m.Fps):round=up"
    }
    $folder=Join-Path $g.Path ([guid]::NewGuid().ToString('N'))
    [void][IO.Directory]::CreateDirectory($folder)
    $pattern=Join-Path ($folder.Replace('%','%%')) '%04d.jpg'
    $options=@('-ss',$start,'-t',"$length",'-i',$SourceFile,'-map',"0:$($g.Main)",'-an','-vf',$graph,'-frames:v',"$count",'-q:v','3','-threads','2','-f','image2')
    Start-Task 'motion' $token $pattern $options
    $g.Active.motion.Folder=$folder
    $g.Active.motion.Play=$play
    $ui.Loading.Text='Подготовка фрагмента…'
    $ui.Loading.Visibility='Visible'
    $ui.Play.Content='■'
    $timer.Start()
}
function Finish-Motion($task) {
    $clip=$null
    $g.Active.Remove('motion')
    try {
        $files=[IO.Directory]::GetFiles($task.Folder,'*.jpg')
        [array]::Sort($files)
        if ($task.Proc.ExitCode -or !$files.Count) { throw ('Не удалось получить кадр' + ' ' + $task.Error.Result) }
        $clip=@{Token=$task.Id;Files=$files;Folder=$task.Folder}
        Use-Clip $clip $task.Play
        if ($task.Play) {
            [void]$m.Cache.Add($clip)
            while ($m.Cache.Count -gt 3) {
                [IO.Directory]::Delete($m.Cache[0].Folder,$true)
                $m.Cache.RemoveAt(0)
            }
        } else {
            $m.Clip=$null
            [IO.Directory]::Delete($task.Folder,$true)
            Update-Clock
        }
    } catch {
        if (!$task.Play -or !$m.Cache.Contains($clip)) {
            if ([IO.Directory]::Exists($task.Folder)) { [IO.Directory]::Delete($task.Folder,$true) }
        }
        throw
    } finally { $task.Proc.Dispose() }
}
function Motion-Error($message) {
    Reset-Motion
    Sync-Preview
    Set-Notice $message $true
}
$playback.Add_Tick({
    try {
        $index=$m.First+[math]::Floor($m.Watch.Elapsed.TotalSeconds*$m.Fps)
        if ($index -ge $m.Clip.Files.Count) {
            if (!$m.Loop) {
                Show-Pair ($m.Clip.Files.Count-1)
                Pause-Motion
                return
            }
            $index=$index%$m.Clip.Files.Count
        }
        if ($index -ne $m.Index) { Show-Pair $index }
    } catch { Motion-Error $_.Exception.Message }
})
$ui.Play.Add_Click({
    try {
        if ($g.Active.motion) { Reset-Motion; Sync-Preview }
        elseif ($m.Playing) { Pause-Motion }
        elseif ($m.Clip) { Play-Clip }
        else { Start-Motion $true }
    } catch { Motion-Error $_.Exception.Message }
})
$ui.Loop.Add_Click({
    $m.Loop=!$m.Loop
    $ui.Loop.Background=if ($m.Loop) { '#216354' } else { '#2B303B' }
})
function Change-Motion {
    if (!$g.Ready -or $g.Export) { return }
    $resume=$m.Playing -or $g.Active.motion.Play -or ($m.Resume -and $null -ne $m.Due)
    Reset-Motion
    $m.Resume=$resume
    $m.Due=[DateTime]::UtcNow.AddMilliseconds(240)
    $timer.Start()
}
$ui.Seek.Add_ValueChanged({ Change-Motion })
$ui.Length.Add_SelectionChanged({ Change-Motion })
$ui.Quality.Add_SelectionChanged({ Change-Motion })

function Set-Profile($id) {
    if ($g.Export -or !$catalog.Contains($id) -or ($id -eq $g.Id -and $g.Current -eq $id)) { return }
    if ($g.Id -and $isVideo) {
        Reset-Motion
        if ($ui.Seek.Value -ne $g.SampleTime) {
            $m.Resume=$false
            $m.Due=[DateTime]::UtcNow
        }
    }
    if ($g.Id) {
        $catalog[$g.Id].Button.BorderBrush = 'Transparent'
        $catalog[$g.Id].Button.Background = '#252B35'
    }
    if ($g.Ready) { $timer.Start() }
    $g.Id = $id
    $entry = $catalog[$id]
    $entry.Button.BorderBrush = '#77E8CE'
    $entry.Button.Background = '#20453F'
    $ui.Profile.Text = $entry.Name
    $ui.Profile.ToolTip = $entry.Name
    if ($entry.Flash) { $ui.Profile.Text = '⚠  ' + $entry.Name }
    $ui.Hint.Text = if ($entry.Flash) { 'Быстрое мерцание — избегай при светочувствительности' } else { 'Удерживай пробел для просмотра оригинала' }
    $ui.Hint.ToolTip = $ui.Hint.Text
    $ui.Hint.Foreground = if ($entry.Flash) { '#FFBA76' } else { '#99A5B9' }
    $ui.After.Source = $null
    $g.Current = ''
    $g.Failed = ''
    $ui.Loading.Visibility = 'Visible'
    $ui.Loading.Text = 'Подготовка кадра…'
    Set-Notice 'Оригинал останется без изменений'
    Sync-Preview
}

function Show-Group($key) {
    $g.Group = $key
    foreach ($b in $ui.Tabs.Children) {
        $b.Background = if ($b.Tag -eq $key) { '#235A50' } else { '#2B303B' }
        $b.Foreground = if ($b.Tag -eq $key) { '#9DF5DF' } else { '#D2D7E0' }
    }
    foreach ($entry in $catalog.Values) {
        $entry.Button.Visibility = if ($key -eq '*' -or $entry.Group -eq $key) { 'Visible' } else { 'Collapsed' }
    }
    $ui.Scroll.ScrollToTop()
    if ($g.Id -and $key -ne '*' -and $catalog[$g.Id].Group -ne $key) {
        foreach ($entry in $catalog.Values) { if ($entry.Group -eq $key) { Set-Profile $entry.Id; break } }
    }
}

foreach ($key in $groups.Keys) {
    $b = New-Object Windows.Controls.Button
    $b.Tag = $key
    $b.Content = $groups[$key]
    $b.ToolTip = $groups[$key]
    $b.Margin = '1,0,5,6'
    $b.Padding = '9,5'
    $b.FontSize = 12
    $b.Add_Click({ Show-Group $this.Tag })
    [void]$ui.Tabs.Children.Add($b)
}
foreach ($entry in $catalog.Values) {
    $b = New-Object Windows.Controls.Button
    $b.Tag = $entry.Id
    $b.ToolTip = if ($entry.Flash) { 'Быстрое мерцание — избегай при светочувствительности' } else { $entry.Name }
    $b.Width = 161
    $b.Padding = '4,4,4,7'
    $b.Margin = '1,1,6,8'
    $b.BorderThickness = '2'
    $b.BorderBrush = 'Transparent'
    $b.Background = '#252B35'
    $b.Add_Click({ Set-Profile $this.Tag })
    $card = New-Object Windows.Controls.StackPanel
    $box = New-Object Windows.Controls.Grid
    $box.Width = 149
    $box.Height = 84
    $box.Background = '#10141A'
    $box.ClipToBounds = $true
    $image = New-Object Windows.Controls.Image
    $image.Stretch = 'UniformToFill'
    [Windows.Media.RenderOptions]::SetBitmapScalingMode($image,'HighQuality')
    $wait = New-Object Windows.Controls.TextBlock
    $wait.HorizontalAlignment = 'Center'
    $wait.VerticalAlignment = 'Center'
    $wait.Foreground = '#AAB2BF'
    $wait.Text = '···'
    [void]$box.Children.Add($image)
    [void]$box.Children.Add($wait)
    $label = New-Object Windows.Controls.TextBlock
    $label.FontSize = 12
    $label.Margin = '3,6,3,0'
    $label.Width = 143
    $label.TextTrimming = 'CharacterEllipsis'
    $label.Text = $entry.Name
    [void]$card.Children.Add($box)
    [void]$card.Children.Add($label)
    $b.Content = $card
    $entry.Button = $b
    $entry.Image = $image
    $entry.Wait = $wait
    [void]$g.Todo.Add($entry.Id)
    [void]$ui.Tiles.Children.Add($b)
}
Show-Group '*'
Set-Profile 'pal'
$ui.Count.Text = "0 / $($catalog.Count)"

# Work is limited to two thumbnail encoders and a higher-priority selected image.
function Start-Task($key,$id,$path,$arguments) {
    $options = @('-n')
    if ($key -ne 'save') { $options += @('-filter_threads','2') }
    $proc = Start-EncoderProcess ($options + $arguments + @($path))
    $task = @{Proc=$proc; Id=$id; Path=$path; Error=$proc.StandardError.ReadToEndAsync(); Started=[DateTime]::UtcNow}
    if ($key -eq 'save') {
        $task.Line = $proc.StandardOutput.ReadLineAsync()
    } else { $task.Output = $proc.StandardOutput.ReadToEndAsync() }
    $g.Active[$key] = $task
}

function Stop-Task($key) {
    $task = $g.Active[$key]
    if (!$task) { return }
    try {
        if (!$task.Proc.HasExited) {
            try { $task.Proc.Kill() } catch [InvalidOperationException] { if (!$task.Proc.HasExited) { throw } }
        }
        $task.Proc.WaitForExit()
    } finally {
        $task.Proc.Dispose()
        $g.Active.Remove($key)
        if ([IO.File]::Exists($task.Path)) { [IO.File]::Delete($task.Path) }
    }
}

function Start-Sample {
    $mainIndex = Get-MainVideoIndex $SourceFile
    if ($null -eq $mainIndex) { throw 'Нет видеопотока или изображения' }
    $a = @()
    if ($isVideo) {
        $g.Duration = Get-OutputDuration $SourceFile
        $pos = [math]::Min(30.0,$g.Duration*0.3)
        $g.Main=$mainIndex
        $g.SampleTime=if ($pos -ge 1) { $pos } else { 0 }
        $ui.Motion.Visibility='Visible'
        $ui.Seek.Maximum=[math]::Max(0.0,$g.Duration-0.1)
        $ui.Seek.Value=$g.SampleTime
        Update-Clock
        if ($pos -ge 1) { $a += @('-ss',(Format-Num $pos)) }
    }
    $sar = 'if(gt(sar,0),sar,1)'
    $factor = "min(1,1440/max(iw*$sar,ih))"
    $a += @('-i',$SourceFile,'-map',"0:$mainIndex",'-vf',"scale='max(2,trunc(iw*$sar*$factor/2)*2)':'max(2,trunc(ih*$factor/2)*2)',setsar=1",'-an','-frames:v','1','-update','1','-pix_fmt','rgb24')
    Start-Task 'sample' '' (Join-Path $g.Path 'source.png') $a
}

function Start-Preview($key,$id) {
    $thumb = $key -like 'tile*'
    $frame = $g.Frame
    if ($thumb) {
        $factor = [math]::Min(1.0,420.0/[math]::Max($frame.width,$frame.height))
        $frame = @{width=2*[math]::Max(1.0,[math]::Round($factor*$frame.width/2));height=2*[math]::Max(1.0,[math]::Round($factor*$frame.height/2))}
    }
    $plan = Get-EffectJob @{} $SourceFile $ext $id $frame 100
    $filter = if ($key -eq 'base') { $plan.Base } else { $plan.Graph }
    if ($thumb) { $filter = "scale=$($frame.width):$($frame.height):flags=area," + $filter }
    $path = Join-Path $g.Path ($key + '-' + $id + '.png')
    Start-Task $key $id $path @('-i',(Join-Path $g.Path 'source.png'),'-vf',$filter,'-frames:v','1','-update','1','-pix_fmt','rgb24')
}

function Set-Busy($busy) {
    $window.Cursor = if ($busy) { 'AppStarting' } else { 'Arrow' }
    $ui.Cancel.Content = if ($busy) { 'Остановить' } else { 'Закрыть' }
    $ui.Progress.Visibility = if ($busy) { 'Visible' } else { 'Collapsed' }
    foreach ($part in 'Strength','Reset','Tiles','Tabs') { $ui[$part].IsEnabled = !$busy }
    Sync-Preview
}

function Start-Export {
    if ($isVideo) {
        Pause-Motion
        $m.Due=$null
        if ($g.Active.motion) { Reset-Motion }
    }
    $id = $g.Id
    $strength = [int]$ui.Strength.Value
    $job = Get-EffectJob @{InArgs=@()} $SourceFile $ext $id $null $strength
    $dir = Get-OutDir ([IO.Path]::GetDirectoryName($SourceFile))
    $name = [IO.Path]::GetFileNameWithoutExtension($SourceFile) + " (FX $id $strength%)"
    $final = Get-FreePath $dir $name $job.Ext
    $tmp = New-Output $final
    $a = @('-i',$SourceFile) + $job.Args
    if ($isVideo) { $a += @(Get-TrackNameArgs $SourceFile) }
    Start-Task 'save' $id $tmp $a
    $timer.Start()
    $g.Export = $tmp
    $ui.Progress.Value = 0
    $ui.Progress.IsIndeterminate = !$g.Duration
    $ui.Reveal.Visibility = 'Collapsed'
    Set-Busy $true
    Set-Notice 'Сохранение…'
}

function Stop-Export {
    if (!$g.Export) { return }
    Stop-Task 'save'
    $script:owned.Remove($g.Export)
    $g.Export = $null
    Set-Busy $false
    Set-Notice 'Сохранение отменено'
}

function Complete-Task($key,$task) {
    $id = $task.Id
    $path = $task.Path
    $g.Active.Remove($key)
    try {
        $message = $task.Error.Result
        if ($task.Proc.ExitCode -ne 0 -or ![IO.File]::Exists($path)) {
            if (!$message) { $message = 'Не удалось получить кадр' }
            throw $message
        }
        switch -Wildcard ($key) {
            'sample' {
                $bmp = Read-Frame $path
                $g.Frame = @{width=$bmp.PixelWidth; height=$bmp.PixelHeight}
                Start-Preview 'base' $g.Id
            }
            'base' {
                $ui.Before.Source = Read-Frame $path
                $g.Ready = $true
                Sync-Preview
            }
            'full' {
                if ($id -eq $g.Id) {
                    $ui.After.Source = Read-Frame $path
                    $g.Current = $id
                    $ui.Loading.Visibility = 'Collapsed'
                    Sync-Preview
                }
            }
            'tile*' {
                $entry = $catalog[$id]
                $entry.Bitmap = Read-Frame $path 160
                $entry.Image.Source = $entry.Bitmap
                $entry.Wait.Visibility = 'Collapsed'
            }
            'save' {
                $kind = if ($isVideo) { 'V:0' } else { '' }
                if (!(Test-Output $path $kind)) { throw 'Пустой результат обработки' }
                if ($isVideo -and @(Get-Streams $SourceFile 'a').Count -ne @(Get-Streams $path 'a').Count) { throw 'Не все звуковые дорожки сохранены' }
                $final = $script:owned[$path]
                Publish-Output $path
                $g.Last = $final
                $ui.Reveal.Visibility = 'Visible'
                Set-Notice ('Сохранено — ' + $final)
            }
        }
    } catch {
        $reason = $_.Exception.Message
        if ($key -like 'tile*') {
            $g.Bad++
            $catalog[$id].Wait.Text = '×'
            $catalog[$id].Button.ToolTip = $reason
        } elseif ($key -eq 'full') {
            $g.Failed = $id
            $ui.Loading.Text = 'Эффект недоступен'
            $ui.Loading.Visibility = 'Visible'
            Set-Notice $reason $true
        } elseif ($key -eq 'save') {
            Set-Notice $reason $true
        } else { throw }
    } finally {
        $task.Proc.Dispose()
        if ($key -eq 'save') {
            $g.Export = $null
            Set-Busy $false
        }
        if ($key -like 'tile*') {
            $g.Done++
            $ui.Count.Text = "$($g.Done) / $($catalog.Count)"
            if ($g.Bad) { $ui.Count.Text += "  ·  × $($g.Bad)" }
        }
        if ($key -ne 'sample' -and [IO.File]::Exists($path)) { [IO.File]::Delete($path) }
        if ($key -eq 'save') { $script:owned.Remove($path) }
    }
}

function Update-Gallery {
    foreach ($key in @($g.Active.Keys)) {
        $task = $g.Active[$key]
        if ($key -eq 'save') {
            while ($task.Line -and $task.Line.IsCompleted) {
                $line = $task.Line.Result
                if ($null -eq $line) { $task.Line = $null; break }
                if ($g.Duration -and $line -match '^out_time_us=(\d+)$') {
                    $ui.Progress.Value = [math]::Min(99.0, [double]$Matches[1]/10000/$g.Duration)
                }
                $task.Line = $task.Proc.StandardOutput.ReadLineAsync()
            }
        }
        if ($key -eq 'motion') {
            try {
                if ($task.Proc.HasExited) { Finish-Motion $task }
                elseif (([DateTime]::UtcNow - $task.Started).TotalSeconds -gt 120) { throw 'Не удалось получить кадр' }
            } catch { Motion-Error $_.Exception.Message }
            continue
        }
        if ($task.Proc.HasExited) { Complete-Task $key $task }
        elseif ($key -ne 'save' -and ([DateTime]::UtcNow - $task.Started).TotalSeconds -gt 45) {
            Stop-Task $key
            throw 'Не удалось получить кадр'
        }
    }
    if (!$g.Frame -or $g.Export) { return }
    if ($g.Active.full -and $g.Active.full.Id -ne $g.Id) { Stop-Task 'full' }
    if (!$g.Active.full -and $g.Current -ne $g.Id -and $g.Failed -ne $g.Id) {
        Start-Preview 'full' $g.Id
    }
    if ($m.Due -and $g.Ready -and $g.Current -eq $g.Id -and [DateTime]::UtcNow -ge $m.Due) {
        try { Start-Motion $m.Resume } catch { Motion-Error $_.Exception.Message }
    }
    foreach ($slot in 'tile1','tile2') {
        if (!$g.Todo.Count -or $g.Active[$slot]) { continue }
        $next = $g.Todo[0]
        foreach ($candidate in $g.Todo) {
            if ($candidate -eq $g.Id) { $next = $candidate; break }
            if ($catalog[$candidate].Button.Visibility -eq 'Visible') { $next = $candidate; break }
        }
        $g.Todo.Remove($next)
        Start-Preview $slot $next
    }
    if ($g.Ready -and $g.Current -eq $g.Id -and !$ui.Save.IsEnabled) { Sync-Preview }
    if ($g.Done -eq $catalog.Count -and !$g.Active.Count -and !$m.Due) { $timer.Stop() }
}

function Set-Divider($eventArgs) {
    $g.Split = [math]::Min(1.0,[math]::Max(0.0,$eventArgs.GetPosition($ui.Stage).X/$ui.Stage.ActualWidth))
    Sync-Preview
}
function Show-Failure($message) {
    Pause-Motion
    $timer.Stop()
    foreach ($key in @($g.Active.Keys)) { Stop-Task $key }
    $g.Export = $null
    Set-Busy $false
    $ui.Loading.Text = 'Не удалось получить кадр'
    $ui.Loading.Visibility = 'Visible'
    $g.Ready = $false
    $ui.Save.IsEnabled = $false
    $ui.Tabs.IsEnabled = $ui.Tiles.IsEnabled = $false
    Set-Notice $message $true
}
$ui.Strength.Add_ValueChanged({ Sync-Preview })
$ui.Reset.Add_Click({ $ui.Strength.Value = 100 })
$ui.Compare.Add_Click({ $g.Compare = !$g.Compare; $g.Split = 0.5; Sync-Preview })
$ui.Stage.Add_SizeChanged({ Sync-Preview })
$ui.Stage.Add_MouseLeftButtonDown({
    if ($g.Compare) { [void]$ui.Stage.CaptureMouse(); Set-Divider $_ }
})
$ui.Stage.Add_MouseMove({ if ($ui.Stage.IsMouseCaptured) { Set-Divider $_ } })
$ui.Stage.Add_MouseLeftButtonUp({ $ui.Stage.ReleaseMouseCapture() })
$ui.Save.Add_Click({ try { Start-Export } catch { Set-Notice $_.Exception.Message $true } })
$ui.Reveal.Add_Click({
    if ([IO.File]::Exists($g.Last)) { Start-Process explorer.exe -ArgumentList ('/select,"' + $g.Last + '"') }
})
$ui.Cancel.Add_Click({ if ($g.Export) { Stop-Export } else { $window.Close() } })
$window.Add_PreviewKeyDown({
    if ($_.Key -eq 'Space') { $_.Handled = $true; $g.Holding = $true; Sync-Preview }
    if ($g.Compare -and !$ui.Motion.IsKeyboardFocusWithin -and !$ui.Strength.IsKeyboardFocusWithin -and $_.Key -in @('Left','Right')) {
        $_.Handled = $true
        $step = if ($_.Key -eq 'Left') { -0.05 } else { 0.05 }
        $g.Split = [math]::Max(0.0,[math]::Min(1.0,$g.Split+$step))
        Sync-Preview
    }
    if ($_.Key -eq 'Escape' -and !$_.IsRepeat) {
        $_.Handled = $true
        if ($g.Export) { Stop-Export } else { $window.Close() }
    }
})
$window.Add_PreviewKeyUp({ if ($_.Key -eq 'Space') { $_.Handled = $true; $g.Holding = $false; Sync-Preview } })
$window.Add_Deactivated({ $g.Holding = $false; Sync-Preview })
$timer.Add_Tick({
    try { Update-Gallery } catch { Show-Failure $_.Exception.Message }
})
$window.Add_ContentRendered({
    if (!$g.Started) {
        $g.Started = $true
        try { Start-Sample; $timer.Start() } catch { Show-Failure $_.Exception.Message }
    }
})
$window.Add_Closing({
    if ($g.Export -and [Windows.MessageBox]::Show($window,'Остановить сохранение и закрыть окно?','FFmpeg','YesNo','Question') -ne 'Yes') {
        $_.Cancel = $true
    }
})
[void][IO.Directory]::CreateDirectory($g.Path)
try {
    [void]$window.ShowDialog()
} finally {
    Pause-Motion
    $timer.Stop()
    foreach ($key in @($g.Active.Keys)) { Stop-Task $key }
    foreach ($tmp in @($script:owned.Keys)) { if ([IO.File]::Exists($tmp)) { [IO.File]::Delete($tmp) } }
    if ([IO.Directory]::Exists($g.Path)) { [IO.Directory]::Delete($g.Path,$true) }
}
