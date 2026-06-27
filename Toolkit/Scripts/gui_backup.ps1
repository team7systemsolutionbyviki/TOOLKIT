Add-Type -AssemblyName PresentationFramework

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Definition
$backupDestBase = Join-Path (Split-Path -Parent $scriptPath) "Backups"

if (-not (Test-Path $backupDestBase)) { New-Item -ItemType Directory -Path $backupDestBase | Out-Null }

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Backup Manager" Height="550" Width="500"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        WindowStartupLocation="CenterScreen">
    <Window.Resources>
        <Style TargetType="Button">
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="FontFamily" Value="Segoe UI Semibold"/>
            <Setter Property="Height" Value="45"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}" CornerRadius="8">
                            <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
    </Window.Resources>
    
    <Border Background="#0C0C0E" CornerRadius="15" BorderBrush="#2C2C2E" BorderThickness="1">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="60"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="120"/>
            </Grid.RowDefinitions>
            
            <!-- Header -->
            <Border Grid.Row="0" Background="#0C0C0E" CornerRadius="15,15,0,0" Name="TitleBar" Cursor="Hand">
                <Grid>
                    <StackPanel Orientation="Horizontal" Margin="20,0,0,0">
                        <TextBlock Text="&#xE78C;" FontFamily="Segoe MDL2 Assets" Foreground="#0A84FF" FontSize="20" VerticalAlignment="Center" Margin="0,0,10,0"/>
                        <TextBlock Text="BACKUP" Foreground="White" FontFamily="Segoe UI" FontWeight="Bold" FontSize="18" VerticalAlignment="Center"/>
                        <TextBlock Text=" MANAGER" Foreground="#0A84FF" FontFamily="Segoe UI" FontWeight="Light" FontSize="18" VerticalAlignment="Center"/>
                    </StackPanel>
                    <Button Name="BtnClose" Content="&#xE711;" FontFamily="Segoe MDL2 Assets" Width="40" Height="30" Background="Transparent" Foreground="Gray" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,10,10,0">
                        <Button.Template>
                            <ControlTemplate TargetType="Button">
                                <Border Background="Transparent"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
                            </ControlTemplate>
                        </Button.Template>
                    </Button>
                </Grid>
            </Border>
            
            <!-- Dynamic Partitions List -->
            <ScrollViewer Grid.Row="1" Margin="20,10,20,10" VerticalScrollBarVisibility="Auto">
                <StackPanel Name="PartitionListPanel">
                    <TextBlock Text="S E L E C T   D R I V E S   T O   B A C K U P" Foreground="#8E8E93" FontFamily="Segoe UI Semibold" FontSize="11" Margin="5,0,0,15"/>
                </StackPanel>
            </ScrollViewer>
            
            <!-- Controls -->
            <Border Grid.Row="2" Background="#1C1C1E" CornerRadius="0,0,15,15">
                <Grid Margin="20">
                    <Grid.RowDefinitions>
                        <RowDefinition Height="Auto"/>
                        <RowDefinition Height="*"/>
                    </Grid.RowDefinitions>
                    
                    <Grid Grid.Row="0">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="10"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>
                        <Button Name="BtnAll" Grid.Column="0" Content="Select All" Background="#38383A"/>
                        <Button Name="BtnStart" Grid.Column="2" Content="Start Backup" Background="#0A84FF"/>
                    </Grid>
                    
                    <TextBlock Name="LblStatus" Grid.Row="1" Text="Status: Ready." Foreground="#0A84FF" FontFamily="Segoe UI" FontSize="12" VerticalAlignment="Bottom" Margin="0,15,0,0"/>
                </Grid>
            </Border>
        </Grid>
    </Border>
</Window>
"@

$reader = (New-Object System.Xml.XmlNodeReader $xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)

$TitleBar = $window.FindName("TitleBar")
$BtnClose = $window.FindName("BtnClose")
$PartitionListPanel = $window.FindName("PartitionListPanel")
$BtnAll = $window.FindName("BtnAll")
$BtnStart = $window.FindName("BtnStart")
$LblStatus = $window.FindName("LblStatus")

$brushConv = New-Object System.Windows.Media.BrushConverter

$TitleBar.Add_MouseLeftButtonDown({ $window.DragMove() })
$BtnClose.Add_Click({ $window.Close() })

$checkboxes = @()

function Create-DriveCheckbox($driveLetter, $label, $sizeGB, $freeGB) {
    $cb = New-Object System.Windows.Controls.CheckBox
    $cb.Content = "Disk ($driveLetter) - $label`nSize: $sizeGB GB | Free: $freeGB GB"
    $cb.Foreground = [System.Windows.Media.Brushes]::White
    $cb.FontSize = 13
    $cb.Margin = "5,0,0,15"
    $cb.Tag = "$driveLetter\"
    $PartitionListPanel.Children.Add($cb)
    return $cb
}

# Auto-discovery of local volumes
try {
    $volumes = Get-Volume | Where-Object { $_.DriveLetter -and $_.DriveType -match 'Fixed|Removable' }
    foreach ($vol in $volumes) {
        $size = [math]::Round($vol.Size / 1GB, 1)
        $free = [math]::Round($vol.SizeRemaining / 1GB, 1)
        $label = if ([string]::IsNullOrEmpty($vol.FileSystemLabel)) { "Local Disk" } else { $vol.FileSystemLabel }
        $checkboxes += Create-DriveCheckbox $vol.DriveLetter $label $size $free
    }
} catch {
    Update-Status "Error scanning drives." "#FF453A"
}

function Update-Status($text, $colorHex) {
    $LblStatus.Text = $text
    $LblStatus.Foreground = $brushConv.ConvertFromString($colorHex)
    $window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::ContextIdle)
}

$BtnAll.Add_Click({
    foreach ($cb in $checkboxes) { $cb.IsChecked = $true }
})

$BtnStart.Add_Click({
    $selectedDrives = $checkboxes | Where-Object { $_.IsChecked }
    if ($selectedDrives.Count -eq 0) {
        [System.Windows.MessageBox]::Show("Please select at least one drive to backup.", "No Selection")
        return
    }

    $BtnStart.IsEnabled = $false
    $BtnAll.IsEnabled = $false
    
    foreach ($cb in $selectedDrives) {
        $sourcePath = $cb.Tag
        $driveName = $sourcePath.Substring(0, 1)
        
        Update-Status "Status: Initializing backup for Drive $driveName..." "#FFD60A"
        
        $timestamp = Get-Date -Format "yyyyMMdd_HHmmss"
        $destPath = Join-Path $backupDestBase ("Drive_" + $driveName + "_Backup_" + $timestamp)
        
        if (-not (Test-Path $destPath)) { New-Item -ItemType Directory -Path $destPath | Out-Null }
        
        Update-Status "Status: Backing up $sourcePath to $driveName..." "#FFD60A"
        
        # Robocopy command
        Start-Process -FilePath "robocopy.exe" -ArgumentList "`"$sourcePath`" `"$destPath`" /E /Z /R:1 /W:1 /MT:16 /XD `"\`$RECYCLE.BIN`" `"System Volume Information`"" -Wait -NoNewWindow
    }

    Update-Status "Status: All backups complete!" "#32D74B"
    [System.Windows.MessageBox]::Show("All selected drive backups have been completed successfully.", "Success")
    
    $BtnStart.IsEnabled = $true
    $BtnAll.IsEnabled = $true
})

$window.ShowDialog() | Out-Null
