Add-Type -AssemblyName PresentationFramework

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Definition

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Team 7 System Solution" Height="600" Width="420"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        WindowStartupLocation="CenterScreen">
    <Window.Resources>
        <Style TargetType="Button">
            <Setter Property="Background" Value="#1C1C1E"/>
            <Setter Property="Foreground" Value="#E5E5EA"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="FontFamily" Value="Segoe UI"/>
            <Setter Property="Margin" Value="25,4,25,4"/>
            <Setter Property="Height" Value="45"/>
            <Setter Property="BorderBrush" Value="#38383A"/>
            <Setter Property="BorderThickness" Value="1"/>
            <Setter Property="Cursor" Value="Hand"/>
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="Button">
                        <Border Background="{TemplateBinding Background}" CornerRadius="10" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}">
                            <ContentPresenter HorizontalAlignment="Left" VerticalAlignment="Center" Margin="15,0,0,0"/>
                        </Border>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
            <Style.Triggers>
                <Trigger Property="IsMouseOver" Value="True">
                    <Setter Property="Background" Value="#2C2C2E"/>
                    <Setter Property="BorderBrush" Value="#0A84FF"/>
                </Trigger>
            </Style.Triggers>
        </Style>
    </Window.Resources>
    
    <Border Background="#0C0C0E" CornerRadius="15" BorderBrush="#2C2C2E" BorderThickness="1">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="60"/>
                <RowDefinition Height="*"/>
                <RowDefinition Height="50"/>
            </Grid.RowDefinitions>
            
            <!-- Custom Title Bar -->
            <Border Grid.Row="0" Background="#0C0C0E" CornerRadius="15,15,0,0" Name="TitleBar" Cursor="Hand">
                <Grid>
                    <StackPanel Orientation="Horizontal" Margin="20,0,0,0">
                        <TextBlock Text="&#xE713;" FontFamily="Segoe MDL2 Assets" Foreground="#0A84FF" FontSize="18" VerticalAlignment="Center" Margin="0,0,10,0"/>
                        <TextBlock Text="TEAM 7" Foreground="White" FontFamily="Segoe UI" FontWeight="Bold" FontSize="16" VerticalAlignment="Center"/>
                        <TextBlock Text=" TOOLKIT" Foreground="#0A84FF" FontFamily="Segoe UI" FontWeight="Light" FontSize="16" VerticalAlignment="Center"/>
                    </StackPanel>
                    <Button Name="BtnClose" Content="&#xE711;" FontFamily="Segoe MDL2 Assets" Width="40" Height="30" Background="Transparent" BorderThickness="0" Foreground="Gray" HorizontalAlignment="Right" VerticalAlignment="Top" Margin="0,10,10,0">
                        <Button.Template>
                            <ControlTemplate TargetType="Button">
                                <Border Background="Transparent"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
                            </ControlTemplate>
                        </Button.Template>
                    </Button>
                </Grid>
            </Border>
            
            <!-- Scrollable Action Area -->
            <ScrollViewer Grid.Row="1" VerticalScrollBarVisibility="Auto" Margin="0,10,0,10">
                <StackPanel>
                    <TextBlock Text="D E P L O Y M E N T   A C T I O N S" Foreground="#8E8E93" FontFamily="Segoe UI Semibold" FontSize="10" Margin="30,0,0,10"/>
                    
                    <Button Name="BtnApp">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock Text="&#xE71D;" FontFamily="Segoe MDL2 Assets" FontSize="16" Foreground="#0A84FF" Margin="0,0,12,0" VerticalAlignment="Center"/>
                            <TextBlock Text="App Manager (Categorized)" VerticalAlignment="Center"/>
                        </StackPanel>
                    </Button>
                    
                    <Button Name="BtnDrv">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock Text="&#xE9A1;" FontFamily="Segoe MDL2 Assets" FontSize="16" Foreground="#32D74B" Margin="0,0,12,0" VerticalAlignment="Center"/>
                            <TextBlock Text="Auto-Install Drivers (SDI)" VerticalAlignment="Center"/>
                        </StackPanel>
                    </Button>
                    
                    <Button Name="BtnNet">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock Text="&#xE774;" FontFamily="Segoe MDL2 Assets" FontSize="16" Foreground="#FF9F0A" Margin="0,0,12,0" VerticalAlignment="Center"/>
                            <TextBlock Text="Configure Network (Static IP)" VerticalAlignment="Center"/>
                        </StackPanel>
                    </Button>
                    
                    <Button Name="BtnAct">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock Text="&#xE8D7;" FontFamily="Segoe MDL2 Assets" FontSize="16" Foreground="#BF5AF2" Margin="0,0,12,0" VerticalAlignment="Center"/>
                            <TextBlock Text="Activate Windows (KMS)" VerticalAlignment="Center"/>
                        </StackPanel>
                    </Button>
                    
                    <Button Name="BtnCln">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock Text="&#xE74C;" FontFamily="Segoe MDL2 Assets" FontSize="16" Foreground="#FF453A" Margin="0,0,12,0" VerticalAlignment="Center"/>
                            <TextBlock Text="System Cleanup Tools" VerticalAlignment="Center"/>
                        </StackPanel>
                    </Button>
                    
                    <Button Name="BtnBkp">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock Text="&#xE78C;" FontFamily="Segoe MDL2 Assets" FontSize="16" Foreground="#64D2FF" Margin="0,0,12,0" VerticalAlignment="Center"/>
                            <TextBlock Text="Advanced Backup Manager" VerticalAlignment="Center"/>
                        </StackPanel>
                    </Button>

                    <Button Name="BtnPwd">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock Text="&#xEECA;" FontFamily="Segoe MDL2 Assets" FontSize="16" Foreground="#BF5AF2" Margin="0,0,12,0" VerticalAlignment="Center"/>
                            <TextBlock Text="Password &amp; User Tools" VerticalAlignment="Center"/>
                        </StackPanel>
                    </Button>

                    <Button Name="BtnPerms">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock Text="&#xE72E;" FontFamily="Segoe MDL2 Assets" FontSize="16" Foreground="#0A84FF" Margin="0,0,12,0" VerticalAlignment="Center"/>
                            <TextBlock Text="Permissions &amp; Attribute Fixer" VerticalAlignment="Center"/>
                        </StackPanel>
                    </Button>

                    <Button Name="BtnTweaks">
                        <StackPanel Orientation="Horizontal">
                            <TextBlock Text="&#xE70F;" FontFamily="Segoe MDL2 Assets" FontSize="16" Foreground="#32D74B" Margin="0,0,12,0" VerticalAlignment="Center"/>
                            <TextBlock Text="Windows Setup Tweaks" VerticalAlignment="Center"/>
                        </StackPanel>
                    </Button>
                </StackPanel>
            </ScrollViewer>
            
            <!-- Footer -->
            <Border Grid.Row="2" Background="#0C0C0E" CornerRadius="0,0,15,15">
                <TextBlock Text="Powered by Viki" Foreground="#48484A" FontFamily="Segoe UI" FontSize="11" HorizontalAlignment="Center" VerticalAlignment="Center"/>
            </Border>
        </Grid>
    </Border>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader ([xml]$xaml)
try { $window = [Windows.Markup.XamlReader]::Load($reader) } catch { exit }

$TitleBar = $window.FindName("TitleBar")
$BtnClose = $window.FindName("BtnClose")
$BtnApp = $window.FindName("BtnApp")
$BtnDrv = $window.FindName("BtnDrv")
$BtnNet = $window.FindName("BtnNet")
$BtnAct = $window.FindName("BtnAct")
$BtnCln = $window.FindName("BtnCln")
$BtnBkp = $window.FindName("BtnBkp")
$BtnPwd = $window.FindName("BtnPwd")
$BtnPerms = $window.FindName("BtnPerms")
$BtnTweaks = $window.FindName("BtnTweaks")

$TitleBar.Add_MouseLeftButtonDown({ $window.DragMove() })
$BtnClose.Add_Click({ $window.Close() })

$BtnApp.Add_Click({ powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$scriptPath\gui_app_installer.ps1" })
$BtnDrv.Add_Click({
    $sdiDir = "$scriptPath\..\Drivers\SDI_Lite"
    $sdiExe = Get-ChildItem -Path $sdiDir -Filter "SDI_x64*.exe" | Select-Object -First 1
    if ($sdiExe) { Start-Process -FilePath $sdiExe.FullName -ArgumentList "-autoinstall -autoclose" }
})
$BtnNet.Add_Click({ Start-Process -FilePath "$scriptPath\network.cmd" })
$BtnAct.Add_Click({ Start-Process -FilePath "$scriptPath\MAS_AIO.cmd" })
$BtnCln.Add_Click({ Start-Process -FilePath "$scriptPath\cleanup.cmd" })
$BtnBkp.Add_Click({ powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$scriptPath\gui_backup.ps1" })
$BtnPwd.Add_Click({ powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$scriptPath\gui_password_reset.ps1" })
$BtnPerms.Add_Click({ powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$scriptPath\gui_permissions.ps1" })
$BtnTweaks.Add_Click({ powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$scriptPath\gui_setup_tweaks.ps1" })

$window.ShowDialog() | Out-Null
