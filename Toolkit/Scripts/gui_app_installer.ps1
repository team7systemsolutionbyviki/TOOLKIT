Add-Type -AssemblyName PresentationFramework

$scriptPath = Split-Path -Parent $MyInvocation.MyCommand.Definition
$appDir = "$scriptPath\..\Apps"

# Ensure Category Folders Exist
$categories = @("WIN11", "WIN10", "WIN7", "COMMON")
foreach ($cat in $categories) {
    $path = Join-Path $appDir $cat
    if (-not (Test-Path $path)) { New-Item -ItemType Directory -Path $path | Out-Null }
}

[xml]$xaml = @"
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="App Manager" Height="620" Width="520"
        WindowStyle="None" AllowsTransparency="True" Background="Transparent"
        WindowStartupLocation="CenterScreen">
    <Window.Resources>
        <!-- Tab Styling -->
        <Style TargetType="TabItem">
            <Setter Property="Template">
                <Setter.Value>
                    <ControlTemplate TargetType="TabItem">
                        <Border Name="Border" Margin="0,0,5,0" Padding="15,8" Background="#1C1C1E" CornerRadius="8,8,0,0" BorderBrush="#2C2C2E" BorderThickness="1,1,1,0">
                            <ContentPresenter x:Name="ContentSite" ContentSource="Header" HorizontalAlignment="Center" VerticalAlignment="Center"/>
                        </Border>
                        <ControlTemplate.Triggers>
                            <Trigger Property="IsSelected" Value="True">
                                <Setter TargetName="Border" Property="Background" Value="#0A84FF"/>
                                <Setter Property="Foreground" Value="White"/>
                            </Trigger>
                            <Trigger Property="IsSelected" Value="False">
                                <Setter Property="Foreground" Value="Gray"/>
                            </Trigger>
                        </ControlTemplate.Triggers>
                    </ControlTemplate>
                </Setter.Value>
            </Setter>
        </Style>
        <!-- Button Styling -->
        <Style TargetType="Button">
            <Setter Property="Foreground" Value="White"/>
            <Setter Property="FontSize" Value="13"/>
            <Setter Property="FontFamily" Value="Segoe UI Semibold"/>
            <Setter Property="Height" Value="42"/>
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
                <RowDefinition Height="140"/>
            </Grid.RowDefinitions>
            
            <!-- Header -->
            <Border Grid.Row="0" Background="#0C0C0E" CornerRadius="15,15,0,0" Name="TitleBar" Cursor="Hand">
                <Grid>
                    <StackPanel Orientation="Horizontal" Margin="20,0,0,0">
                        <TextBlock Text="&#xE71D;" FontFamily="Segoe MDL2 Assets" Foreground="#0A84FF" FontSize="20" VerticalAlignment="Center" Margin="0,0,10,0"/>
                        <TextBlock Text="APP" Foreground="White" FontFamily="Segoe UI" FontWeight="Bold" FontSize="18" VerticalAlignment="Center"/>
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
            
            <!-- Tabbed Content -->
            <TabControl Name="MainTabs" Grid.Row="1" Background="Transparent" BorderThickness="0" Margin="15,10,15,0">
                <TabItem Header="WIN 11" Name="TabWIN11">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Margin="10"><StackPanel Name="ListWin11"/></ScrollViewer>
                </TabItem>
                <TabItem Header="WIN 10" Name="TabWIN10">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Margin="10"><StackPanel Name="ListWin10"/></ScrollViewer>
                </TabItem>
                <TabItem Header="WIN 7" Name="TabWIN7">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Margin="10"><StackPanel Name="ListWin7"/></ScrollViewer>
                </TabItem>
                <TabItem Header="COMMON" Name="TabCOMMON">
                    <ScrollViewer VerticalScrollBarVisibility="Auto" Margin="10"><StackPanel Name="ListCommon"/></ScrollViewer>
                </TabItem>
            </TabControl>
            
            <!-- Bottom Controls -->
            <Border Grid.Row="2" Background="#1C1C1E" CornerRadius="0,0,15,15">
                <StackPanel Margin="20,15,20,15">
                    <Grid>
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="10"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>
                        <Button Name="BtnAll" Grid.Column="0" Content="Select Current Category" Background="#38383A"/>
                        <Button Name="BtnNone" Grid.Column="2" Content="Clear Current Category" Background="#38383A"/>
                    </Grid>
                    
                    <Grid Margin="0,10,0,0">
                        <Grid.ColumnDefinitions>
                            <ColumnDefinition Width="*"/>
                            <ColumnDefinition Width="10"/>
                            <ColumnDefinition Width="*"/>
                        </Grid.ColumnDefinitions>
                        <Button Name="BtnInstall" Grid.Column="0" Content="Install Selected" Background="#32D74B"/>
                        <Button Name="BtnUninstall" Grid.Column="2" Content="Uninstall Selected" Background="#FF453A"/>
                    </Grid>
                    
                    <TextBlock Name="LblStatus" Text="Status: Ready." Foreground="#0A84FF" FontFamily="Segoe UI" FontSize="11" HorizontalAlignment="Center" Margin="0,10,0,0"/>
                </StackPanel>
            </Border>
        </Grid>
    </Border>
</Window>
"@

$reader = New-Object System.Xml.XmlNodeReader ([xml]$xaml)
try {
    $window = [Windows.Markup.XamlReader]::Load($reader)
} catch {
    [System.Windows.MessageBox]::Show("App Manager UI Error: $($_.Exception.Message)")
    exit
}

$TitleBar = $window.FindName("TitleBar")
$BtnClose = $window.FindName("BtnClose")
$BtnAll = $window.FindName("BtnAll")
$BtnNone = $window.FindName("BtnNone")
$BtnInstall = $window.FindName("BtnInstall")
$BtnUninstall = $window.FindName("BtnUninstall")
$LblStatus = $window.FindName("LblStatus")
$MainTabs = $window.FindName("MainTabs")

$Panels = @{
    "WIN 11" = $window.FindName("ListWin11")
    "WIN 10" = $window.FindName("ListWin10")
    "WIN 7"  = $window.FindName("ListWin7")
    "COMMON" = $window.FindName("ListCommon")
}

$categoryCheckboxes = @{
    "WIN 11" = @()
    "WIN 10" = @()
    "WIN 7"  = @()
    "COMMON" = @()
}

$brushConv = New-Object System.Windows.Media.BrushConverter
$TitleBar.Add_MouseLeftButtonDown({ $window.DragMove() })
$BtnClose.Add_Click({ $window.Close() })

function Create-AppCheckbox($panel, $text, $tag, $category) {
    $cb = New-Object System.Windows.Controls.CheckBox
    $cb.Content = $text
    $cb.Foreground = [System.Windows.Media.Brushes]::White
    $cb.FontSize = 14
    $cb.Margin = "10,0,0,12"
    $cb.IsChecked = $false
    $cb.Tag = $tag
    $panel.Children.Add($cb)
    $categoryCheckboxes[$category] += $cb
    return $cb
}

# Dynamic Scan and Population
# Note: $categories = @("WIN11", "WIN10", "WIN7", "COMMON") but Headers have spaces
$folderMap = @{ "WIN11"="WIN 11"; "WIN10"="WIN 10"; "WIN7"="WIN 7"; "COMMON"="COMMON" }

foreach ($folderName in $categories) {
    $folderPath = Join-Path $appDir $folderName
    $catHeader = $folderMap[$folderName]
    if (Test-Path $folderPath) {
        Get-ChildItem -Path $folderPath -File | Where-Object { $_.Extension -match '\.exe|\.msi' } | ForEach-Object {
            Create-AppCheckbox $Panels[$catHeader] $_.BaseName $_.FullName $catHeader | Out-Null
        }
    }
}

# Also root Apps to Common
Get-ChildItem -Path $appDir -File | Where-Object { $_.Extension -match '\.exe|\.msi' } | ForEach-Object {
    Create-AppCheckbox $Panels["COMMON"] $_.BaseName $_.FullName "COMMON" | Out-Null
}

function Update-Status($text, $colorHex) {
    $LblStatus.Text = $text
    $LblStatus.Foreground = $brushConv.ConvertFromString($colorHex)
    $window.Dispatcher.Invoke([System.Action]{}, [System.Windows.Threading.DispatcherPriority]::ContextIdle)
}

$BtnAll.Add_Click({
    $selectedTab = $MainTabs.SelectedItem
    if ($selectedTab) {
        $header = $selectedTab.Header.ToString()
        foreach ($cb in $categoryCheckboxes[$header]) { $cb.IsChecked = $true }
    }
})

$BtnNone.Add_Click({
    $selectedTab = $MainTabs.SelectedItem
    if ($selectedTab) {
        $header = $selectedTab.Header.ToString()
        foreach ($cb in $categoryCheckboxes[$header]) { $cb.IsChecked = $false }
    }
})

$BtnInstall.Add_Click({
    $allSelected = @()
    foreach ($key in $categoryCheckboxes.Keys) { 
        $allSelected += $categoryCheckboxes[$key] | Where-Object { $_.IsChecked } 
    }
    
    if ($allSelected.Count -eq 0) { [System.Windows.MessageBox]::Show("Please select at least one app."); return }
    $BtnInstall.IsEnabled = $false
    foreach ($cb in $allSelected) {
        Update-Status "Installing $($cb.Content)..." "#FFD60A"
        $tag = $cb.Tag
        $name = $cb.Content.ToString().ToLower()
        if ($tag.EndsWith(".msi")) {
            Start-Process -FilePath "msiexec.exe" -ArgumentList "/i `"$tag`" /qn /norestart" -Wait -NoNewWindow
        } else {
            $args = if ($name -match "chrome") { "/silent /install" } elseif ($name -match "7z") { "/S" } else { "/S" }
            Start-Process -FilePath $tag -ArgumentList $args -Wait -NoNewWindow
        }
    }
    Update-Status "Done!" "#32D74B"
    $BtnInstall.IsEnabled = $true
})

$window.ShowDialog() | Out-Null
