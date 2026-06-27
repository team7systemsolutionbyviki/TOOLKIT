Add-Type -AssemblyName PresentationFramework

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Definition

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Security Login" Height="400" Width="350"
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
                        <Border Background="{TemplateBinding Background}" CornerRadius="10">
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
            <Setter Property="Padding" Value="10"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
        </Style>
        <Style TargetType="PasswordBox">
            <Setter Property="Background" Value="#1C1C1E"/>
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="BorderBrush" Value="#38383A"/>
            <Setter Property="Padding" Value="10"/>
            <Setter Property="FontSize" Value="14"/>
            <Setter Property="VerticalContentAlignment" Value="Center"/>
        </Style>
    </Window.Resources>
    
    <Border Background="#0C0C0E" CornerRadius="15" BorderBrush="#2C2C2E" BorderThickness="1">
        <Grid>
            <Grid.RowDefinitions>
                <RowDefinition Height="120"/>
                <RowDefinition Height="*"/>
            </Grid.RowDefinitions>
            
            <!-- Header Section -->
            <StackPanel Grid.Row="0" VerticalAlignment="Center" HorizontalAlignment="Center">
                <TextBlock Text="&#xEECA;" FontFamily="Segoe MDL2 Assets" Foreground="#0A84FF" FontSize="40" HorizontalAlignment="Center" Margin="0,0,0,10"/>
                <TextBlock Text="SUPER ADMIN LOGIN" Foreground="White" FontFamily="Segoe UI" FontWeight="Bold" FontSize="16" HorizontalAlignment="Center"/>
            </StackPanel>
            
            <!-- Login Form -->
            <StackPanel Grid.Row="1" Margin="35,0,35,0">
                <TextBlock Text="USERNAME" Foreground="Gray" FontSize="10" Margin="5,0,0,5"/>
                <TextBox Name="TxtUser" Margin="0,0,0,15" />
                
                <TextBlock Text="PASSWORD" Foreground="Gray" FontSize="10" Margin="5,0,0,5"/>
                <PasswordBox Name="TxtPass" Margin="0,0,0,25" />
                
                <Button Name="BtnLogin" Content="Access Toolkit" Background="#0A84FF" />
                
                <TextBlock Name="LblError" Text="" Foreground="#FF453A" FontSize="11" Margin="0,15,0,0" HorizontalAlignment="Center" />
                
                <Button Name="BtnExit" Content="Exit" Background="Transparent" Foreground="Gray" Height="30" FontSize="12" Margin="0,10,0,0">
                    <Button.Template>
                        <ControlTemplate TargetType="Button">
                            <Border Background="Transparent"><ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
                        </ControlTemplate>
                    </Button.Template>
                </Button>
            </StackPanel>
        </Grid>
    </Border>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader ([xml]$xaml)
$window = [Windows.Markup.XamlReader]::Load($reader)

$TxtUser = $window.FindName("TxtUser")
$TxtPass = $window.FindName("TxtPass")
$BtnLogin = $window.FindName("BtnLogin")
$BtnExit = $window.FindName("BtnExit")
$LblError = $window.FindName("LblError")

$window.Add_MouseLeftButtonDown({ $window.DragMove() })
$BtnExit.Add_Click({ $window.Close() })

$BtnLogin.Add_Click({
    $user = $TxtUser.Text
    $pass = $TxtPass.Password
    
    if ($user -eq "VIKI" -and $pass -eq "1101") {
        $LblError.Foreground = [System.Windows.Media.Brushes]::Green
        $LblError.Text = "Login Successful!"
        
        # Launch the main menu
        Start-Process powershell.exe -ArgumentList "-NoProfile -ExecutionPolicy Bypass -File `"$scriptPath\gui_menu.ps1`""
        
        # Close login screen
        $window.Close()
    } else {
        $LblError.Text = "Invalid Credentials. Access Denied."
        $TxtPass.Clear()
    }
})

# Allow pressing Enter to login
$window.Add_KeyDown({
    if ($_.Key -eq "Enter") {
        $BtnLogin.RaiseEvent((New-Object System.Windows.RoutedEventArgs([System.Windows.Controls.Button]::ClickEvent)))
    }
})

$window.ShowDialog() | Out-Null
