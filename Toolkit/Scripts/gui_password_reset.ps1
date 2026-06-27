Add-Type -AssemblyName PresentationFramework

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Definition
# Target drive detection
$systemDrive = "C:"
$drives = Get-PSDrive -PSProvider FileSystem
foreach ($d in $drives) {
    if (Test-Path "$($d.Name):\Windows\System32\utilman.exe") {
        $systemDrive = "$($d.Name):"
        break
    }
}

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Password Recovery" Height="580" Width="420"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        WindowStartupLocation="CenterScreen">
    <Window.Resources>
        <Style TargetType="Button">
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="FontFamily" Value="Segoe UI Semibold"/>
            <Setter Property="Height" Value="45"/>
            <Setter Property="Margin" Value="0,10,0,0"/>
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
        <Style TargetType="TextBox">
            <Setter Property="Background" Value="#1C1C1E"/>
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="BorderBrush" Value="#38383A"/>
            <Setter Property="Padding" Value="8"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
        </Style>
        <Style TargetType="ComboBox">
            <Setter Property="Background" Value="#1C1C1E"/>
            <Setter Property="Foreground" Value="Black"/>
            <Setter Property="Height" Value="40"/>
            <Setter Property="FontSize" Value="14"/>
        </Style>
    </Window.Resources>
    
    <Border Background="#0C0C0E" CornerRadius="15" BorderBrush="#2C2C2E" BorderThickness="1">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="60"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="60"/>
            </Grid.RowDefinitions>
            
            <!-- Header -->
            <Border Grid.Row="0" Background="#0C0C0E" CornerRadius="15,15,0,0" Name="TitleBar" Cursor="Hand">
                <Grid>
                    <StackPanel Orientation="Horizontal" Margin="20,0,0,0">
                        <TextBlock Text="&#xE8D7;" FontFamily="Segoe MDL2 Assets" Foreground="#BF5AF2" FontSize="20" VerticalAlignment="Center" Margin="0,0,10,0"/>
                        <TextBlock Text="PASSWORD" Foreground="White" FontFamily="Segoe UI" FontWeight="Bold" FontSize="18" VerticalAlignment="Center"/>
                        <TextBlock Text=" TOOLS" Foreground="#BF5AF2" FontFamily="Segoe UI" FontWeight="Light" FontSize="18" VerticalAlignment="Center"/>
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
            
            <!-- Main Content -->
            <StackPanel Grid.Row="1" Margin="30,10,30,0">
                
                <!-- SECTION 1: Direct Reset -->
                <TextBlock Text="DIRECT PASSWORD CHANGE" Foreground="#8E8E93" FontFamily="Segoe UI Semibold" FontSize="11" Margin="5,10,0,10"/>
                <Grid>
                    <Grid.ColumnDefinitions>
                        <ColumnDefinition Width="*"/>
                        <ColumnDefinition Width="10"/>
                        <ColumnDefinition Width="*"/>
                    </Grid.ColumnDefinitions>
                    <StackPanel Grid.Column="0">
                        <TextBlock Text="Select User" Foreground="Gray" FontSize="10" Margin="5,0,0,2"/>
                        <ComboBox Name="CmbUsers" />
                    </StackPanel>
                    <StackPanel Grid.Column="2">
                        <TextBlock Text="New Password" Foreground="Gray" FontSize="10" Margin="5,0,0,2"/>
                        <TextBox Name="TxtNewPass" Text="12345" />
                    </StackPanel>
                </Grid>
                <Button Name="BtnDirectReset" Content="Change Password Now" Background="#0A84FF" Margin="0,15,0,10"/>
                
                <Separator Background="#2C2C2E" Margin="0,15,0,15"/>
                
                <!-- SECTION 2: Utilman Hack -->
                <TextBlock Text="LOGIN SCREEN HACK (UTILMAN)" Foreground="#8E8E93" FontFamily="Segoe UI Semibold" FontSize="11" Margin="5,0,0,10"/>
                <Button Name="BtnEnable" Content="Enable Login Screen CMD" Background="#32D74B"/>
                <Button Name="BtnRestore" Content="Restore Original Utilman" Background="#38383A"/>
                
                <TextBlock Text="Use this if you are locked out of all accounts. Reboot after enabling." Foreground="#48484A" FontSize="10" TextWrapping="Wrap" TextAlignment="Center" Margin="0,15,0,0"/>
            </StackPanel>
            
            <!-- Footer -->
            <Border Grid.Row="2" Background="#1C1C1E" CornerRadius="0,0,15,15">
                <TextBlock Name="LblStatus" Text="Status: Ready." Foreground="#BF5AF2" FontFamily="Segoe UI" FontSize="12" VerticalAlignment="Center" Margin="20,0,0,0"/>
            </Border>
        </Grid>
    </Border>
</Window>
"@

$reader = (New-Object System.Xml.XmlNodeReader $xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)

$TitleBar = $window.FindName("TitleBar")
$BtnClose = $window.FindName("BtnClose")
$CmbUsers = $window.FindName("CmbUsers")
$TxtNewPass = $window.FindName("TxtNewPass")
$BtnDirectReset = $window.FindName("BtnDirectReset")
$BtnEnable = $window.FindName("BtnEnable")
$BtnRestore = $window.FindName("BtnRestore")
$LblStatus = $window.FindName("LblStatus")

$brushConv = New-Object System.Windows.Media.BrushConverter

$TitleBar.Add_MouseLeftButtonDown({ $window.DragMove() })
$BtnClose.Add_Click({ $window.Close() })

function Update-Status($text, $colorHex) {
    $LblStatus.Text = $text
    $LblStatus.Foreground = $brushConv.ConvertFromString($colorHex)
    $window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::ContextIdle)
}

# --- Load Users ---
try {
    $users = Get-LocalUser | Select-Object -ExpandProperty Name
    foreach ($u in $users) { [void]$CmbUsers.Items.Add($u) }
    if ($CmbUsers.Items.Count -gt 0) { $CmbUsers.SelectedIndex = 0 }
} catch {
    [void]$CmbUsers.Items.Add("Run as Admin to see users")
}

# --- Direct Reset Logic ---
$BtnDirectReset.Add_Click({
    $user = $CmbUsers.SelectedItem
    $pass = $TxtNewPass.Text.Trim()
    
    if ([string]::IsNullOrEmpty($user) -or $user -eq "Run as Admin to see users") {
        [System.Windows.MessageBox]::Show("Please select a valid user.", "Error")
        return
    }

    Update-Status "Resetting password for $user..." "#FFD60A"
    
    # Use net user command
    $process = Start-Process -FilePath "net.exe" -ArgumentList "user `"$user`" `"$pass`"" -Wait -PassThru -NoNewWindow
    
    if ($process.ExitCode -eq 0) {
        Update-Status "Password changed successfully!" "#32D74B"
        [System.Windows.MessageBox]::Show("Password for user '$user' has been changed successfully.", "Success")
    } else {
        Update-Status "Failed to change password." "#FF453A"
        [System.Windows.MessageBox]::Show("Failed to change password. Make sure you are running as Administrator.", "Access Denied")
    }
})

# --- Utilman Logic ---
$utilmanPath = "$systemDrive\Windows\System32\utilman.exe"
$utilmanBak = "$systemDrive\Windows\System32\utilman.exe.bak"
$cmdPath = "$systemDrive\Windows\System32\cmd.exe"

$BtnEnable.Add_Click({
    Update-Status "Applying Utilman Hack..." "#FFD60A"
    try {
        Start-Process -FilePath "takeown.exe" -ArgumentList "/f `"$utilmanPath`"" -Wait -NoNewWindow
        Start-Process -FilePath "icacls.exe" -ArgumentList "`"$utilmanPath`" /grant administrators:F" -Wait -NoNewWindow
        
        if (Test-Path $utilmanPath) {
            if (-not (Test-Path $utilmanBak)) {
                Move-Item -Path $utilmanPath -Destination $utilmanBak -Force
            } else {
                Remove-Item -Path $utilmanPath -Force
            }
        }
        Copy-Item -Path $cmdPath -Destination $utilmanPath -Force
        
        Update-Status "Hack Enabled!" "#32D74B"
        [System.Windows.MessageBox]::Show("Utilman hack enabled. Reboot and click Ease of Access for CMD.", "Success")
    } catch {
        Update-Status "Error applying hack." "#FF453A"
    }
})

$BtnRestore.Add_Click({
    Update-Status "Restoring..." "#FFD60A"
    try {
        if (Test-Path $utilmanBak) {
            Remove-Item -Path $utilmanPath -Force
            Move-Item -Path $utilmanBak -Destination $utilmanPath -Force
            Update-Status "Restored Successfully." "#32D74B"
            [System.Windows.MessageBox]::Show("Utilman restored.", "Success")
        } else {
            Update-Status "No backup found." "#FF453A"
        }
    } catch {
        Update-Status "Error during restore." "#FF453A"
    }
})

$window.ShowDialog() | Out-Null
