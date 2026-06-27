Add-Type -AssemblyName PresentationFramework
Add-Type -AssemblyName System.Windows.Forms

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Definition

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Permissions Manager" Height="650" Width="450"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        WindowStartupLocation="CenterScreen">
    <Window.Resources>
        <Style TargetType="Button">
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="FontFamily" Value="Segoe UI Semibold"/>
            <Setter Property="Height" Value="42"/>
            <Setter Property="Margin" Value="0,8,0,0"/>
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
                <RowDefinition Height="60"/>
            </Grid.RowDefinitions>
            
            <Border Grid.Row="0" Background="#0C0C0E" CornerRadius="15,15,0,0" Name="TitleBar" Cursor="Hand">
                <Grid>
                    <StackPanel Orientation="Horizontal" Margin="20,0,0,0">
                        <TextBlock Text="&#xE72E;" FontFamily="Segoe MDL2 Assets" Foreground="#0A84FF" FontSize="20" VerticalAlignment="Center" Margin="0,0,10,0"/>
                        <TextBlock Text="WRITE PROTECTION" Foreground="White" FontFamily="Segoe UI" FontWeight="Bold" FontSize="18" VerticalAlignment="Center"/>
                        <TextBlock Text=" &amp; PERMS" Foreground="#0A84FF" FontFamily="Segoe UI" FontWeight="Light" FontSize="18" VerticalAlignment="Center"/>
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
            
            <StackPanel Grid.Row="1" Margin="30,10,30,0">
                <TextBlock Text="SELECT DRIVE OR FOLDER" Foreground="#8E8E93" FontFamily="Segoe UI Semibold" FontSize="11" Margin="5,0,0,8"/>
                <ComboBox Name="CmbDrives" Background="#1C1C1E" Foreground="Black" Height="35"/>
                <Button Name="BtnBrowse" Content="Browse Folder" Background="#38383A" Margin="0,5,0,0" />
                <TextBlock Name="TxtPathDisplay" Text="No target selected." Foreground="Gray" FontSize="11" HorizontalAlignment="Center" Margin="0,5,0,0"/>
                
                <Separator Background="#2C2C2E" Margin="0,15,0,10"/>
                
                <TextBlock Text="WRITE PROTECTION REMOVAL" Foreground="#32D74B" FontFamily="Segoe UI Semibold" FontSize="11" Margin="5,0,0,8"/>
                <Button Name="BtnDiskpartFix" Content="Clear Drive 'Read-Only' (Diskpart)" Background="#0A84FF"/>
                <Button Name="BtnRegistryFix" Content="Global Registry Write-Protect Fix" Background="#38383A"/>
                
                <Separator Background="#2C2C2E" Margin="0,15,0,10"/>
                
                <TextBlock Text="PERMISSIONS &amp; ATTRIBUTES" Foreground="#8E8E93" FontFamily="Segoe UI Semibold" FontSize="11" Margin="5,0,0,8"/>
                <Button Name="BtnUnlock" Content="Unlock &amp; Grant Full Access" Background="#38383A" />
                <Button Name="BtnTakeOwn" Content="Take Full Ownership" Background="#38383A" />
                <Grid Margin="0,5,0,0">
                    <Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="10"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
                    <Button Name="BtnReadOnly" Grid.Column="0" Content="Set Read-Only" Background="#38383A" Margin="0"/>
                    <Button Name="BtnRemoveReadOnly" Grid.Column="2" Content="Remove Read-Only" Background="#32D74B" Margin="0"/>
                </Grid>
            </StackPanel>
            
            <Border Grid.Row="2" Background="#1C1C1E" CornerRadius="0,0,15,15">
                <TextBlock Name="LblStatus" Text="Status: Ready." Foreground="#0A84FF" FontFamily="Segoe UI" FontSize="12" VerticalAlignment="Center" Margin="20,0,0,0"/>
            </Border>
        </Grid>
    </Border>
</Window>
"@

$reader = (New-Object System.Xml.XmlNodeReader $xaml)
try {
    $window = [Windows.Markup.XamlReader]::Load($reader)
} catch {
    [System.Windows.MessageBox]::Show("Permissions UI Error: $($_.Exception.Message)")
    exit
}

$TitleBar = $window.FindName("TitleBar")
$BtnClose = $window.FindName("BtnClose")
$CmbDrives = $window.FindName("CmbDrives")
$BtnBrowse = $window.FindName("BtnBrowse")
$TxtPathDisplay = $window.FindName("TxtPathDisplay")
$BtnUnlock = $window.FindName("BtnUnlock")
$BtnTakeOwn = $window.FindName("BtnTakeOwn")
$BtnReadOnly = $window.FindName("BtnReadOnly")
$BtnRemoveReadOnly = $window.FindName("BtnRemoveReadOnly")
$BtnDiskpartFix = $window.FindName("BtnDiskpartFix")
$BtnRegistryFix = $window.FindName("BtnRegistryFix")
$LblStatus = $window.FindName("LblStatus")

$brushConv = New-Object System.Windows.Media.BrushConverter
$global:targetPath = ""

$TitleBar.Add_MouseLeftButtonDown({ $window.DragMove() })
$BtnClose.Add_Click({ $window.Close() })

function Update-Status($text, $colorHex) {
    $LblStatus.Text = $text
    $LblStatus.Foreground = $brushConv.ConvertFromString($colorHex)
    $window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::ContextIdle)
}

function Refresh-Drives {
    [void]$CmbDrives.Items.Clear()
    [void]$CmbDrives.Items.Add("-- Select a Drive --")
    Get-Volume | Where-Object { $_.DriveLetter } | ForEach-Object {
        $label = if ($_.FileSystemLabel) { $_.FileSystemLabel } else { "Local Disk" }
        [void]$CmbDrives.Items.Add("$($_.DriveLetter): ($label)")
    }
    $CmbDrives.SelectedIndex = 0
}
Refresh-Drives

$CmbDrives.Add_SelectionChanged({
    if ($CmbDrives.SelectedIndex -gt 0) {
        $val = $CmbDrives.SelectedItem.ToString()
        $global:targetPath = $val.Substring(0, 2) + "\"
        $TxtPathDisplay.Text = "Target: $global:targetPath"
        Update-Status "Drive Selected: $global:targetPath" "#0A84FF"
    }
})

$BtnBrowse.Add_Click({
    $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
    if ($dialog.ShowDialog() -eq [System.Windows.Forms.DialogResult]::OK) {
        $global:targetPath = $dialog.SelectedPath
        $TxtPathDisplay.Text = "Target: $global:targetPath"
        $CmbDrives.SelectedIndex = 0
        Update-Status "Folder Selected." "#0A84FF"
    }
})

$BtnRegistryFix.Add_Click({
    Update-Status "Applying Registry Fix..." "#FFD60A"
    $regPath = "HKLM:\SYSTEM\CurrentControlSet\Control\StorageDevicePolicies"
    if (-not (Test-Path $regPath)) { New-Item -Path $regPath -Force | Out-Null }
    Set-ItemProperty -Path $regPath -Name "WriteProtect" -Value 0 -Force
    Update-Status "Registry Fix Applied!" "#32D74B"
    [System.Windows.MessageBox]::Show("Registry Fix Applied.", "Success")
})

$BtnDiskpartFix.Add_Click({
    if ([string]::IsNullOrEmpty($global:targetPath)) { return }
    $driveLetter = $global:targetPath.Substring(0, 1)
    $disk = Get-Partition -DriveLetter $driveLetter | Get-Disk
    if (-not $disk) { return }
    $diskNum = $disk.Number
    $dpScript = "$env:TEMP\dp_fix.txt"
    "select disk $diskNum", "attributes disk clear readonly" | Out-File $dpScript -Encoding ASCII
    Start-Process -FilePath "diskpart.exe" -ArgumentList "/s `"$dpScript`"" -Wait -NoNewWindow
    Update-Status "Disk $diskNum Cleaned!" "#32D74B"
    [System.Windows.MessageBox]::Show("Diskpart Success.", "Success")
})

$BtnUnlock.Add_Click({
    if ([string]::IsNullOrEmpty($global:targetPath)) { return }
    Update-Status "Unlocking..." "#FFD60A"
    Start-Process -FilePath "icacls.exe" -ArgumentList "`"$global:targetPath`" /grant Everyone:(F) /T /C /Q" -Wait -NoNewWindow
    Update-Status "Unlocked!" "#32D74B"
})

$BtnTakeOwn.Add_Click({
    if ([string]::IsNullOrEmpty($global:targetPath)) { return }
    Update-Status "Taking Ownership..." "#FFD60A"
    Start-Process -FilePath "takeown.exe" -ArgumentList "/f `"$global:targetPath`" /R /D Y" -Wait -NoNewWindow
    Update-Status "Ownership Taken!" "#32D74B"
})

$BtnRemoveReadOnly.Add_Click({
    if ([string]::IsNullOrEmpty($global:targetPath)) { return }
    Update-Status "Removing Read-Only..." "#FFD60A"
    Start-Process -FilePath "attrib.exe" -ArgumentList "-R `"$global:targetPath`" /S /D" -Wait -NoNewWindow
    Update-Status "Attributes Removed!" "#32D74B"
})

$window.ShowDialog() | Out-Null
