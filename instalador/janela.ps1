# Janela de configuração do escritório. Abre antes de qualquer instalação e não altera nada no computador.
# Devolve um objeto com as respostas, ou $null se a pessoa cancelar.
param($Inicial = $null, [bool]$TemEscritorio = $true, [string]$Icone = '', [string]$FotoEm = '')
Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms

[xml]$xaml = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        Title="Cortex 2.3 | Configuração do escritório" Width="980" Height="690" MinWidth="860" MinHeight="560"
        WindowStartupLocation="CenterScreen" FontFamily="Segoe UI" FontSize="14" Background="#F4F6FC" UseLayoutRounding="True">
  <Window.Resources>
    <Style TargetType="TextBox">
      <Setter Property="Padding" Value="9,7"/><Setter Property="BorderBrush" Value="#B9C4E4"/><Setter Property="Background" Value="White"/>
      <Setter Property="Foreground" Value="#0B1638"/><Setter Property="VerticalContentAlignment" Value="Center"/>
    </Style>
    <Style TargetType="ComboBox"><Setter Property="Padding" Value="9,7"/><Setter Property="VerticalContentAlignment" Value="Center"/></Style>
    <Style x:Key="Rot" TargetType="TextBlock"><Setter Property="Foreground" Value="#0B1638"/><Setter Property="FontWeight" Value="SemiBold"/><Setter Property="Margin" Value="0,14,0,5"/></Style>
    <Style x:Key="Dica" TargetType="TextBlock"><Setter Property="Foreground" Value="#4A5678"/><Setter Property="FontSize" Value="12.5"/><Setter Property="TextWrapping" Value="Wrap"/><Setter Property="Margin" Value="0,5,0,0"/></Style>
    <Style x:Key="Tit" TargetType="TextBlock"><Setter Property="Foreground" Value="#0B1638"/><Setter Property="FontSize" Value="25"/><Setter Property="FontWeight" Value="Bold"/></Style>
    <Style x:Key="Sub" TargetType="TextBlock"><Setter Property="Foreground" Value="#4A5678"/><Setter Property="TextWrapping" Value="Wrap"/><Setter Property="Margin" Value="0,6,0,4"/></Style>
    <Style x:Key="Passo" TargetType="TextBlock"><Setter Property="Foreground" Value="#8FA6FF"/><Setter Property="Margin" Value="0,0,0,18"/><Setter Property="FontSize" Value="15"/></Style>
    <Style x:Key="Bot" TargetType="Button">
      <Setter Property="Padding" Value="20,10"/><Setter Property="Background" Value="White"/><Setter Property="Foreground" Value="#132A78"/><Setter Property="BorderBrush" Value="#B9C4E4"/><Setter Property="Cursor" Value="Hand"/>
      <Setter Property="Template"><Setter.Value><ControlTemplate TargetType="Button">
        <Border x:Name="b" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="1" CornerRadius="6" Padding="{TemplateBinding Padding}">
          <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/></Border>
        <ControlTemplate.Triggers>
          <Trigger Property="IsMouseOver" Value="True"><Setter TargetName="b" Property="Opacity" Value="0.88"/></Trigger>
          <Trigger Property="IsKeyboardFocused" Value="True"><Setter TargetName="b" Property="BorderThickness" Value="2"/><Setter TargetName="b" Property="BorderBrush" Value="#FFC561"/></Trigger>
          <Trigger Property="IsEnabled" Value="False"><Setter TargetName="b" Property="Opacity" Value="0.4"/></Trigger>
        </ControlTemplate.Triggers></ControlTemplate></Setter.Value></Setter>
    </Style>
    <Style x:Key="Pri" TargetType="Button" BasedOn="{StaticResource Bot}"><Setter Property="Background" Value="#2F5BFF"/><Setter Property="Foreground" Value="White"/><Setter Property="BorderBrush" Value="#2F5BFF"/><Setter Property="FontWeight" Value="SemiBold"/></Style>
  </Window.Resources>
  <Grid>
    <Grid.ColumnDefinitions><ColumnDefinition Width="250"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
    <Border Background="#0B1638" Padding="28,34">
      <DockPanel>
        <StackPanel DockPanel.Dock="Top">
          <TextBlock Text="Cortex" Foreground="White" FontSize="32" FontWeight="Bold"/>
          <TextBlock Text="Yure Digital" Foreground="#C9D4FF" Margin="0,0,0,40"/>
          <TextBlock x:Name="p1" Style="{StaticResource Passo}" Text="1  Quem assina"/>
          <TextBlock x:Name="p2" Style="{StaticResource Passo}" Text="2  Onde atua"/>
          <TextBlock x:Name="p3" Style="{StaticResource Passo}" Text="3  Papel timbrado"/>
          <TextBlock x:Name="p4" Style="{StaticResource Passo}" Text="4  Conferir"/>
        </StackPanel>
        <TextBlock DockPanel.Dock="Bottom" VerticalAlignment="Bottom" TextWrapping="Wrap" Foreground="#C9D4FF" FontSize="12.5"
                   Text="Os dados ficam neste computador. Quando você usa o Cortex, eles passam pela sua conta do Claude para montar as peças."/>
      </DockPanel>
    </Border>
    <Grid Grid.Column="1">
      <Grid.RowDefinitions><RowDefinition Height="*"/><RowDefinition Height="Auto"/></Grid.RowDefinitions>
      <ScrollViewer x:Name="rolagem" VerticalScrollBarVisibility="Auto" Padding="38,30,38,16">
        <Grid>
          <StackPanel x:Name="t1">
            <TextBlock Style="{StaticResource Tit}" Text="Quem assina as peças"/>
            <TextBlock Style="{StaticResource Sub}" Text="Primeiro o escritório, depois a instalação. Os campos com * são necessários."/>
            <TextBlock Style="{StaticResource Rot}" Text="Nome completo *"/><TextBox x:Name="nome" MaxLength="120"/>
            <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="16"/><ColumnDefinition Width="110"/><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <StackPanel><TextBlock Style="{StaticResource Rot}" Text="Número da OAB *"/><TextBox x:Name="oab_numero" MaxLength="12"/></StackPanel>
              <StackPanel Grid.Column="2"><TextBlock Style="{StaticResource Rot}" Text="Estado *"/><ComboBox x:Name="oab_uf"/></StackPanel>
              <StackPanel Grid.Column="4"><TextBlock Style="{StaticResource Rot}" Text="Como quer ser chamada(o)"/><TextBox x:Name="tratamento" MaxLength="60"/></StackPanel>
            </Grid>
            <TextBlock Style="{StaticResource Rot}" Text="Nome do escritório"/><TextBox x:Name="escritorio" MaxLength="120"/>
            <TextBlock Style="{StaticResource Dica}" Text="Se atua com o próprio nome, deixe em branco."/>
            <TextBlock Style="{StaticResource Rot}" Text="Outros advogados que assinam junto, com OAB"/><TextBox x:Name="assina_junto" MaxLength="300"/>
          </StackPanel>
          <StackPanel x:Name="t2" Visibility="Collapsed">
            <TextBlock Style="{StaticResource Tit}" Text="Onde você atua"/>
            <TextBlock Style="{StaticResource Sub}" Text="O Cortex usa a vara mais frequente como ponto de partida. A competência de cada caso continua sendo conferida."/>
            <TextBlock Style="{StaticResource Rot}" Text="Vara ou juizado em que atua com mais frequência *"/><TextBox x:Name="vara" MaxLength="160"/>
            <TextBlock Style="{StaticResource Dica}" Text="Escreva como aparece no processo, com o número e a cidade ou subseção."/>
            <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="170"/><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <StackPanel><TextBlock Style="{StaticResource Rot}" Text="Tribunal"/><ComboBox x:Name="tribunal" IsEditable="True"/></StackPanel>
              <StackPanel Grid.Column="2"><TextBlock Style="{StaticResource Rot}" Text="Outras varas"/><TextBox x:Name="outras_varas" MaxLength="400"/></StackPanel>
            </Grid>
            <TextBlock Style="{StaticResource Rot}" Text="O que mais atende"/><WrapPanel x:Name="beneficios"/>
            <TextBlock Style="{StaticResource Rot}" Text="Sistema de gestão que usa hoje"/><ComboBox x:Name="sistema"/>
          </StackPanel>
          <StackPanel x:Name="t3" Visibility="Collapsed">
            <TextBlock Style="{StaticResource Tit}" Text="Papel timbrado e contatos"/>
            <TextBlock Style="{StaticResource Sub}" Text="As petições vão sair em Word, em cima deste papel."/>
            <RadioButton x:Name="modo_arquivo" GroupName="t" Margin="0,12,0,0" Content="Tenho o papel timbrado em Word (.docx)"/>
            <DockPanel Margin="24,8,0,0"><Button x:Name="esc_timbrado" DockPanel.Dock="Right" Style="{StaticResource Bot}" Padding="14,7" Margin="10,0,0,0" Content="Escolher arquivo"/><TextBox x:Name="timbrado" IsReadOnly="True"/></DockPanel>
            <TextBlock Style="{StaticResource Dica}" Margin="24,5,0,0" Text="Use o papel em branco, sem petição escrita. Se estiver em PDF, peça a versão em Word."/>
            <RadioButton x:Name="modo_gerar" GroupName="t" Margin="0,14,0,0" Content="Não tenho. Montar um simples com meus dados"/>
            <DockPanel Margin="24,8,0,0"><Button x:Name="esc_logo" DockPanel.Dock="Right" Style="{StaticResource Bot}" Padding="14,7" Margin="10,0,0,0" Content="Escolher logo"/><TextBox x:Name="logo" IsReadOnly="True"/></DockPanel>
            <TextBlock Style="{StaticResource Dica}" Margin="24,5,0,0" Text="A logo é opcional, em PNG ou JPG."/>
            <RadioButton x:Name="modo_sem" GroupName="t" Margin="0,14,0,0" Content="Por enquanto, quero as peças sem papel timbrado"/>
            <Grid Margin="0,8,0,0"><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="16"/><ColumnDefinition Width="110"/><ColumnDefinition Width="16"/><ColumnDefinition Width="130"/></Grid.ColumnDefinitions>
              <StackPanel><TextBlock Style="{StaticResource Rot}" Text="Cidade do escritório *"/><TextBox x:Name="cidade" MaxLength="80"/></StackPanel>
              <StackPanel Grid.Column="2"><TextBlock Style="{StaticResource Rot}" Text="Estado *"/><ComboBox x:Name="uf"/></StackPanel>
              <StackPanel Grid.Column="4"><TextBlock Style="{StaticResource Rot}" Text="CEP"/><TextBox x:Name="cep" MaxLength="9"/></StackPanel>
            </Grid>
            <TextBlock Style="{StaticResource Rot}" Text="Endereço profissional"/><TextBox x:Name="endereco" MaxLength="200"/>
            <Grid><Grid.ColumnDefinitions><ColumnDefinition Width="*"/><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/></Grid.ColumnDefinitions>
              <StackPanel><TextBlock Style="{StaticResource Rot}" Text="Telefone profissional"/><TextBox x:Name="telefone" MaxLength="40"/></StackPanel>
              <StackPanel Grid.Column="2"><TextBlock Style="{StaticResource Rot}" Text="E-mail profissional"/><TextBox x:Name="email" MaxLength="120"/></StackPanel>
            </Grid>
            <TextBlock Style="{StaticResource Rot}" Text="Petições suas para o Cortex seguir o estilo"/>
            <DockPanel><Button x:Name="esc_modelos" DockPanel.Dock="Right" Style="{StaticResource Bot}" Padding="14,7" Margin="10,0,0,0" Content="Escolher peças"/><TextBox x:Name="modelos" IsReadOnly="True"/></DockPanel>
            <TextBlock Style="{StaticResource Dica}" Text="Opcional, em Word. Retire antes os dados dos clientes."/>
          </StackPanel>
          <StackPanel x:Name="t4" Visibility="Collapsed">
            <TextBlock Style="{StaticResource Tit}" Text="Confira antes de instalar"/>
            <Border Background="White" BorderBrush="#D5DCF2" BorderThickness="1" CornerRadius="6" Padding="20,16" Margin="0,16,0,8"><TextBlock x:Name="resumo" TextWrapping="Wrap" LineHeight="25" Foreground="#0B1638"/></Border>
            <CheckBox x:Name="baixar" IsChecked="True" Margin="0,12,0,0"><TextBlock TextWrapping="Wrap" Text="Se faltarem, baixar e instalar o Python e o Claude Code dos sites oficiais"/></CheckBox>
            <CheckBox x:Name="local" Margin="0,12,0,0"><TextBlock TextWrapping="Wrap" Text="Instalar também o Cortex Escritório, a gestão que roda neste computador"/></CheckBox>
            <TextBlock Style="{StaticResource Dica}" Margin="0,18,0,0" Text="O Claude Code pede uma conta paga do Claude. O login é feito por você, na página do Claude."/>
            <TextBlock Style="{StaticResource Dica}" Text="O Cortex não substitui o advogado nem software de cálculo homologado. Não tem vínculo com a Anthropic. Uso restrito a clientes autorizados da Yure Digital."/>
          </StackPanel>
        </Grid>
      </ScrollViewer>
      <Border Grid.Row="1" Background="White" BorderBrush="#D5DCF2" BorderThickness="0,1,0,0" Padding="38,16">
        <DockPanel>
          <Button x:Name="avancar" DockPanel.Dock="Right" Style="{StaticResource Pri}" Content="Continuar" IsDefault="True" MinWidth="140"/>
          <Button x:Name="voltar" DockPanel.Dock="Right" Style="{StaticResource Bot}" Content="Voltar" Margin="0,0,10,0"/>
          <TextBlock x:Name="erro" Foreground="#B3261E" TextWrapping="Wrap" VerticalAlignment="Center" Margin="0,0,16,0" AutomationProperties.LiveSetting="Assertive"/>
        </DockPanel>
      </Border>
    </Grid>
  </Grid>
</Window>
'@

$j = [Windows.Markup.XamlReader]::Load((New-Object System.Xml.XmlNodeReader $xaml))
$c = @{}
foreach ($n in $xaml.SelectNodes('//*[@*[local-name()="Name"]]')) {
    $nome = $n.GetAttribute('Name', 'http://schemas.microsoft.com/winfx/2006/xaml')
    if ($nome) { $c[$nome] = $j.FindName($nome) }
}
if ($Icone -and (Test-Path $Icone)) { $j.Icon = [Windows.Media.Imaging.BitmapFrame]::Create([Uri](Resolve-Path $Icone).Path) }

$ufs = 'AC AL AM AP BA CE DF ES GO MA MG MS MT PA PB PE PI PR RJ RN RO RR RS SC SE SP TO'.Split(' ')
foreach ($u in $ufs) { [void]$c.oab_uf.Items.Add($u); [void]$c.uf.Items.Add($u) }
foreach ($t in 'TRF1', 'TRF2', 'TRF3', 'TRF4', 'TRF5', 'TRF6') { [void]$c.tribunal.Items.Add($t) }
foreach ($s in 'Nenhum', 'Tramitação Inteligente', 'Astrea', 'Cortex Escritório', 'Outro') { [void]$c.sistema.Items.Add($s) }
$c.sistema.SelectedIndex = 0
foreach ($b in 'Aposentadorias', 'Aposentadoria especial', 'Aposentadoria da pessoa com deficiência', 'Rural', 'Incapacidade', 'Auxílio-acidente', 'BPC/LOAS', 'Pensão por morte', 'Salário-maternidade', 'Recurso administrativo') {
    $k = New-Object Windows.Controls.CheckBox
    $k.Content = $b; $k.Margin = '0,4,20,6'
    [void]$c.beneficios.Children.Add($k)
}
$c.modo_arquivo.IsChecked = $true
$j.Height = [Math]::Min(780, [Windows.SystemParameters]::WorkArea.Height)

$textos = 'nome', 'tratamento', 'oab_numero', 'escritorio', 'assina_junto', 'vara', 'outras_varas', 'cidade', 'cep', 'endereco', 'telefone', 'email'
$estado = @{ passo = 1; resposta = $null; modelos = @(); jaTem = $false; mexeuLocal = $false }

if ($Inicial) {
    $d = $Inicial.dados
    if ($d) {
        foreach ($k in $textos) { if ($d.$k) { $c[$k].Text = [string]$d.$k } }
        foreach ($k in 'oab_uf', 'uf', 'sistema') { if ($d.$k) { $c[$k].SelectedItem = [string]$d.$k } }
        if ($d.tribunal) { $c.tribunal.Text = [string]$d.tribunal }
        $marcados = ([string]$d.beneficios) -split ',\s*'
        foreach ($k in $c.beneficios.Children) { $k.IsChecked = $marcados -contains [string]$k.Content }
    }
    switch ([string]$Inicial.timbrado.modo) {
        'gerar' { $c.modo_gerar.IsChecked = $true }
        'sem' { $c.modo_sem.IsChecked = $true }
        'manter' { $estado.jaTem = $true; $c.timbrado.Text = 'Manter o papel timbrado que já está salvo' }
    }
    if ($Inicial.timbrado.arquivo -and (Test-Path -LiteralPath $Inicial.timbrado.arquivo)) { $c.timbrado.Text = $Inicial.timbrado.arquivo }
    if ($Inicial.timbrado.logo -and (Test-Path -LiteralPath $Inicial.timbrado.logo)) { $c.logo.Text = $Inicial.timbrado.logo }
    $estado.modelos = @($Inicial.modelos | Where-Object { $_ -and (Test-Path -LiteralPath $_) })
}
function Mostrar-Modelos { $c.modelos.Text = (@($estado.modelos | ForEach-Object { Split-Path $_ -Leaf }) -join '; ') }
Mostrar-Modelos

function Escolher($titulo, $filtro, [bool]$varios) {
    $f = New-Object Microsoft.Win32.OpenFileDialog
    $f.Title = $titulo; $f.Filter = $filtro; $f.Multiselect = $varios
    if ($f.ShowDialog($j)) { return @($f.FileNames) }
    return @()
}

function Validar([int]$p) {
    # Devolve a mensagem e o campo que precisa de atenção.
    if ($p -eq 1) {
        if ($c.nome.Text.Trim().Length -lt 5 -or $c.nome.Text.Trim() -notmatch '\s') { return @('Digite o nome completo.', 'nome') }
        if (($c.oab_numero.Text -replace '[.\s]', '') -notmatch '^\d{1,7}(-?[A-Za-z])?$') { return @('Digite só o número da OAB, sem o estado.', 'oab_numero') }
        if (-not $c.oab_uf.SelectedItem) { return @('Escolha o estado da OAB.', 'oab_uf') }
    }
    if ($p -eq 2 -and $c.vara.Text.Trim().Length -lt 3) { return @('Digite a vara ou o juizado mais frequente.', 'vara') }
    if ($p -eq 3) {
        if ($c.modo_arquivo.IsChecked -and -not $c.timbrado.Text) { return @('Escolha o arquivo do papel timbrado ou marque outra opção.', 'esc_timbrado') }
        if ($c.modo_arquivo.IsChecked -and -not ($estado.jaTem -and $c.timbrado.Text -like 'Manter o papel*') -and -not (Test-Path -LiteralPath $c.timbrado.Text)) { return @('O arquivo do papel timbrado não foi encontrado.', 'esc_timbrado') }
        if (-not $c.cidade.Text.Trim()) { return @('Digite a cidade do escritório.', 'cidade') }
        if (-not $c.uf.SelectedItem) { return @('Escolha o estado do escritório.', 'uf') }
        if ($c.cep.Text.Trim() -and ($c.cep.Text -replace '\D', '').Length -ne 8) { return @('O CEP precisa ter 8 números.', 'cep') }
        if ($c.email.Text.Trim() -and $c.email.Text.Trim() -notmatch '^[^@\s]+@[^@\s]+\.[^@\s]+$') { return @('Confira o e-mail.', 'email') }
    }
    return $null
}

function Coletar {
    $d = [ordered]@{}
    foreach ($k in $textos) { $d[$k] = $c[$k].Text.Trim() }
    foreach ($k in 'oab_uf', 'uf', 'sistema') { $d[$k] = [string]$c[$k].SelectedItem }
    $d.tribunal = $c.tribunal.Text.Trim()
    $d.beneficios = (@($c.beneficios.Children | Where-Object { $_.IsChecked } | ForEach-Object { [string]$_.Content }) -join ', ')
    $modo = 'arquivo'; $arq = $c.timbrado.Text
    if ($c.modo_gerar.IsChecked) { $modo = 'gerar'; $arq = '' }
    elseif ($c.modo_sem.IsChecked) { $modo = 'sem'; $arq = '' }
    elseif ($estado.jaTem -and $arq -like 'Manter o papel*') { $modo = 'manter'; $arq = '' }
    return [ordered]@{
        dados    = $d
        timbrado = [ordered]@{ modo = $modo; arquivo = $arq; logo = $(if ($modo -eq 'gerar') { $c.logo.Text } else { '' }) }
        modelos  = @($estado.modelos)
        baixar   = [bool]$c.baixar.IsChecked
        local    = [bool]($TemEscritorio -and $c.local.IsChecked)
    }
}

function Resumir {
    $r = Coletar; $d = $r.dados
    $papel = switch ($r.timbrado.modo) {
        'arquivo' { ($r.timbrado.arquivo -split '[\\/]')[-1] } 'gerar' { 'montado com os seus dados' } 'manter' { 'o que já está salvo' } default { 'sem papel timbrado' }
    }
    $l = @("$($d.nome), OAB/$($d.oab_uf) $($d.oab_numero)")
    if ($d.escritorio) { $l += "Escritório: $($d.escritorio)" }
    $l += "Cidade: $($d.cidade)/$($d.uf)"
    $l += "Vara mais frequente: $($d.vara)$(if ($d.tribunal) { ', ' + $d.tribunal })"
    if ($d.beneficios) { $l += "Atende: $($d.beneficios)" }
    $l += "Sistema de gestão: $($d.sistema)"
    $l += "Papel timbrado: $papel"
    if ($r.modelos.Count) { $l += "Peças de referência: $($r.modelos.Count)" }
    $c.resumo.Text = $l -join "`n"
}

function Ir([int]$p) {
    $estado.passo = $p
    foreach ($i in 1..4) {
        $c["t$i"].Visibility = $(if ($i -eq $p) { 'Visible' } else { 'Collapsed' })
        $c["p$i"].Foreground = $(if ($i -eq $p) { '#FFFFFF' } else { '#8FA6FF' })
        $c["p$i"].FontWeight = $(if ($i -eq $p) { 'Bold' } else { 'Normal' })
    }
    $c.voltar.IsEnabled = $p -gt 1
    $c.avancar.Content = $(if ($p -eq 4) { 'Instalar' } else { 'Continuar' })
    $c.erro.Text = ''
    $c.rolagem.ScrollToTop()
    if ($p -eq 4) {
        Resumir
        if (-not $estado.mexeuLocal) { $c.local.IsChecked = $TemEscritorio -and ('Nenhum', 'Cortex Escritório' -contains [string]$c.sistema.SelectedItem) }
    }
    $foco = @{ 1 = 'nome'; 2 = 'vara'; 3 = 'modo_arquivo'; 4 = 'avancar' }[$p]
    [void]$c[$foco].Focus()
}

$c.local.Visibility = $(if ($TemEscritorio) { 'Visible' } else { 'Collapsed' })
$c.local.Add_Click({ $estado.mexeuLocal = $true })
$c.esc_timbrado.Add_Click({
    $a = @(Escolher 'Papel timbrado em Word' 'Documento do Word (*.docx;*.dotx)|*.docx;*.dotx' $false)
    if ($a.Count) { $c.timbrado.Text = $a[0]; $c.modo_arquivo.IsChecked = $true; $c.erro.Text = '' }
})
$c.esc_logo.Add_Click({
    $a = @(Escolher 'Logo do escritório' 'Imagem (*.png;*.jpg;*.jpeg)|*.png;*.jpg;*.jpeg' $false)
    if ($a.Count) { $c.logo.Text = $a[0]; $c.modo_gerar.IsChecked = $true; $c.erro.Text = '' }
})
$c.esc_modelos.Add_Click({
    $a = @(Escolher 'Peças de referência' 'Documento do Word (*.docx)|*.docx' $true)
    if ($a.Count) { $estado.modelos = @($a | Select-Object -First 5); Mostrar-Modelos }
})
$c.voltar.Add_Click({ Ir ($estado.passo - 1) })
$c.avancar.Add_Click({
    $e = Validar $estado.passo
    if ($e) { $c.erro.Text = $e[0]; [void]$c[$e[1]].Focus(); $c[$e[1]].BringIntoView(); return }
    if ($estado.passo -lt 4) { Ir ($estado.passo + 1); return }
    $estado.resposta = Coletar
    $j.Close()
})
$j.Add_ContentRendered({ $j.Activate() | Out-Null; [void]$c.nome.Focus() })
Ir 1

if ($FotoEm) {
    # Uso interno: salva a imagem de cada passo para conferência visual, sem interação.
    $j.ShowInTaskbar = $false; $j.WindowStartupLocation = 'Manual'; $j.Left = -4000; $j.Top = 0; $j.Show()
    foreach ($i in 1..4) {
        Ir $i; $j.UpdateLayout(); $j.Dispatcher.Invoke([Action] {}, 'ApplicationIdle')
        $g = $j.Content
        $b = New-Object Windows.Media.Imaging.RenderTargetBitmap ([int]$g.ActualWidth), ([int]$g.ActualHeight), 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)
        $b.Render($g)
        $en = New-Object Windows.Media.Imaging.PngBitmapEncoder
        $en.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($b))
        $fs = [IO.File]::Create((Join-Path $FotoEm "passo$i.png")); $en.Save($fs); $fs.Close()
        $v = Validar $i
        Write-Host "passo $i conteudo=$([int]$c["t$i"].ActualHeight) area=$([int]$c.rolagem.ViewportHeight) validacao=$(if ($v) { $v[0] } else { 'ok' })"
    }
    $estado.resposta = Coletar
    $j.Close()
} else {
    [void]$j.ShowDialog()
}
return $estado.resposta
