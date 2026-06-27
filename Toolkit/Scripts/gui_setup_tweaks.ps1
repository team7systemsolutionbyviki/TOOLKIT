Add-Type -AssemblyName PresentationFramework

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Definition

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Setup Tweaks" Height="480" Width="420"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        WindowStartupLocation="CenterScreen">
    <Window.Resources>
        <Style TargetType="Button">
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="FontFamily" Value="Segoe UI Semibold"/>
            <Setter Property="Height" Value="50"/>
            <Setter Property="Margin" Value="0,10,0,0"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}" CornerRadius="10">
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
                        <TextBlock Text="&#xE70F;" FontFamily="Segoe MDL2 Assets" Foreground="#32D74B" FontSize="20" VerticalAlignment="Center" Margin="0,0,10,0"/>
                        <TextBlock Text="WINDOWS SETUP" Foreground="White" FontFamily="Segoe UI" FontWeight="Bold" FontSize="18" VerticalAlignment="Center"/>
                        <TextBlock Text=" TWEAKS" Foreground="#32D74B" FontFamily="Segoe UI" FontWeight="Light" FontSize="18" VerticalAlignment="Center"/>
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
            
            <StackPanel Grid.Row="1" Margin="30,15,30,0">
                <TextBlock Text="USE DURING WINDOWS INSTALLATION" Foreground="#8E8E93" FontFamily="Segoe UI Semibold" FontSize="11" Margin="5,0,0,15"/>
                
                <Button Name="BtnBypassWin11" Content="Bypass Win11 Requirements (TPM/RAM)" Background="#0A84FF" ToolTip="Fixes 'This PC can't run Windows 11' error during setup."/>
                <Button Name="BtnBypassNRO" Content="Bypass Microsoft Account (OOBE)" Background="#38383A" ToolTip="Allows creating a local account without internet."/>
                <Button Name="BtnLegacyF8" Content="Enable Legacy F8 Boot Menu" Background="#38383A" />
                <Button Name="BtnUAC" Content="Disable User Account Control (UAC)" Background="#38383A" />
                
                <TextBlock Text="Tip: Press Shift + F10 during Setup to run these." Foreground="#48484A" FontSize="11" TextWrapping="Wrap" TextAlignment="Center" Margin="0,20,0,0"/>
            </StackPanel>
            
            <Border Grid.Row="2" Background="#1C1C1E" CornerRadius="0,0,15,15">
                <TextBlock Name="LblStatus" Text="Status: Ready." Foreground="#32D74B" FontFamily="Segoe UI" FontSize="12" VerticalAlignment="Center" Margin="20,0,0,0"/>
            </Border>
        </Grid>
    </Border>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader ([xml]$xaml)
try {
    $window = [Windows.Markup.XamlReader]::Load($reader)
}
catch {
    [System.Windows.MessageBox]::Show("Setup Tweaks UI Error: $($_.Exception.Message)")
    exit
}

$TitleBar = $window.FindName("TitleBar")
$BtnClose = $window.FindName("BtnClose")
$BtnBypassWin11 = $window.FindName("BtnBypassWin11")
$BtnBypassNRO = $window.FindName("BtnBypassNRO")
$BtnLegacyF8 = $window.FindName("BtnLegacyF8")
$BtnUAC = $window.FindName("BtnUAC")
$LblStatus = $window.FindName("LblStatus")

$brushConv = New-Object System.Windows.Media.BrushConverter
$TitleBar.Add_MouseLeftButtonDown({ $window.DragMove() })
$BtnClose.Add_Click({ $window.Close() })

function Update-Status($text, $colorHex) {
    $LblStatus.Text = $text
    $LblStatus.Foreground = $brushConv.ConvertFromString($colorHex)
    $window.Dispatcher.Invoke([System.Action] {}, [System.Windows.Threading.DispatcherPriority]::ContextIdle)
}

$BtnBypassWin11.Add_Click({
        Update-Status "Applying Win11 Bypasses..." "#FFD60A"
        $regPath = "HKLM:\SYSTEM\Setup\LabConfig"
        if (-not (Test-Path $regPath)) { New-Item -Path $regPath -Force | Out-Null }
        Set-ItemProperty -Path $regPath -Name "BypassTPMCheck" -Value 1 -Type DWord -Force
        Set-ItemProperty -Path $regPath -Name "BypassSecureBootCheck" -Value 1 -Type DWord -Force
        Set-ItemProperty -Path $regPath -Name "BypassRAMCheck" -Value 1 -Type DWord -Force
        Set-ItemProperty -Path $regPath -Name "BypassStorageCheck" -Value 1 -Type DWord -Force
        Set-ItemProperty -Path $regPath -Name "BypassCPUCheck" -Value 1 -Type DWord -Force
        Update-Status "Win11 Requirements Bypassed!" "#32D74B"
        [System.Windows.MessageBox]::Show("Windows 11 requirements (TPM, RAM, SecureBoot) have been bypassed. You can now install Win11 on any PC.", "Success")
    })

$BtnBypassNRO.Add_Click({
        Update-Status "Applying OOBE Bypass..." "#FFD60A"
        $regPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\OOBE"
        Set-ItemProperty -Path $regPath -Name "BypassNRO" -Value 1 -Type DWord -Force
        Update-Status "OOBE Bypass Applied!" "#32D74B"
        [System.Windows.MessageBox]::Show("Microsoft Account requirement bypassed. The system will reboot; then select 'I don't have internet'.", "Success")
        # Optional: Start-Process "cmd.exe" -ArgumentList "/c shutdown /r /t 0"
    })

$BtnLegacyF8.Add_Click({
        Update-Status "Enabling F8 Menu..." "#FFD60A"
        Start-Process -FilePath "bcdedit.exe" -ArgumentList "/set {default} bootmenupolicy legacy" -Wait -NoNewWindow
        Update-Status "F8 Menu Enabled!" "#32D74B"
    })

$BtnUAC.Add_Click({
        Update-Status "Disabling UAC..." "#FFD60A"
        $regPath = "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Policies\System"
        Set-ItemProperty -Path $regPath -Name "EnableLUA" -Value 0 -Type DWord -Force
        Update-Status "UAC Disabled! (Reboot Required)" "#32D74B"
        [System.Windows.MessageBox]::Show("User Account Control (UAC) has been disabled. A reboot is required to take effect.", "Success")
    })

$window.ShowDialog() | Out-Null
