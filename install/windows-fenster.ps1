# knowLinked: Einrichtungs-Fenster fuer Windows.
#
# Start per Doppelklick auf knowLinked-einrichten.cmd oder aus einer Kopie des
# Projekts:
#   powershell -ExecutionPolicy Bypass -File install\windows-fenster.ps1
#
# Das Fenster zeigt an und fragt nach dem Ordner. Die Arbeit macht
# install/windows.ps1: Das Fenster startet es als verstecktes Kind, leitet
# dessen Ausgabe in eine Protokolldatei und liest sie mit. Was dabei passiert,
# steht in install/README.md. Es wird nichts ueberschrieben und kein Passwort
# abgefragt.
#
# Hinweis fuer Mitwirkende: Diese Datei enthaelt nur ASCII-Zeichen. Umlaute und
# Anfuehrungszeichen entstehen ueber Variablen ($ae, $oe, $ue, $ss, $an, $ab).
# Alle Texte, die im Fenster stehen, kommen aus der Tabelle $txt; aus der
# Ausgabe von windows.ps1 liest das Fenster nur ASCII-Teile ("== N.", "  + ",
# "  ! "). Kein "exit" im Ablauf, damit auch der Start ueber "irm | iex" geht.
# Gestaltung nach DESIGN.md: Farben, Groessen und Abstaende von dort, Bernstein
# nur am Link und im Zeichen, kein reines Weiss.

param(
    [string]$Ziel = $env:KNOWLINKED_ZIEL,
    # Nur fuer die Pruefung im Repo:
    # -Probe lauf|abbruch|abbruch-spaet|claude: ohne Bedienung durchlaufen (oder gleich
    #   anhalten), das Ergebnis in die Datei -Ergebnis schreiben und das Fenster
    #   schliessen. "claude" drueckt am Ende zusaetzlich den Knopf "Claude oeffnen".
    # -Bilder <Ordner>: jeden Zustand in hell und dunkel als PNG speichern.
    # Dazu fuer die Pruefung: KNOWLINKED_FENSTER_THEMA (hell oder dunkel statt der
    # Einstellung von Windows), KNOWLINKED_OBSIDIAN_JSON und KNOWLINKED_OBSIDIAN_EXE
    # (Ort von obsidian.json und von Obsidian, damit nichts Echtes angefasst wird).
    [string]$Probe = $env:KNOWLINKED_FENSTER_PROBE,
    [string]$Ergebnis = $env:KNOWLINKED_FENSTER_ERGEBNIS,
    [string]$Bilder = $env:KNOWLINKED_FENSTER_BILDER
)

function Start-KnowLinkedFenster {
    param(
        [string]$Ziel,
        [string]$Probe,
        [string]$Ergebnis,
        [string]$Bilder,
        [string]$SkriptOrdner
    )

    $ErrorActionPreference = 'Stop'
    $ProgressPreference = 'SilentlyContinue'

    $ae = [string][char]0xE4
    $oe = [string][char]0xF6
    $ue = [string][char]0xFC
    $ss = [string][char]0xDF
    # PowerShell unterscheidet bei Variablen nicht zwischen Gross und Klein,
    # darum eigene Namen fuer die grossen Umlaute.
    $grossAe = [string][char]0xC4
    $grossOe = [string][char]0xD6
    $an = [string][char]0x201E
    $ab = [string][char]0x201C

    $repo = 'paulybtnr/knowlinked'
    # KNOWLINKED_BASIS_URL ist fuer Tests und fuer Kopien des Projekts (Forks) da:
    # die Adresse, unter der windows.ps1 liegt.
    $basisUrl = "https://raw.githubusercontent.com/$repo/main/install"
    if ($env:KNOWLINKED_BASIS_URL) { $basisUrl = $env:KNOWLINKED_BASIS_URL.TrimEnd('/') }
    $seiteAnleitung = "https://github.com/$repo/blob/main/install/README.md#windows-per-doppelklick"
    $seiteObsidian = 'https://obsidian.md/download'
    $seiteClaude = 'https://claude.com/download'
    # Der Satz, mit dem die Einrichtung in Claude beginnt. Er steht auch in
    # windows.ps1 und in mac.sh.
    $satz = 'richte meinen Studien-Ordner ein'

    $txt = @{
        Fenster           = 'knowLinked einrichten'
        Link              = 'Was genau passiert hier?'
        Knoten            = @{ 1 = 'Studien-Ordner'; 2 = 'Obsidian'; 3 = 'Claude'; 4 = "In Obsidian ${oe}ffnen" }
        Angelegt          = 'angelegt'
        Installiert       = 'installiert'
        SchonDa           = 'war schon da'
        Geoeffnet         = "ge${oe}ffnet"
        NochOffen         = 'noch offen'
        KlickFehlt        = 'ein Klick fehlt noch'
        Uebersprungen     = "${ue}bersprungen"
        LaufNeben         = @{ 1 = 'wird gerade angelegt'; 2 = 'wird gerade installiert'; 3 = 'wird gerade installiert'; 4 = "wird gerade ge${oe}ffnet" }

        StartTitel        = 'knowLinked einrichten'
        Einstieg          = "Dieses Fenster legt deinen Studien-Ordner an und installiert Obsidian und Claude, falls sie noch fehlen. Es ${ue}berschreibt nichts und fragt kein Passwort ab."
        Etikett           = 'Hier entsteht dein Studien-Ordner'
        Aendern           = "${grossAe}ndern"
        OrdnerHinweis     = "Passt meistens so. Du findest ihn sp${ae}ter im Explorer in deinem Benutzerordner."
        OrdnerHinweisFrei = "Du findest ihn sp${ae}ter im Explorer an dieser Stelle."
        Start             = 'Jetzt einrichten'
        StartHinweis      = 'Dauert ein paar Minuten und braucht Internet. Mit dem Klick nimmst du die Nutzungsbedingungen von Obsidian und Claude an.'
        Dialog            = "W${ae}hle den Ordner f${ue}r dein Studium. Du kannst auch einen neuen Ordner anlegen."

        BelegtTitel       = 'In diesem Ordner liegen schon Dateien.'
        BelegtText        = "Damit nichts ${ue}berschrieben wird, braucht knowLinked einen neuen oder leeren Ordner. Deine Dateien bleiben, wie sie sind."
        Vorschlag         = 'Vorschlag: '
        VorschlagNehmen   = 'Vorschlag nehmen'
        AndererOrdner     = "Anderen Ordner w${ae}hlen"

        Vorzeile          = 'Schritt {0} von 4'
        LaufTitel         = @{ 1 = 'Dein Studien-Ordner wird angelegt'; 2 = 'Obsidian wird installiert'; 3 = 'Claude wird installiert'; 4 = "Dein Ordner wird in Obsidian ge${oe}ffnet" }
        LaufText          = 'Das dauert ein bis zwei Minuten. Du musst gerade nichts tun.'
        # Was im laufenden Schritt gerade passiert. {0} ist Obsidian oder Claude.
        Taetigkeit        = @{
            Vorbereiten   = 'Dein Studien-Ordner wird vorbereitet'
            VorlageLaden  = 'Die Vorlage wird geladen'
            Kopieren      = 'Die Vorlage wird in deinen Studien-Ordner kopiert'
            Nachsehen     = "Es wird gepr${ue}ft, ob {0} schon da ist"
            Laden         = '{0} wird geladen'
            Installieren  = '{0} ist geladen und wird eingerichtet'
        }
        LaufHinweis       = "Fragt Windows, ob das Programm etwas ${ae}ndern darf, klick auf ${an}Ja${ab}."
        Abbrechen         = 'Abbrechen'
        WirdAngehalten    = 'Wird angehalten'
        HaltHinweis       = "Der laufende Schritt l${ae}uft noch zu Ende, dann h${ae}lt das Fenster an. Es wird nichts gel${oe}scht."

        FertigTitel       = 'Fertig. So geht es weiter'
        FertigSchonDa     = 'Dein Studien-Ordner ist schon eingerichtet'
        P1Titel           = "Lies in Obsidian die Notiz ${an}Start hier${ab}"
        P1Text            = 'Obsidian zeigt deinen Studien-Ordner schon an.'
        P1KlickTitel      = "${grossOe}ffne deinen Ordner in Obsidian"
        P1KlickText       = "Klick in Obsidian auf ${an}Ordner als Vault ${oe}ffnen${ab} und w${ae}hle den Ordner {0}. Obsidian nennt deinen Studien-Ordner ${an}Vault${ab}."
        P1FehltTitel      = 'Installiere Obsidian'
        P1FehltText       = 'Noch offen. Lade Obsidian von der Download-Seite. Beim ersten Start zeigt es deinen Studien-Ordner.'
        P1FehltTextKlick  = "Noch offen. Lade Obsidian von der Download-Seite. Dann klickst du auf ${an}Ordner als Vault ${oe}ffnen${ab} und w${ae}hlst den Ordner {0}. Obsidian nennt deinen Studien-Ordner ${an}Vault${ab}."
        ObsidianOeffnen   = "Obsidian ${oe}ffnen"
        ObsidianLaden     = 'Obsidian laden'
        P2Titel           = "${grossOe}ffne Claude in deinem Ordner"
        P2Text            = 'Beim ersten Mal meldest du dich an und klickst danach noch einmal hier.'
        P2FehltTitel      = 'Installiere Claude und melde dich an'
        P2FehltText       = "Noch offen. Lade Claude von der Download-Seite. Im Reiter ${an}Code${ab} w${ae}hlst du dann den Ordner {0}."
        P2FehltTextLink   = "Noch offen. Lade Claude und melde dich an. Danach klickst du in ${an}Start hier${ab} auf ${an}Einrichten starten${ab}."
        ClaudeOeffnen     = "Claude ${oe}ffnen"
        ClaudeLaden       = 'Claude laden'
        P3Titel           = "Best${ae}tige den Ordner und dr${ue}ck Enter"
        P3Text            = "Claude fragt, ob es dem Ordner vertrauen darf. Der Satz ${an}$satz${ab} steht schon im Feld. Wenn nicht: Reiter ${an}Code${ab}, Ordner {0} w${ae}hlen, Satz einf${ue}gen."
        SatzKopieren      = 'Satz kopieren'
        Kopiert           = 'Kopiert'
        DeinOrdner        = 'Dein Ordner: '
        Schliessen        = "Schlie${ss}en"

        HaltTitel         = 'Angehalten'
        HaltDa            = 'Schon da: {0}.'
        HaltNichts        = 'Es ist noch nichts angelegt.'
        HaltFehlt         = 'Es fehlt noch: {0}.'
        HaltMehr          = "Es wurde nichts gel${oe}scht. Mit ${an}Weitermachen${ab} geht es an dieser Stelle weiter, auch nach einem neuen Start."
        HaltTeile         = @{ 1 = 'dein Studien-Ordner'; 2 = 'Obsidian'; 3 = 'Claude'; 4 = "das ${grossOe}ffnen in Obsidian" }
        Und               = ' und '
        Weitermachen      = 'Weitermachen'

        FehlerTitel       = 'Das hat nicht geklappt'
        FehlerLaden       = "Die Vorlage f${ue}r deinen Studien-Ordner lie${ss} sich nicht laden. Pr${ue}fe deine Internetverbindung und versuch es noch einmal."
        FehlerSkript      = "Die Einrichtung lie${ss} sich nicht laden. Pr${ue}fe deine Internetverbindung und versuch es noch einmal."
        FehlerSchritt     = 'Die Einrichtung ist bei Schritt {0} von 4 stehen geblieben. Versuch es noch einmal.'
        FehlerPanne       = 'Im Fenster ist ein Fehler aufgetreten. Versuch es noch einmal.'
        FehlerMehr        = "Es wurde nichts ${ue}berschrieben und nichts gel${oe}scht."
        Nochmal           = 'Noch einmal versuchen'
        Protokoll         = 'Protokoll zeigen'
        KeinFenster       = "Das Fenster lie${ss} sich nicht ${oe}ffnen."
    }

    # Die Angabe in Prozent ist geschaetzt: So viele Sekunden braucht ein Schritt
    # ungefaehr, bis die Anzeige bei 90 Prozent steht. Danach steigt sie immer
    # langsamer, 100 Prozent zeigt sie erst, wenn der Schritt fertig ist. Echte
    # Zwischenstaende aus der Ausgabe heben sie an (Set-Zwischenstand). Schritt 4
    # ist sofort vorbei und bekommt keine Angabe.
    $schrittDauer = @{ 1 = 20; 2 = 60; 3 = 90 }

    $farben = @{
        dunkel = @{ Grund = '#15161c'; Flaeche = '#1f2129'; Buehne = '#1c1d24'; Linie = '#3a3d49'; Text = '#e7e2d7'; Leise = '#b9b4a8'; Akzent = '#f0b860'; Glut = '#33e7e2d7'; MarkeAkzent = '#f0b860' }
        hell   = @{ Grund = '#ece5d8'; Flaeche = '#f3ede2'; Buehne = '#e3dbcc'; Linie = '#b9ae9a'; Text = '#24232b'; Leise = '#4f4b55'; Akzent = '#7a4208'; Glut = '#2e24232b'; MarkeAkzent = '#a05a0c' }
    }

    # Die Wortmarke: die Pfaddaten aus website/wortmarke-dunkel.svg. Die
    # Pruefung im Repo vergleicht sie mit der Datei.
    $markeSchrift = 'M74 835V35H236V465H284L452 235H624V241L419 515L648 829V835H459L284 585H236V835ZM734 835V235H884V325H908Q926 280 963.5 250.0Q1001 220 1074 220Q1174 220 1224.0 283.0Q1274 346 1274 454V835H1112V481Q1112 419 1090.0 385.5Q1068 352 1018 352Q960 352 928.0 397.5Q896 443 896 511V835ZM1670 850Q1521 850 1447.5 764.5Q1374 679 1374 535Q1374 391 1447.5 305.5Q1521 220 1670 220Q1819 220 1892.5 305.5Q1966 391 1966 535Q1966 679 1892.5 764.5Q1819 850 1670 850ZM1670 742Q1736.4 742.0 1767.2 690.0Q1798 638 1798.0 534.5Q1798 431 1767.2 379.5Q1736.4 328.0 1670 328Q1603.6 328.0 1572.8 379.5Q1542 431 1542.0 534.5Q1542 638 1572.8 690.0Q1603.6 742.0 1670 742ZM2129 835 2038 236V235H2188L2259 715H2283L2366 235H2624L2707 715H2731L2802 235H2942V236L2851 835H2587L2502 352H2478L2393 835ZM4392.0 835V55H4560.0V703H4886.0V835ZM4990.0 835V235H5152.0V835ZM5071.0 166Q5028.0 166 5006.0 143.5Q4984.0 121 4984.0 85Q4984.0 49 5006.0 26.5Q5028.0 4 5071.0 4Q5114.0 4 5136.0 26.5Q5158.0 49 5158.0 85Q5158.0 121 5136.0 143.5Q5114.0 166 5071.0 166ZM5300.0 835V235H5450.0V325H5474.0Q5492.0 280 5529.5 250.0Q5567.0 220 5640.0 220Q5740.0 220 5790.0 283.0Q5840.0 346 5840.0 454V835H5678.0V481Q5678.0 419 5656.0 385.5Q5634.0 352 5584.0 352Q5526.0 352 5494.0 397.5Q5462.0 443 5462.0 511V835ZM5980.0 835V35H6142.0V465H6190.0L6358.0 235H6530.0V241L6325.0 515L6554.0 829V835H6365.0L6190.0 585H6142.0V835ZM6861.0 850Q6719.0 850 6644.5 765.0Q6570.0 680 6570.0 534Q6570.0 436 6603.5 366.0Q6637.0 296 6701.5 258.0Q6766.0 220 6859.0 220Q6993.0 220 7064.5 301.0Q7136.0 382 7136.0 539V573H6728.0Q6733.0 649 6767.5 692.5Q6802.0 736 6861.0 736Q6908.0 736 6936.5 708.0Q6965.0 680 6974.0 643H7128.0Q7119.0 698 7088.0 745.0Q7057.0 792 7001.0 821.0Q6945.0 850 6861.0 850ZM6728.0 471H6978.0Q6974.0 403 6944.0 365.5Q6914.0 328 6858.0 328Q6803.0 328 6769.5 363.5Q6736.0 399 6728.0 471ZM7440.0 847Q7358.0 847 7305.0 806.5Q7252.0 766 7226.0 695.0Q7200.0 624 7200.0 534Q7200.0 441 7226.5 371.0Q7253.0 301 7306.5 262.0Q7360.0 223 7440.0 223Q7499.0 223 7536.5 244.0Q7574.0 265 7596.0 301H7620.0V35H7782.0V835H7632.0V757H7608.0Q7587.0 795 7547.0 821.0Q7507.0 847 7440.0 847ZM7486.0 733Q7547.0 733 7583.5 679.5Q7620.0 626 7620.0 535Q7620.0 443 7583.5 390.0Q7547.0 337 7486.0 337Q7431.0 337 7399.5 386.5Q7368.0 436 7368.0 535Q7368.0 634 7399.5 683.5Q7431.0 733 7486.0 733Z'
    $markeKante = 'M3173 580L3979 394'

    $xamlKnopf = @'
<ControlTemplate TargetType="Button">
  <Grid>
    __HOF__
    <Border x:Name="Rand" CornerRadius="__RADIUS__" Background="{TemplateBinding Background}" BorderBrush="{TemplateBinding BorderBrush}" BorderThickness="{TemplateBinding BorderThickness}" Padding="{TemplateBinding Padding}">
      <ContentPresenter HorizontalAlignment="Center" VerticalAlignment="Center"/>
    </Border>
  </Grid>
  <ControlTemplate.Triggers>
    __HOFAN__
    <Trigger Property="IsPressed" Value="True"><Setter TargetName="Rand" Property="Opacity" Value="0.86"/></Trigger>
    <Trigger Property="IsEnabled" Value="False"><Setter TargetName="Rand" Property="Opacity" Value="0.55"/></Trigger>
  </ControlTemplate.Triggers>
</ControlTemplate>
'@
    $xamlHof = '<Border x:Name="Hof" Margin="-8" CornerRadius="32" Background="{DynamicResource Glut}" Opacity="0"/>'
    $xamlHofAn = '<Trigger Property="IsMouseOver" Value="True"><Setter TargetName="Hof" Property="Opacity" Value="1"/></Trigger>'
    $knopfHaupt = $xamlKnopf.Replace('__HOF__', $xamlHof).Replace('__HOFAN__', $xamlHofAn).Replace('__RADIUS__', '24')
    $knopfZweit = $xamlKnopf.Replace('__HOF__', '').Replace('__HOFAN__', '').Replace('__RADIUS__', '24')
    $knopfKlein = $xamlKnopf.Replace('__HOF__', '').Replace('__HOFAN__', '').Replace('__RADIUS__', '22')

    $xamlHofKnoten = '<Ellipse x:Name="K__N__Hof" Grid.Row="__R__" Margin="-6" Fill="{DynamicResource Glut}" Visibility="Collapsed"/>'
    $xamlKante = '<Rectangle Grid.Row="__R__" Width="2" Margin="17,0,0,0" HorizontalAlignment="Left" Fill="{DynamicResource Linie}"/>'
    $xamlKnoten = @'
<Ellipse x:Name="K__N__Kreis" Grid.Row="__R__" Stroke="{DynamicResource Linie}" StrokeThickness="2" Fill="Transparent"/>
<TextBlock x:Name="K__N__Zahl" Grid.Row="__R__" Text="__N__" FontSize="15" FontWeight="SemiBold" HorizontalAlignment="Center" VerticalAlignment="Center"/>
<Viewbox x:Name="K__N__Haken" Grid.Row="__R__" Width="20" Height="20" Visibility="Collapsed">
  <Canvas Width="24" Height="24">
    <Path Data="M6,12.5 L10,16.5 L18,7.5" Stroke="{DynamicResource Buehne}" StrokeThickness="3" StrokeStartLineCap="Round" StrokeEndLineCap="Round" StrokeLineJoin="Round"/>
  </Canvas>
</Viewbox>
<StackPanel Grid.Row="__R__" Grid.Column="2" VerticalAlignment="Center">
  <TextBlock x:Name="K__N__Name" FontSize="15" FontWeight="SemiBold" LineHeight="18.75" LineStackingStrategy="BlockLineHeight" Foreground="{DynamicResource Leise}"/>
  <TextBlock x:Name="K__N__Neben" FontSize="13" LineHeight="16.25" LineStackingStrategy="BlockLineHeight" Foreground="{DynamicResource Leise}" TextWrapping="Wrap" Visibility="Collapsed"/>
</StackPanel>
'@
    $xamlPunkt = @'
<Grid Margin="0,24,0,0">
  <Grid.ColumnDefinitions>
    <ColumnDefinition Width="36"/><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/><ColumnDefinition Width="16"/><ColumnDefinition Width="Auto"/>
  </Grid.ColumnDefinitions>
  <Ellipse Width="36" Height="36" Stroke="{DynamicResource Linie}" StrokeThickness="2" VerticalAlignment="Center"/>
  <TextBlock Text="__N__" FontSize="15" FontWeight="SemiBold" HorizontalAlignment="Center" VerticalAlignment="Center"/>
  <StackPanel Grid.Column="2" VerticalAlignment="Center">
    <TextBlock x:Name="P__N__Titel" FontSize="17" FontWeight="SemiBold" LineHeight="22.1" LineStackingStrategy="BlockLineHeight" TextWrapping="Wrap"/>
    <TextBlock x:Name="P__N__Text" Style="{StaticResource KleinLeise}" Margin="0,2,0,0"/>
  </StackPanel>
  <Button x:Name="BtnP__N__" Grid.Column="4" VerticalAlignment="Center" Style="{StaticResource __STIL__}"/>
</Grid>
'@

    $xamlFenster = @'
<Window xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation"
        xmlns:x="http://schemas.microsoft.com/winfx/2006/xaml"
        SizeToContent="WidthAndHeight" ResizeMode="CanMinimize" WindowStartupLocation="CenterScreen"
        UseLayoutRounding="True" SnapsToDevicePixels="True"
        FontFamily="Segoe UI" FontSize="17"
        Background="{DynamicResource Grund}" Foreground="{DynamicResource Text}">
  <Window.Resources>
    <SolidColorBrush x:Key="Grund" Color="#15161c"/>
    <SolidColorBrush x:Key="Flaeche" Color="#1f2129"/>
    <SolidColorBrush x:Key="Buehne" Color="#1c1d24"/>
    <SolidColorBrush x:Key="Linie" Color="#3a3d49"/>
    <SolidColorBrush x:Key="Text" Color="#e7e2d7"/>
    <SolidColorBrush x:Key="Leise" Color="#b9b4a8"/>
    <SolidColorBrush x:Key="Akzent" Color="#f0b860"/>
    <SolidColorBrush x:Key="Glut" Color="#33e7e2d7"/>
    <SolidColorBrush x:Key="MarkeAkzent" Color="#f0b860"/>

    <Style x:Key="Titel" TargetType="TextBlock">
      <Setter Property="FontSize" Value="28"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="LineHeight" Value="33.6"/>
      <Setter Property="LineStackingStrategy" Value="BlockLineHeight"/>
      <Setter Property="TextWrapping" Value="Wrap"/>
    </Style>
    <Style x:Key="Fliess" TargetType="TextBlock">
      <Setter Property="FontSize" Value="17"/>
      <Setter Property="LineHeight" Value="25.5"/>
      <Setter Property="LineStackingStrategy" Value="BlockLineHeight"/>
      <Setter Property="TextWrapping" Value="Wrap"/>
    </Style>
    <Style x:Key="Klein" TargetType="TextBlock">
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="LineHeight" Value="21.75"/>
      <Setter Property="LineStackingStrategy" Value="BlockLineHeight"/>
      <Setter Property="TextWrapping" Value="Wrap"/>
    </Style>
    <Style x:Key="KleinLeise" TargetType="TextBlock" BasedOn="{StaticResource Klein}">
      <Setter Property="Foreground" Value="{DynamicResource Leise}"/>
    </Style>
    <Style x:Key="Etikett" TargetType="TextBlock">
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
    </Style>

    <Style x:Key="KnopfZweit" TargetType="Button">
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="MinHeight" Value="44"/>
      <Setter Property="Padding" Value="24,0"/>
      <Setter Property="Foreground" Value="{DynamicResource Text}"/>
      <Setter Property="Background" Value="Transparent"/>
      <Setter Property="BorderBrush" Value="{DynamicResource Linie}"/>
      <Setter Property="BorderThickness" Value="1"/>
      <Setter Property="Template"><Setter.Value>__KNOPF_ZWEIT__</Setter.Value></Setter>
      <Style.Triggers>
        <Trigger Property="IsMouseOver" Value="True"><Setter Property="BorderBrush" Value="{DynamicResource Text}"/></Trigger>
      </Style.Triggers>
    </Style>
    <Style x:Key="KnopfZweitMittel" TargetType="Button" BasedOn="{StaticResource KnopfZweit}">
      <Setter Property="MinWidth" Value="158"/>
      <Setter Property="Padding" Value="16,0"/>
    </Style>
    <Style x:Key="KnopfZweitHoch" TargetType="Button" BasedOn="{StaticResource KnopfZweit}">
      <Setter Property="MinHeight" Value="48"/>
    </Style>
    <Style x:Key="KnopfKlein" TargetType="Button" BasedOn="{StaticResource KnopfZweit}">
      <Setter Property="Padding" Value="16,0"/>
      <Setter Property="Template"><Setter.Value>__KNOPF_KLEIN__</Setter.Value></Setter>
    </Style>
    <Style x:Key="KnopfHaupt" TargetType="Button">
      <Setter Property="FontSize" Value="17"/>
      <Setter Property="FontWeight" Value="SemiBold"/>
      <Setter Property="MinHeight" Value="48"/>
      <Setter Property="Padding" Value="24,0"/>
      <Setter Property="Foreground" Value="{DynamicResource Grund}"/>
      <Setter Property="Background" Value="{DynamicResource Text}"/>
      <Setter Property="BorderThickness" Value="0"/>
      <Setter Property="Template"><Setter.Value>__KNOPF_HAUPT__</Setter.Value></Setter>
    </Style>
    <Style x:Key="KnopfHauptMittel" TargetType="Button" BasedOn="{StaticResource KnopfHaupt}">
      <Setter Property="FontSize" Value="15"/>
      <Setter Property="MinHeight" Value="44"/>
      <Setter Property="MinWidth" Value="158"/>
      <Setter Property="Padding" Value="18,0"/>
    </Style>
  </Window.Resources>

  <Grid x:Name="Flaeche" Width="840" MinHeight="540" Background="{DynamicResource Grund}">
    <Grid.ColumnDefinitions>
      <ColumnDefinition Width="248"/>
      <ColumnDefinition Width="*"/>
    </Grid.ColumnDefinitions>

    <Border Grid.Column="0" Background="{DynamicResource Buehne}" BorderBrush="{DynamicResource Linie}" BorderThickness="0,0,1,0" Padding="24,32,24,24">
      <DockPanel>
        <Viewbox x:Name="Marke" DockPanel.Dock="Top" Height="19" HorizontalAlignment="Left" Stretch="Uniform">
          <Canvas Width="7712" Height="852">
            <Path Data="F1 __MARKE_SCHRIFT__" Fill="{DynamicResource Text}">
              <Path.RenderTransform><TranslateTransform X="-72" Y="0"/></Path.RenderTransform>
            </Path>
            <Path Data="__MARKE_KANTE__" Stroke="{DynamicResource Leise}" StrokeThickness="93" StrokeStartLineCap="Round" StrokeEndLineCap="Round"/>
            <Ellipse Canvas.Left="3030.4" Canvas.Top="437.4" Width="285.2" Height="285.2" Fill="{DynamicResource Text}"/>
            <Ellipse Canvas.Left="3805.4" Canvas.Top="220.4" Width="347.2" Height="347.2" Fill="{DynamicResource MarkeAkzent}"/>
          </Canvas>
        </Viewbox>
        <TextBlock DockPanel.Dock="Bottom" FontSize="15"><Hyperlink x:Name="LinkWas" Foreground="{DynamicResource Akzent}"/></TextBlock>
        <Grid Margin="0,48,0,0" VerticalAlignment="Top">
          <Grid.RowDefinitions>
            <RowDefinition Height="36"/><RowDefinition Height="24"/><RowDefinition Height="36"/><RowDefinition Height="24"/><RowDefinition Height="36"/><RowDefinition Height="24"/><RowDefinition Height="36"/>
          </Grid.RowDefinitions>
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="36"/><ColumnDefinition Width="12"/><ColumnDefinition Width="*"/>
          </Grid.ColumnDefinitions>
          __SCHRITTE__
        </Grid>
      </DockPanel>
    </Border>

    <Grid Grid.Column="1" Margin="32">
      <DockPanel x:Name="SeiteOrdner">
        <Grid DockPanel.Dock="Bottom">
          <StackPanel x:Name="UntenStart">
            <Button x:Name="BtnStart" Style="{StaticResource KnopfHaupt}" HorizontalAlignment="Left"/>
            <TextBlock x:Name="TxtStartHinweis" Style="{StaticResource KleinLeise}" Margin="0,12,0,0"/>
          </StackPanel>
          <StackPanel x:Name="UntenBelegt" Orientation="Horizontal" Visibility="Collapsed">
            <Button x:Name="BtnVorschlag" Style="{StaticResource KnopfHaupt}"/>
            <Button x:Name="BtnAnderer" Style="{StaticResource KnopfZweitHoch}" Margin="16,0,0,0"/>
          </StackPanel>
        </Grid>
        <StackPanel>
          <TextBlock x:Name="TxtStartTitel" Style="{StaticResource Titel}"/>
          <TextBlock x:Name="TxtEinstieg" Style="{StaticResource Fliess}" Margin="0,12,0,0"/>
          <TextBlock x:Name="TxtEtikett" Style="{StaticResource Etikett}" Margin="0,24,0,0"/>
          <Border x:Name="Feld" Margin="0,8,0,0" MinHeight="52" CornerRadius="14" BorderThickness="1" Padding="16,4,4,4" BorderBrush="{DynamicResource Linie}" Background="{DynamicResource Flaeche}">
            <DockPanel>
              <Button x:Name="BtnAendern" DockPanel.Dock="Right" VerticalAlignment="Center" Style="{StaticResource KnopfKlein}"/>
              <TextBlock x:Name="TxtPfad" FontFamily="Consolas" FontSize="15" TextWrapping="Wrap" VerticalAlignment="Center" Margin="0,0,12,0"/>
            </DockPanel>
          </Border>
          <TextBlock x:Name="TxtOrdnerHinweis" Style="{StaticResource KleinLeise}" Margin="0,8,0,0"/>
          <Grid x:Name="Meldung" Margin="0,24,0,0" Visibility="Collapsed">
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="36"/><ColumnDefinition Width="16"/><ColumnDefinition Width="*"/>
            </Grid.ColumnDefinitions>
            <Ellipse Width="36" Height="36" VerticalAlignment="Top" Stroke="{DynamicResource Text}" StrokeThickness="2"/>
            <TextBlock Text="!" Height="36" Padding="0,6,0,0" FontSize="17" FontWeight="SemiBold" HorizontalAlignment="Center" VerticalAlignment="Top"/>
            <StackPanel Grid.Column="2">
              <TextBlock x:Name="TxtBelegtTitel" Style="{StaticResource Fliess}" FontWeight="SemiBold"/>
              <TextBlock x:Name="TxtBelegtText" Style="{StaticResource KleinLeise}" Margin="0,4,0,0"/>
            </StackPanel>
          </Grid>
          <TextBlock x:Name="TxtVorschlag" Style="{StaticResource Klein}" Margin="52,24,0,0" Visibility="Collapsed"><Run x:Name="RunVorschlagVor"/><Run x:Name="RunVorschlagPfad" FontFamily="Consolas"/></TextBlock>
        </StackPanel>
      </DockPanel>

      <DockPanel x:Name="SeiteLauf" Visibility="Collapsed">
        <Button x:Name="BtnAbbrechen" DockPanel.Dock="Bottom" HorizontalAlignment="Right" Style="{StaticResource KnopfZweit}"/>
        <StackPanel>
          <TextBlock x:Name="TxtVorzeile" FontSize="15" FontWeight="SemiBold" Margin="0,0,0,4" Foreground="{DynamicResource Leise}"/>
          <TextBlock x:Name="TxtLaufTitel" Style="{StaticResource Titel}"/>
          <TextBlock x:Name="TxtLaufText" Style="{StaticResource Fliess}" Margin="0,12,0,0"/>
          <Grid Margin="0,16,0,0">
            <Grid.ColumnDefinitions>
              <ColumnDefinition Width="*"/><ColumnDefinition Width="64"/>
            </Grid.ColumnDefinitions>
            <Border Height="4" VerticalAlignment="Center" CornerRadius="2" ClipToBounds="True" Background="{DynamicResource Linie}">
              <Rectangle x:Name="BalkenStueck" Width="180" Height="4" RadiusX="2" RadiusY="2" HorizontalAlignment="Left" Fill="{DynamicResource Text}">
                <Rectangle.RenderTransform><TranslateTransform X="116" Y="0"/></Rectangle.RenderTransform>
              </Rectangle>
            </Border>
            <TextBlock x:Name="TxtProzent" Grid.Column="1" Style="{StaticResource Klein}" FontWeight="SemiBold" TextAlignment="Right"/>
          </Grid>
          <TextBlock x:Name="TxtTaetigkeit" Style="{StaticResource Klein}" Margin="0,8,0,0"/>
          <TextBlock x:Name="TxtLaufHinweis" Style="{StaticResource KleinLeise}" Margin="0,16,0,0"/>
        </StackPanel>
      </DockPanel>

      <DockPanel x:Name="SeiteFertig" Visibility="Collapsed">
        <Grid DockPanel.Dock="Bottom">
          <Grid.ColumnDefinitions>
            <ColumnDefinition Width="*"/><ColumnDefinition Width="Auto"/>
          </Grid.ColumnDefinitions>
          <TextBlock Style="{StaticResource KleinLeise}" VerticalAlignment="Center" Margin="0,0,16,0"><Run x:Name="RunOrdnerVor"/><Run x:Name="RunOrdnerPfad" FontFamily="Consolas"/></TextBlock>
          <Button x:Name="BtnSchliessen" Grid.Column="1" Style="{StaticResource KnopfZweit}"/>
        </Grid>
        <StackPanel>
          <TextBlock x:Name="TxtFertigTitel" Style="{StaticResource Titel}"/>
          __PUNKTE__
        </StackPanel>
      </DockPanel>

      <DockPanel x:Name="SeiteMeldung" Visibility="Collapsed">
        <StackPanel DockPanel.Dock="Bottom" Orientation="Horizontal">
          <Button x:Name="BtnNochmal" Style="{StaticResource KnopfHaupt}"/>
          <Button x:Name="BtnMeldungZu" Style="{StaticResource KnopfZweitHoch}" Margin="16,0,0,0"/>
        </StackPanel>
        <StackPanel>
          <TextBlock x:Name="TxtMeldungTitel" Style="{StaticResource Titel}"/>
          <TextBlock x:Name="TxtMeldungText" Style="{StaticResource Fliess}" Margin="0,12,0,0"/>
          <TextBlock x:Name="TxtMeldungMehr" Style="{StaticResource KleinLeise}" Margin="0,16,0,0"/>
          <TextBlock x:Name="TxtProtokoll" FontSize="15" Margin="0,16,0,0"><Hyperlink x:Name="LinkProtokoll" Foreground="{DynamicResource Akzent}"/></TextBlock>
        </StackPanel>
      </DockPanel>
    </Grid>
  </Grid>
</Window>
'@

    # Zustand des Fensters. Die Funktionen unten aendern nur Felder dieser
    # Tabelle, darum sehen auch die Ereignisse des Fensters denselben Stand.
    $st = @{
        Ziel = ''; Vorgabe = ''; Zustand = 'start'; Thema = 'hell'; Vorschlag = ''
        Knoten = @{}; Apps = @{}; Oeffnen = ''; SchonDa = $false; OhneApps = $false
        StartGeklickt = $false; AbbruchGewuenscht = $false; Angehalten = $false
        FertigGesehen = $false; SkriptSchritt = 0; Skript = ''; LaufOrdner = ''
        Protokoll = ''; FehlerDatei = ''; HaltDatei = ''; LaufNr = 0
        Kind = $null; Strom = $null; Rest = ''; Uhr = $null; JsonAngelegt = $false
        Fehlertext = ''; Gemeldet = $false; Start = 'Normal'; ClaudeWeg = ''
        # Fortschritt: der Schritt, zu dem die Angabe gehoert, ihr Stand, die Zeit
        # seit Beginn und der Vorsprung in Sekunden durch echte Zwischenstaende.
        AnzeigeSchritt = 0; Prozent = 0; Takt = (New-Object Diagnostics.Stopwatch); Vorsprung = 0.0
        Zeilen = (New-Object 'System.Collections.Generic.Queue[string]')
        # Nur fuer die Pruefung im Repo: alle gezeigten Werte je Schritt.
        ProzentVerlauf = @{}; TaetigkeitVerlauf = @{}
    }
    $ui = @{}
    $win = $null
    $latin = [Text.Encoding]::GetEncoding(28591)

    function Sicht([bool]$An) {
        if ($An) { return [Windows.Visibility]::Visible }
        return [Windows.Visibility]::Collapsed
    }

    function Get-Thema {
        if (($env:KNOWLINKED_FENSTER_THEMA -eq 'hell') -or ($env:KNOWLINKED_FENSTER_THEMA -eq 'dunkel')) {
            return $env:KNOWLINKED_FENSTER_THEMA
        }
        try {
            $wert = (Get-ItemProperty -LiteralPath 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Themes\Personalize' -Name 'AppsUseLightTheme' -ErrorAction Stop).AppsUseLightTheme
            if ($wert -eq 0) { return 'dunkel' }
        }
        catch { }
        return 'hell'
    }

    # Dunkle Titelleiste, wenn Windows das kann. Geht es nicht, bleibt sie hell.
    function Set-Titelleiste([bool]$Dunkel) {
        try {
            if (-not ('KnowLinked.Fenster.Dwm' -as [type])) {
                Add-Type -Namespace 'KnowLinked.Fenster' -Name 'Dwm' -MemberDefinition '[DllImport("dwmapi.dll")] public static extern int DwmSetWindowAttribute(IntPtr fenster, int merkmal, ref int wert, int groesse);'
            }
            $griff = (New-Object Windows.Interop.WindowInteropHelper $win).Handle
            if ($griff -eq [IntPtr]::Zero) { return }
            [int]$wert = 0
            if ($Dunkel) { $wert = 1 }
            $antwort = [KnowLinked.Fenster.Dwm]::DwmSetWindowAttribute($griff, 20, [ref]$wert, 4)
            if ($antwort -ne 0) { [void][KnowLinked.Fenster.Dwm]::DwmSetWindowAttribute($griff, 19, [ref]$wert, 4) }
        }
        catch { }
    }

    function Set-Thema([string]$Name) {
        $st.Thema = $Name
        $werte = $farben[$Name]
        foreach ($schluessel in @($werte.Keys)) {
            # ::new statt New-Object: New-Object liefert das Objekt in einer Huelle
            # von PowerShell, und die landet sonst so in den Ressourcen.
            $pinsel = [Windows.Media.SolidColorBrush]::new([Windows.Media.ColorConverter]::ConvertFromString($werte[$schluessel]))
            $pinsel.Freeze()
            $win.Resources.Remove($schluessel)
            $win.Resources.Add($schluessel, $pinsel)
        }
        # Fokusring wie auf der Website: 3 Punkte in Textfarbe, 3 Punkte Abstand.
        $fokus = @{}
        foreach ($rundung in '4', '28', '30') {
            $fokus[$rundung] = [Windows.Markup.XamlReader]::Parse('<Style xmlns="http://schemas.microsoft.com/winfx/2006/xaml/presentation" TargetType="Control"><Setter Property="Template"><Setter.Value><ControlTemplate><Border Margin="-6" CornerRadius="' + $rundung + '" BorderThickness="3" BorderBrush="' + $werte.Text + '"/></ControlTemplate></Setter.Value></Setter></Style>')
        }
        foreach ($schild in @($ui.Keys)) {
            $teil = $ui[$schild]
            if ($teil -is [Windows.Documents.Hyperlink]) { $teil.FocusVisualStyle = $fokus['4'] }
            elseif ($schild -eq 'BtnAendern') { $teil.FocusVisualStyle = $fokus['28'] }
            elseif ($teil -is [Windows.Controls.Button]) { $teil.FocusVisualStyle = $fokus['30'] }
        }
        Set-Titelleiste ($Name -eq 'dunkel')
    }

    # Das Icon der Titelleiste: das Zeichen, wie website/favicon.svg.
    function New-Icon {
        $bild = New-Object Windows.Media.DrawingVisual
        $stift = $bild.RenderOpen()
        $stift.PushTransform((New-Object Windows.Media.ScaleTransform 2, 2))
        $grund = New-Object Windows.Media.SolidColorBrush ([Windows.Media.ColorConverter]::ConvertFromString('#15161c'))
        $hell = New-Object Windows.Media.SolidColorBrush ([Windows.Media.ColorConverter]::ConvertFromString('#e7e2d7'))
        $bernstein = New-Object Windows.Media.SolidColorBrush ([Windows.Media.ColorConverter]::ConvertFromString('#f0b860'))
        $stift.DrawRoundedRectangle($grund, $null, (New-Object Windows.Rect 0, 0, 32, 32), 7, 7)
        $linie = New-Object Windows.Media.Pen $hell, 3.2
        $linie.StartLineCap = 'Round'
        $linie.EndLineCap = 'Round'
        $linie.LineJoin = 'Round'
        $stift.DrawGeometry($null, $linie, [Windows.Media.Geometry]::Parse('M10 21.5L21.5 11'))
        $stift.DrawEllipse($hell, $null, (New-Object Windows.Point 9.6, 21.8), 4.4, 4.4)
        $stift.DrawEllipse($bernstein, $null, (New-Object Windows.Point 21.8, 10.6), 6, 6)
        $stift.Pop()
        $stift.Close()
        $raster = New-Object Windows.Media.Imaging.RenderTargetBitmap 64, 64, 96, 96, ([Windows.Media.PixelFormats]::Pbgra32)
        $raster.Render($bild)
        $kodierer = New-Object Windows.Media.Imaging.PngBitmapEncoder
        $kodierer.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($raster))
        $speicher = New-Object IO.MemoryStream
        $kodierer.Save($speicher)
        $speicher.Position = 0
        return [Windows.Media.Imaging.BitmapFrame]::Create($speicher, [Windows.Media.Imaging.BitmapCreateOptions]::None, [Windows.Media.Imaging.BitmapCacheOption]::OnLoad)
    }

    # Knoten der Schiene: offen (Ring mit Nummer), laeuft (gefuellt mit Hof),
    # fertig (gefuellt mit Haken), hinweis (Ring in Textfarbe mit "!").
    function Set-Knoten([int]$Nr, [string]$Art, [string]$Zusatz) {
        $st.Knoten[$Nr] = @{ Art = $Art; Zusatz = $Zusatz }
        $kreis = $ui["K${Nr}Kreis"]
        $zahl = $ui["K${Nr}Zahl"]
        $name = $ui["K${Nr}Name"]
        $nebenzeile = $ui["K${Nr}Neben"]
        $form = [Windows.Shapes.Shape]
        $schrift = [Windows.Controls.TextBlock]
        $gefuellt = ($Art -eq 'laeuft') -or ($Art -eq 'fertig')
        if ($gefuellt) { $kreis.SetResourceReference($form::FillProperty, 'Text') }
        else { $kreis.Fill = [Windows.Media.Brushes]::Transparent }
        if ($Art -eq 'offen') { $kreis.SetResourceReference($form::StrokeProperty, 'Linie') }
        else { $kreis.SetResourceReference($form::StrokeProperty, 'Text') }
        if ($Art -eq 'hinweis') { $zahl.Text = '!'; $zahl.FontSize = 17 }
        else { $zahl.Text = [string]$Nr; $zahl.FontSize = 15 }
        if ($Art -eq 'laeuft') { $zahl.SetResourceReference($schrift::ForegroundProperty, 'Buehne') }
        else { $zahl.SetResourceReference($schrift::ForegroundProperty, 'Text') }
        $zahl.Visibility = Sicht ($Art -ne 'fertig')
        $ui["K${Nr}Haken"].Visibility = Sicht ($Art -eq 'fertig')
        $ui["K${Nr}Hof"].Visibility = Sicht ($Art -eq 'laeuft')
        if ($Art -eq 'offen') { $name.SetResourceReference($schrift::ForegroundProperty, 'Leise') }
        else { $name.SetResourceReference($schrift::ForegroundProperty, 'Text') }
        $nebenzeile.Text = $Zusatz
        $nebenzeile.Visibility = Sicht (-not [string]::IsNullOrEmpty($Zusatz))
    }

    function Reset-Knoten {
        foreach ($nr in 1..4) { Set-Knoten $nr 'offen' '' }
    }

    function Set-Balken([bool]$An) {
        $weg = $ui.BalkenStueck.RenderTransform
        $merkmal = [Windows.Media.TranslateTransform]::XProperty
        if ($An -and (-not $Bilder) -and [Windows.SystemParameters]::ClientAreaAnimation) {
            $lauf = New-Object Windows.Media.Animation.DoubleAnimation
            $lauf.From = -180
            $lauf.To = 464
            $lauf.Duration = New-Object Windows.Duration ([TimeSpan]::FromSeconds(1.6))
            $lauf.RepeatBehavior = [Windows.Media.Animation.RepeatBehavior]::Forever
            $weg.BeginAnimation($merkmal, $lauf)
        }
        else {
            $weg.BeginAnimation($merkmal, $null)
            $weg.X = 116
        }
    }

    # ---- Fortschritt in Prozent -----------------------------------------

    function Set-Prozent([int]$Wert) {
        $st.Prozent = $Wert
        $ui.TxtProzent.Text = [string]$Wert + [char]0xA0 + '%'
        $st.ProzentVerlauf[$st.AnzeigeSchritt] += @($Wert)
    }

    function Set-Taetigkeit([string]$Name) {
        $app = 'Obsidian'
        if ($st.AnzeigeSchritt -eq 3) { $app = 'Claude' }
        $ui.TxtTaetigkeit.Text = ($txt.Taetigkeit[$Name] -f $app)
        $st.TaetigkeitVerlauf[$st.AnzeigeSchritt] += @($Name)
    }

    # Beginnt die Anzeige fuer einen Schritt. Meldet windows.ps1 denselben
    # Schritt noch einmal, laeuft sie weiter und faengt nicht von vorn an.
    function Start-Fortschritt([int]$Nr) {
        if ($st.AnzeigeSchritt -eq $Nr) { return }
        $st.AnzeigeSchritt = $Nr
        $st.Prozent = 0
        $st.Vorsprung = 0.0
        $st.Takt.Restart()
        $mitAngabe = $schrittDauer.ContainsKey($Nr)
        # Hidden statt Collapsed: Der Balken behaelt seine Breite und Hoehe.
        if ($mitAngabe) { $ui.TxtProzent.Visibility = [Windows.Visibility]::Visible }
        else { $ui.TxtProzent.Visibility = [Windows.Visibility]::Hidden }
        $ui.TxtTaetigkeit.Visibility = Sicht $mitAngabe
        if (-not $mitAngabe) { return }
        $st.ProzentVerlauf[$Nr] = @()
        $st.TaetigkeitVerlauf[$Nr] = @()
        Set-Prozent 0
        if ($Nr -eq 1) { Set-Taetigkeit 'Vorbereiten' } else { Set-Taetigkeit 'Nachsehen' }
    }

    # Gleichmaessig bis 90, danach immer langsamer auf 99 zu, nie darueber.
    function Get-Schaetzung([double]$Sekunden, [double]$Dauer) {
        $anteil = $Sekunden / $Dauer
        if ($anteil -le 1) { $wert = 90 * $anteil }
        else { $wert = 90 + 9 * (1 - [Math]::Exp(1 - $anteil)) }
        # Der kleine Zuschlag faengt Rundungsfehler ab (64,9999 ist 65).
        return [int][Math]::Min([double]99, [Math]::Floor($wert + 0.0001))
    }

    # Nach "Abbrechen" bleibt die Zahl stehen, nach einem Fehler laeuft die Uhr
    # nicht mehr. Kleiner wird die Zahl innerhalb eines Schritts nie.
    function Update-Prozent {
        if (($st.Zustand -ne 'laeuft') -or $st.AbbruchGewuenscht) { return }
        if (-not $schrittDauer.ContainsKey($st.AnzeigeSchritt)) { return }
        $wert = Get-Schaetzung ($st.Takt.Elapsed.TotalSeconds + $st.Vorsprung) $schrittDauer[$st.AnzeigeSchritt]
        if ($wert -gt $st.Prozent) { Set-Prozent $wert }
    }

    # Ein echter Zwischenstand: Liegt die Schaetzung noch darunter, springt sie
    # auf diesen Wert und zaehlt von dort weiter. $Stand liegt zwischen 0 und 90.
    function Set-Zwischenstand([string]$Name, [double]$Stand) {
        if (-not $schrittDauer.ContainsKey($st.AnzeigeSchritt)) { return }
        if (@($st.TaetigkeitVerlauf[$st.AnzeigeSchritt])[-1] -ne $Name) { Set-Taetigkeit $Name }
        # Nach "Abbrechen" steht nur die Zahl still, der Text bleibt richtig.
        if ($st.AbbruchGewuenscht) { return }
        $soll = $schrittDauer[$st.AnzeigeSchritt] * $Stand / 90
        $ist = $st.Takt.Elapsed.TotalSeconds
        if (($ist + $st.Vorsprung) -lt $soll) { $st.Vorsprung = $soll - $ist }
        Update-Prozent
    }

    # Megabyte aus einer Angabe wie "12,5 MB" (Zahl und Einheit getrennt).
    function ConvertTo-Megabyte([string]$Zahl, [string]$Einheit) {
        $wert = [double]::Parse($Zahl.Replace(',', '.'), [Globalization.CultureInfo]::InvariantCulture)
        if ($Einheit -eq 'KB') { return $wert / 1024 }
        if ($Einheit -eq 'GB') { return $wert * 1024 }
        return $wert
    }

    # Meldet diese Zeile, dass der angezeigte Schritt gut zu Ende ist?
    function Test-SchrittFertig([string]$Zeile) {
        $nr = 0
        if ($Zeile -match '^\s+\+ Studien-Ordner angelegt') { $nr = 1 }
        elseif ($Zeile -match '^\s+\+ Obsidian ist (schon )?installiert') { $nr = 2 }
        elseif ($Zeile -match '^\s+\+ Claude ist (schon )?installiert') { $nr = 3 }
        return (($nr -gt 0) -and ($nr -eq $st.AnzeigeSchritt))
    }

    function Show-Seite([string]$Name, [string]$Hauptknopf) {
        foreach ($seite in 'SeiteOrdner', 'SeiteLauf', 'SeiteFertig', 'SeiteMeldung') {
            $ui[$seite].Visibility = Sicht ($seite -eq $Name)
        }
        if ($Name -ne 'SeiteLauf') { Set-Balken $false }
        # Enter loest den Hauptknopf der sichtbaren Seite aus.
        foreach ($knopf in 'BtnStart', 'BtnVorschlag', 'BtnP1', 'BtnNochmal') {
            $ui[$knopf].IsDefault = ($knopf -eq $Hauptknopf)
        }
    }

    # ---- Ordner pruefen -------------------------------------------------

    function Test-Eingerichtet([string]$Ordner) {
        return ((Test-Path -LiteralPath (Join-Path $Ordner 'CLAUDE.md') -PathType Leaf) -and
            (Test-Path -LiteralPath (Join-Path $Ordner 'Start hier.md') -PathType Leaf))
    }

    function Test-Belegt([string]$Ordner) {
        if (-not (Test-Path -LiteralPath $Ordner)) { return $false }
        if (-not (Test-Path -LiteralPath $Ordner -PathType Container)) { return $true }
        return (@(Get-ChildItem -LiteralPath $Ordner -Force | Select-Object -First 1).Count -gt 0)
    }

    function Get-Vorschlag([string]$Ordner) {
        $basis = $Ordner.TrimEnd('\') + '-knowLinked'
        # "D:\" hat keinen Namen, an den sich etwas haengen laesst.
        if ($Ordner.TrimEnd('\') -match '^[A-Za-z]:$') { $basis = Join-Path ($Ordner.TrimEnd('\') + '\') 'Studium-knowLinked' }
        $kandidat = $basis
        $nr = 1
        while (Test-Belegt $kandidat) {
            $nr++
            $kandidat = "$basis-$nr"
        }
        return $kandidat
    }

    function Set-Ziel([string]$Ordner) {
        $voll = [IO.Path]::GetFullPath($Ordner)
        if ($voll.Length -gt 3) { $voll = $voll.TrimEnd('\') }
        $st.Ziel = $voll
    }

    # ---- Seiten ---------------------------------------------------------

    function Show-Ordner([bool]$Belegt, [string]$Vorschlag) {
        if ($Belegt) { $st.Zustand = 'belegt' } else { $st.Zustand = 'start' }
        $st.Vorschlag = $Vorschlag
        $ui.TxtPfad.Text = $st.Ziel
        $ui.TxtEinstieg.Visibility = Sicht (-not $Belegt)
        $ui.TxtOrdnerHinweis.Visibility = Sicht (-not $Belegt)
        $ui.UntenStart.Visibility = Sicht (-not $Belegt)
        $ui.Meldung.Visibility = Sicht $Belegt
        $ui.TxtVorschlag.Visibility = Sicht $Belegt
        $ui.UntenBelegt.Visibility = Sicht $Belegt
        $rand = [Windows.Controls.Border]::BorderBrushProperty
        if ($Belegt) {
            $ui.Feld.BorderThickness = New-Object Windows.Thickness 2
            $ui.Feld.Padding = New-Object Windows.Thickness 15, 3, 3, 3
            $ui.Feld.SetResourceReference($rand, 'Text')
            $ui.RunVorschlagPfad.Text = $Vorschlag
        }
        else {
            $ui.Feld.BorderThickness = New-Object Windows.Thickness 1
            $ui.Feld.Padding = New-Object Windows.Thickness 16, 4, 4, 4
            $ui.Feld.SetResourceReference($rand, 'Linie')
            if ($st.Ziel -eq $st.Vorgabe) { $ui.TxtOrdnerHinweis.Text = $txt.OrdnerHinweis }
            else { $ui.TxtOrdnerHinweis.Text = $txt.OrdnerHinweisFrei }
        }
        Reset-Knoten
        if ($Belegt) { Show-Seite 'SeiteOrdner' 'BtnVorschlag' } else { Show-Seite 'SeiteOrdner' 'BtnStart' }
        Send-Ergebnis
    }

    function Show-Lauf([int]$Nr) {
        $st.Zustand = 'laeuft'
        $ui.TxtVorzeile.Text = ($txt.Vorzeile -f $Nr)
        $ui.TxtLaufTitel.Text = $txt.LaufTitel[$Nr]
        Set-Knoten $Nr 'laeuft' $txt.LaufNeben[$Nr]
        if ($st.AbbruchGewuenscht) { $ui.TxtLaufHinweis.Text = $txt.HaltHinweis }
        elseif (($Nr -eq 2) -or ($Nr -eq 3)) { $ui.TxtLaufHinweis.Text = $txt.LaufHinweis }
        else { $ui.TxtLaufHinweis.Text = '' }
        Start-Fortschritt $Nr
        Show-Seite 'SeiteLauf' ''
        Set-Balken $true
    }

    function Set-KnotenOeffnen {
        switch ($st.Oeffnen) {
            'geoeffnet' { Set-Knoten 4 'fertig' $txt.Geoeffnet }
            'klick' { Set-Knoten 4 'hinweis' $txt.KlickFehlt }
            'fehlt' { Set-Knoten 4 'hinweis' $txt.NochOffen }
            default { Set-Knoten 4 'offen' $txt.Uebersprungen }
        }
    }

    function Show-Fertig {
        $st.Zustand = 'abschluss'
        $blatt = Split-Path -Leaf $st.Ziel
        if ($st.SchonDa) { $ui.TxtFertigTitel.Text = $txt.FertigSchonDa } else { $ui.TxtFertigTitel.Text = $txt.FertigTitel }
        if ($st.Oeffnen -eq 'geoeffnet') {
            $ui.P1Titel.Text = $txt.P1Titel
            $ui.P1Text.Text = $txt.P1Text
            $ui.BtnP1.Content = $txt.ObsidianOeffnen
        }
        elseif ($st.Oeffnen -eq 'fehlt') {
            $ui.P1Titel.Text = $txt.P1FehltTitel
            if ($st.JsonAngelegt) { $ui.P1Text.Text = $txt.P1FehltText } else { $ui.P1Text.Text = ($txt.P1FehltTextKlick -f $blatt) }
            $ui.BtnP1.Content = $txt.ObsidianLaden
        }
        else {
            $ui.P1Titel.Text = $txt.P1KlickTitel
            $ui.P1Text.Text = ($txt.P1KlickText -f $blatt)
            $ui.BtnP1.Content = $txt.ObsidianOeffnen
        }
        if ($st.Apps['Claude'] -eq 'offen') {
            $ui.P2Titel.Text = $txt.P2FehltTitel
            # Ein frisch angelegter Ordner hat den Link in "Start hier", einer aus
            # einer frueheren Einrichtung nicht. Die Bilder zeigen den neuen Fall.
            if ($Bilder -or (Test-StartLink)) { $ui.P2Text.Text = $txt.P2FehltTextLink } else { $ui.P2Text.Text = ($txt.P2FehltText -f $blatt) }
            $ui.BtnP2.Content = $txt.ClaudeLaden
        }
        else {
            $ui.P2Titel.Text = $txt.P2Titel
            $ui.P2Text.Text = ($txt.P2Text -f $blatt)
            $ui.BtnP2.Content = $txt.ClaudeOeffnen
        }
        $ui.P3Text.Text = ($txt.P3Text -f $blatt)
        $ui.BtnP3.Content = $txt.SatzKopieren
        $ui.RunOrdnerPfad.Text = $st.Ziel
        Show-Seite 'SeiteFertig' 'BtnP1'
        # Fuer die Pruefung im Repo: den Knopf "Claude oeffnen" einmal druecken.
        if (($Probe -eq 'claude') -and (-not $Bilder) -and (-not $st.Gemeldet)) {
            try { $st.ClaudeWeg = [string](Open-Claude) } catch { $st.ClaudeWeg = 'fehler' }
        }
        Send-Ergebnis
    }

    function Show-Meldung([string]$Art, [string]$Titel, [string]$Text, [string]$Mehr, [string]$Knopf) {
        $st.Zustand = $Art
        # Der Schritt, der gerade lief: nach einem Fehler mit "!", nach dem
        # Anhalten wieder offen.
        foreach ($nr in 1..4) {
            if ($st.Knoten[$nr].Art -eq 'laeuft') {
                if ($Art -eq 'fehler') { Set-Knoten $nr 'hinweis' '' } else { Set-Knoten $nr 'offen' '' }
            }
        }
        $ui.TxtMeldungTitel.Text = $Titel
        $ui.TxtMeldungText.Text = $Text
        $ui.TxtMeldungMehr.Text = $Mehr
        $ui.BtnNochmal.Content = $Knopf
        $ui.TxtProtokoll.Visibility = Sicht ((-not [string]::IsNullOrEmpty($st.Protokoll)) -or [bool]$Bilder)
        Show-Seite 'SeiteMeldung' 'BtnNochmal'
        Send-Ergebnis
    }

    function Join-Liste([string[]]$Teile) {
        if ($Teile.Count -le 1) { return ($Teile -join '') }
        $anfang = $Teile[0..($Teile.Count - 2)] -join ', '
        return ($anfang + $txt.Und + $Teile[-1])
    }

    function Show-Halt {
        # Haelt der Lauf an, waehrend die Vorlage kopiert wird, ist der Ordner
        # trotzdem fertig: windows.ps1 prueft erst nach dem Kopieren wieder.
        if (($st.Knoten[1].Art -ne 'fertig') -and (Test-Eingerichtet $st.Ziel)) { Set-Knoten 1 'fertig' $txt.Angelegt }
        $da = @()
        $fehlt = @()
        foreach ($nr in 1..4) {
            if ($st.Knoten[$nr].Art -eq 'fertig') { $da += $txt.HaltTeile[$nr] } else { $fehlt += $txt.HaltTeile[$nr] }
        }
        if ($da.Count -gt 0) { $text = ($txt.HaltDa -f (Join-Liste $da)) } else { $text = $txt.HaltNichts }
        if ($fehlt.Count -gt 0) { $text = $text + ' ' + ($txt.HaltFehlt -f (Join-Liste $fehlt)) }
        Show-Meldung 'angehalten' $txt.HaltTitel $text $txt.HaltMehr $txt.Weitermachen
    }

    function Show-Fehler([string]$Text, [string]$Einzelheit) {
        $st.Fehlertext = $Einzelheit
        Show-Meldung 'fehler' $txt.FehlerTitel $Text $txt.FehlerMehr $txt.Nochmal
    }

    function Show-Panne($Fehler) {
        $einzelheit = [string]$Fehler
        try { $einzelheit = $Fehler.Exception.Message + ' ' + $Fehler.ScriptStackTrace } catch { }
        try {
            if ($st.Uhr) { $st.Uhr.Stop() }
            # Das Kind soll vor dem naechsten Schritt anhalten, nicht allein weiterlaufen.
            if ($st.HaltDatei -and $st.Kind -and (-not $st.Kind.HasExited)) { [IO.File]::WriteAllText($st.HaltDatei, 'halt') }
            if ($st.Protokoll) { [IO.File]::AppendAllText($st.Protokoll + '.fenster.txt', $einzelheit + [Environment]::NewLine) }
        }
        catch { }
        Show-Fehler $txt.FehlerPanne $einzelheit
    }

    # Fuer die Pruefung im Repo: Sobald das Fenster auf eine Eingabe wartet,
    # steht der Stand in der Ergebnis-Datei, und das Fenster schliesst sich.
    function Send-Ergebnis {
        if ([string]::IsNullOrEmpty($Probe) -or $Bilder -or $st.Gemeldet) { return }
        if (($st.Zustand -eq 'start') -or ($st.Zustand -eq 'laeuft')) { return }
        $st.Gemeldet = $true
        $zeilen = New-Object System.Collections.Generic.List[string]
        $zeilen.Add('zustand=' + $st.Zustand)
        $zeilen.Add('schon-da=' + [int]$st.SchonDa)
        $zeilen.Add('oeffnen=' + $st.Oeffnen)
        $zeilen.Add('json-angelegt=' + [int]$st.JsonAngelegt)
        $zeilen.Add('fensterstart=' + $st.Start)
        $zeilen.Add('fensterzustand=' + [string]$win.WindowState)
        $zeilen.Add('thema=' + $st.Thema)
        foreach ($nr in 1..4) { $zeilen.Add("knoten$nr=" + $st.Knoten[$nr].Art) }
        foreach ($nr in 1..3) {
            $zeilen.Add("prozent$nr=" + (@($st.ProzentVerlauf[$nr]) -join ','))
            $zeilen.Add("taetigkeit$nr=" + (@($st.TaetigkeitVerlauf[$nr]) -join ','))
        }
        $zeilen.Add('ziel=' + $st.Ziel)
        $zeilen.Add('vorschlag=' + $st.Vorschlag)
        $zeilen.Add('fehler=' + ($st.Fehlertext -replace '[\r\n]+', ' '))
        $zeilen.Add('claude-link=' + (Get-ClaudeLink $st.Ziel))
        $zeilen.Add('claude-bekannt=' + (Test-ClaudeLink))
        $zeilen.Add('claude-weg=' + $st.ClaudeWeg)
        if ($Ergebnis) { [IO.File]::WriteAllLines($Ergebnis, $zeilen, (New-Object Text.UTF8Encoding $false)) }
        [void]$win.Dispatcher.BeginInvoke([Windows.Threading.DispatcherPriority]::Background, [Action] { $win.Close() })
    }

    # ---- Obsidian und Claude --------------------------------------------

    function Get-ObsidianJson {
        if ($env:KNOWLINKED_OBSIDIAN_JSON) { return $env:KNOWLINKED_OBSIDIAN_JSON }
        return (Join-Path $env:APPDATA 'obsidian\obsidian.json')
    }

    function Find-Obsidian {
        # KNOWLINKED_OBSIDIAN_EXE ist fuer die Pruefung im Repo da.
        if ($env:KNOWLINKED_OBSIDIAN_EXE) {
            if (Test-Path -LiteralPath $env:KNOWLINKED_OBSIDIAN_EXE -PathType Leaf) { return $env:KNOWLINKED_OBSIDIAN_EXE }
            return $null
        }
        $kandidaten = @()
        if ($env:LOCALAPPDATA) {
            $kandidaten += (Join-Path $env:LOCALAPPDATA 'Programs\Obsidian\Obsidian.exe')
            $kandidaten += (Join-Path $env:LOCALAPPDATA 'Obsidian\Obsidian.exe')
        }
        if ($env:ProgramFiles) { $kandidaten += (Join-Path $env:ProgramFiles 'Obsidian\Obsidian.exe') }
        foreach ($kandidat in $kandidaten) {
            if (Test-Path -LiteralPath $kandidat -PathType Leaf) { return $kandidat }
        }
        try {
            $befehl = (Get-ItemProperty -LiteralPath 'Registry::HKEY_CLASSES_ROOT\obsidian\shell\open\command' -ErrorAction Stop).'(default)'
            if (($befehl -match '^"([^"]+)"') -and (Test-Path -LiteralPath $Matches[1] -PathType Leaf)) { return $Matches[1] }
        }
        catch { }
        return $null
    }

    # Obsidian traegt "obsidian://" erst bei seinem ersten Start bei Windows ein.
    function Test-ObsidianLink {
        return (Test-Path -LiteralPath 'Registry::HKEY_CLASSES_ROOT\obsidian\shell\open\command')
    }

    function Test-VaultBekannt([string]$Datei) {
        try {
            $daten = [IO.File]::ReadAllText($Datei, [Text.Encoding]::UTF8) | ConvertFrom-Json
            foreach ($eintrag in $daten.vaults.PSObject.Properties) {
                $pfad = [string]$eintrag.Value.path
                if ($pfad -and ($pfad.TrimEnd('\') -eq $st.Ziel.TrimEnd('\'))) { return $true }
            }
        }
        catch { }
        return $false
    }

    # Schritt 4. Die Regel: Gibt es obsidian.json noch nicht (Obsidian wurde auf
    # dem Rechner nie gestartet), legt das Fenster die Datei mit genau einem
    # Eintrag an, und Obsidian zeigt den Ordner beim Start. Gibt es die Datei
    # schon, wird sie nicht angefasst.
    function Open-Vault {
        $st.JsonAngelegt = $false
        if ($st.OhneApps) { return 'uebersprungen' }
        $datei = Get-ObsidianJson
        $programm = Find-Obsidian
        if (-not (Test-Path -LiteralPath $datei)) {
            try {
                $ordner = Split-Path -Parent $datei
                if (-not (Test-Path -LiteralPath $ordner)) { [void](New-Item -ItemType Directory -Path $ordner -Force) }
                $kennung = [Guid]::NewGuid().ToString('N').Substring(0, 16)
                $anfang = New-Object DateTime 1970, 1, 1, 0, 0, 0, ([DateTimeKind]::Utc)
                $zeit = [long]([DateTime]::UtcNow - $anfang).TotalMilliseconds
                $pfad = $st.Ziel.Replace('\', '\\').Replace('"', '\"')
                $inhalt = '{"vaults":{"' + $kennung + '":{"path":"' + $pfad + '","ts":' + $zeit + ',"open":true}}}'
                [IO.File]::WriteAllText($datei, $inhalt, (New-Object Text.UTF8Encoding $false))
                $st.JsonAngelegt = $true
            }
            catch { }
            if (-not $programm) { return 'fehlt' }
            if ($st.JsonAngelegt) {
                try { Start-Process -FilePath $programm; return 'geoeffnet' } catch { return 'klick' }
            }
        }
        elseif ((Test-VaultBekannt $datei) -and (Test-ObsidianLink)) {
            try { Start-Process ('obsidian://open?path=' + [Uri]::EscapeDataString($st.Ziel)); return 'geoeffnet' } catch { }
        }
        elseif ((Test-VaultBekannt $datei) -and $programm) {
            # Die Datei stammt aus einem frueheren Lauf, Obsidian lief noch nie
            # (der Link ist erst danach eingetragen): Der Start zeigt den Ordner.
            try { Start-Process -FilePath $programm; return 'geoeffnet' } catch { }
        }
        $link = Test-ObsidianLink
        if ((-not $programm) -and (-not $link)) { return 'fehlt' }
        try {
            if ($link) { Start-Process 'obsidian://choose-vault' } else { Start-Process -FilePath $programm }
        }
        catch { }
        return 'klick'
    }

    function Open-Obsidian {
        if ($st.Oeffnen -eq 'fehlt') { Start-Process $seiteObsidian; return }
        $programm = Find-Obsidian
        $link = Test-ObsidianLink
        if ($link -and (Test-VaultBekannt (Get-ObsidianJson))) {
            try { Start-Process ('obsidian://open?path=' + [Uri]::EscapeDataString($st.Ziel)); return } catch { }
        }
        if ($link -and ($st.Oeffnen -ne 'geoeffnet')) { Start-Process 'obsidian://choose-vault' }
        elseif ($programm) { Start-Process -FilePath $programm }
        else { Start-Process $seiteObsidian }
    }

    # Text fuer eine Adresse: UTF-8, Byte fuer Byte, alles ausser Buchstaben,
    # Ziffern und . _ ~ - wird zu %XX. Dieselbe Funktion steht in windows.ps1.
    function ConvertTo-Adresstext([string]$Text) {
        $aus = New-Object System.Text.StringBuilder
        foreach ($byte in [Text.Encoding]::UTF8.GetBytes($Text)) {
            $zeichen = [string][char]$byte
            if (($byte -lt 128) -and ($zeichen -cmatch '^[A-Za-z0-9._~-]$')) { [void]$aus.Append($zeichen) }
            else { [void]$aus.Append('%' + $byte.ToString('X2')) }
        }
        return $aus.ToString()
    }

    # Der Link, der Claude im Code-Tab mit dem Studien-Ordner oeffnet und den
    # Satz ins Eingabefeld legt. Claude fragt vorher, ob es dem Ordner vertrauen
    # darf, und sendet nichts von selbst. windows.ps1 traegt denselben Link in
    # "Start hier.md" ein; die Pruefung im Repo vergleicht beide.
    function Get-ClaudeLink([string]$Ordner) {
        return 'claude://code/new?folder=' + (ConvertTo-Adresstext $Ordner) + '&q=' + (ConvertTo-Adresstext $satz)
    }

    # Steht der Link schon in "Start hier.md" des Ordners? Ein Ordner aus einer
    # frueheren Einrichtung hat ihn noch nicht.
    function Test-StartLink {
        try {
            $datei = Join-Path $st.Ziel 'Start hier.md'
            if (-not (Test-Path -LiteralPath $datei -PathType Leaf)) { return $false }
            return [IO.File]::ReadAllText($datei).Contains('claude://')
        }
        catch { return $false }
    }

    # Kennt Windows den Link "claude://"? Je nach Art der Installation traegt
    # die Claude-App ihn in der Registry ein oder ueber ihr Paket. Darum fragt
    # das Fenster zuerst Windows selbst (Antwort "api") und sieht dann in der
    # Registry nach (Antwort "registry"). Sonst: "nein".
    function Test-ClaudeLink {
        try {
            if (-not ('KnowLinked.Fenster.Zuordnung' -as [type])) {
                Add-Type -Namespace 'KnowLinked.Fenster' -Name 'Zuordnung' -MemberDefinition '[DllImport("shlwapi.dll", CharSet = CharSet.Unicode)] public static extern int AssocQueryString(int schalter, int art, string wofuer, string zusatz, System.Text.StringBuilder antwort, ref uint laenge);'
            }
            $antwort = New-Object System.Text.StringBuilder 1024
            [uint32]$laenge = 1024
            # 0x1000: der Text ist ein Link-Schema. 4: Name der App, die es oeffnet.
            $code = [KnowLinked.Fenster.Zuordnung]::AssocQueryString(0x1000, 4, 'claude', [NullString]::Value, $antwort, [ref]$laenge)
            if ($code -eq 0) { return 'api' }
        }
        catch { }
        if (Test-Path -LiteralPath 'Registry::HKEY_CLASSES_ROOT\claude\shell\open\command') { return 'registry' }
        return 'nein'
    }

    # Der Knopf "Claude oeffnen". Kennt Windows den Link, oeffnet er Claude im
    # Code-Tab mit dem Studien-Ordner und dem Satz im Feld. Sonst startet er
    # die App wie bisher; dann bleibt der Weg ueber Reiter, Ordner und "Satz
    # kopieren". Die Antwort nennt den Weg, fuer die Pruefung im Repo.
    function Open-Claude {
        if ($st.Apps['Claude'] -eq 'offen') { Start-Process $seiteClaude; return 'laden' }
        if ((Test-ClaudeLink) -ne 'nein') {
            try { Start-Process (Get-ClaudeLink $st.Ziel); return 'link' } catch { }
        }
        try {
            $app = @(Get-StartApps | Where-Object { $_.Name -eq 'Claude' }) | Select-Object -First 1
            if ($app) { Start-Process ('shell:AppsFolder\' + $app.AppID); return 'app' }
        }
        catch { }
        if ($env:LOCALAPPDATA) {
            $programm = Join-Path $env:LOCALAPPDATA 'AnthropicClaude\claude.exe'
            if (Test-Path -LiteralPath $programm -PathType Leaf) { Start-Process -FilePath $programm; return 'app' }
        }
        try { Start-Process 'claude://'; return 'app' } catch { Start-Process $seiteClaude; return 'laden' }
    }

    # ---- Ablauf ---------------------------------------------------------

    function Format-Wert([string]$Wert) {
        # Ein Wert in Anfuehrungszeichen fuer die Befehlszeile. Backslashes am
        # Ende werden verdoppelt, sonst schluckt das schliessende Zeichen sie.
        return '"' + ($Wert -replace '(\\+)$', '$1$1') + '"'
    }

    function Get-Skript {
        if ($st.Skript -and (Test-Path -LiteralPath $st.Skript -PathType Leaf)) { return $true }
        if ($SkriptOrdner) {
            $daneben = Join-Path $SkriptOrdner 'windows.ps1'
            if (Test-Path -LiteralPath $daneben -PathType Leaf) { $st.Skript = $daneben; return $true }
        }
        try {
            $geladen = Join-Path $st.LaufOrdner 'windows.ps1'
            [Net.ServicePointManager]::SecurityProtocol = [Net.ServicePointManager]::SecurityProtocol -bor [Net.SecurityProtocolType]::Tls12
            Invoke-WebRequest -Uri "$basisUrl/windows.ps1" -OutFile $geladen -UseBasicParsing
            $st.Skript = $geladen
            return $true
        }
        catch {
            $st.Fehlertext = $_.Exception.Message
            return $false
        }
    }

    function Start-Lauf {
        if ($st.Zustand -eq 'laeuft') { return }
        $st.StartGeklickt = $true
        $nurApps = Test-Eingerichtet $st.Ziel
        if ((-not $nurApps) -and (Test-Belegt $st.Ziel)) {
            Show-Ordner $true (Get-Vorschlag $st.Ziel)
            return
        }
        if (-not $st.LaufOrdner) {
            $st.LaufOrdner = Join-Path ([IO.Path]::GetTempPath()) ('knowlinked-fenster-' + (Get-Date -Format 'yyyyMMdd-HHmmss') + '-' + [Guid]::NewGuid().ToString('N').Substring(0, 4))
            [void](New-Item -ItemType Directory -Path $st.LaufOrdner -Force)
        }
        $st.LaufNr++
        $st.Protokoll = Join-Path $st.LaufOrdner ("protokoll-{0}.txt" -f $st.LaufNr)
        $st.FehlerDatei = Join-Path $st.LaufOrdner ("fehler-{0}.txt" -f $st.LaufNr)
        $st.HaltDatei = Join-Path $st.LaufOrdner 'halt.txt'
        # Laeuft nach einem Fehler im Fenster noch ein Kind, endet es zuerst.
        if ($st.Kind -and (-not $st.Kind.HasExited)) {
            [IO.File]::WriteAllText($st.HaltDatei, 'halt')
            if (-not $st.Kind.WaitForExit(5000)) { Stop-Kind }
        }
        if (Test-Path -LiteralPath $st.HaltDatei) { Remove-Item -LiteralPath $st.HaltDatei -Force }
        if (-not (Get-Skript)) {
            $st.Protokoll = ''
            Show-Fehler $txt.FehlerSkript $st.Fehlertext
            return
        }
        $st.SchonDa = $nurApps
        $st.AbbruchGewuenscht = $false
        $st.Angehalten = $false
        $st.FertigGesehen = $false
        $st.OhneApps = $false
        $st.SkriptSchritt = 0
        $st.Apps = @{}
        $st.Oeffnen = ''
        $st.Fehlertext = ''
        $st.Rest = ''
        $st.Zeilen.Clear()
        $st.AnzeigeSchritt = 0
        Reset-Knoten
        $ui.BtnAbbrechen.Content = $txt.Abbrechen
        $ui.BtnAbbrechen.IsEnabled = $true
        if ($nurApps) {
            Set-Knoten 1 'fertig' $txt.SchonDa
            Show-Lauf 2
        }
        else {
            Show-Lauf 1
        }
        $werte = '-NoProfile -ExecutionPolicy Bypass -File ' + (Format-Wert $st.Skript) +
            ' -Ziel ' + (Format-Wert $st.Ziel) + ' -Ja -OhneOeffnen -HaltDatei ' + (Format-Wert $st.HaltDatei)
        if ($nurApps) { $werte += ' -NurApps' }
        $programm = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
        $st.Kind = Start-Process -FilePath $programm -ArgumentList $werte -WindowStyle Hidden -PassThru `
            -RedirectStandardOutput $st.Protokoll -RedirectStandardError $st.FehlerDatei
        # Ohne diesen Zugriff kennt PowerShell 5.1 den Rueckgabecode spaeter nicht.
        [void]$st.Kind.Handle
        if ($Probe -eq 'abbruch') { Request-Abbruch }
        $st.Uhr.Start()
    }

    function Request-Abbruch {
        if (($st.Zustand -ne 'laeuft') -or $st.AbbruchGewuenscht) { return }
        $st.AbbruchGewuenscht = $true
        if ($st.HaltDatei) { [IO.File]::WriteAllText($st.HaltDatei, 'halt') }
        $ui.BtnAbbrechen.IsEnabled = $false
        $ui.BtnAbbrechen.Content = $txt.WirdAngehalten
        $ui.TxtLaufHinweis.Text = $txt.HaltHinweis
    }

    function Stop-Kind {
        if ($st.Kind -and (-not $st.Kind.HasExited)) {
            try {
                Start-Process -FilePath (Join-Path $env:SystemRoot 'System32\taskkill.exe') -ArgumentList ('/PID ' + $st.Kind.Id + ' /T /F') -WindowStyle Hidden -Wait
            }
            catch { }
        }
    }

    function Set-App([string]$Name, [string]$Stand) {
        $nr = 3
        if ($Name -eq 'Obsidian') { $nr = 2 }
        $st.Apps[$Name] = $Stand
        if ($Stand -eq 'da') { Set-Knoten $nr 'fertig' $txt.SchonDa }
        elseif ($Stand -eq 'neu') { Set-Knoten $nr 'fertig' $txt.Installiert }
        else { Set-Knoten $nr 'hinweis' $txt.NochOffen }
        if (($nr -eq 2) -and (-not $st.AbbruchGewuenscht)) { Show-Lauf 3 }
    }

    # Eine Zeile aus der Ausgabe von windows.ps1. Erkannt werden nur ASCII-Teile.
    function Use-Zeile([string]$Zeile) {
        if ($Zeile -match '^== (\d)\.') {
            $nr = [int]$Matches[1]
            $st.SkriptSchritt = $nr
            if ($nr -le 2) {
                if ($st.Knoten[1].Art -ne 'fertig') { Show-Lauf 1 }
                # Fuer die Pruefung im Repo: anhalten, waehrend die Vorlage kopiert wird.
                if (($nr -eq 2) -and ($Probe -eq 'abbruch-spaet')) { Request-Abbruch }
            }
            elseif ($nr -eq 3) {
                if ($st.Knoten[1].Art -ne 'fertig') { Set-Knoten 1 'fertig' $txt.Angelegt }
                Show-Lauf 2
            }
            else {
                foreach ($offen in 2, 3) {
                    if ($st.Knoten[$offen].Art -eq 'laeuft') { Set-Knoten $offen 'offen' '' }
                }
                Show-Lauf 4
            }
        }
        elseif ($Zeile -match '^== Fertig') { $st.FertigGesehen = $true }
        elseif ($Zeile -match '^\s+\+ Studien-Ordner angelegt') {
            if ($st.Knoten[1].Art -ne 'fertig') { Set-Knoten 1 'fertig' $txt.Angelegt }
        }
        elseif ($Zeile -match '^\s+\+ (Obsidian|Claude) ist schon installiert') { Set-App $Matches[1] 'da' }
        elseif ($Zeile -match '^\s+\+ (Obsidian|Claude) ist installiert') { Set-App $Matches[1] 'neu' }
        elseif ($Zeile -match 'Download-Seite von (Obsidian|Claude):') { Set-App $Matches[1] 'offen' }
        elseif ($Zeile -match '\(-OhneApps\)') {
            $st.OhneApps = $true
            Set-Knoten 2 'offen' $txt.Uebersprungen
            Set-Knoten 3 'offen' $txt.Uebersprungen
        }
        elseif ($Zeile -match '^\s+! Angehalten') { $st.Angehalten = $true }
        # Ab hier nur Zwischenstaende fuer die Angabe in Prozent. Fehlt eine
        # dieser Zeilen, zaehlt die Schaetzung ohne sie weiter.
        elseif ($st.AnzeigeSchritt -eq 1) {
            if ($Zeile -match '^\s+Vorlage wird von GitHub geladen') { Set-Zwischenstand 'VorlageLaden' 10 }
            elseif ($Zeile -match '^\s+\+ Vorlage (geladen|aus der Kopie)') { Set-Zwischenstand 'Kopieren' 60 }
        }
        elseif (($st.AnzeigeSchritt -eq 2) -or ($st.AnzeigeSchritt -eq 3)) {
            if ($Zeile -match '^\s+(Obsidian|Claude) wird mit winget installiert') { Set-Zwischenstand 'Laden' 10 }
            # winget nennt beim Laden "12.0 MB / 48.0 MB".
            elseif ($Zeile -match '(\d+(?:[.,]\d+)?) ([KMG]B) / (\d+(?:[.,]\d+)?) ([KMG]B)') {
                $geladen = ConvertTo-Megabyte $Matches[1] $Matches[2]
                $gesamt = ConvertTo-Megabyte $Matches[3] $Matches[4]
                # [double]: Mit einer ganzen Zahl rundet Min den Anteil auf 0 oder 1.
                if ($gesamt -gt 0) { Set-Zwischenstand 'Laden' (10 + 55 * [Math]::Min([double]1, $geladen / $gesamt)) }
            }
            # Die Pruefsumme stimmt, winget startet das Setup (englisch und deutsch).
            elseif (($Zeile -match 'installer.?hash|package install|Paketinstallation') -and ($Zeile -notmatch 'not match|nicht')) { Set-Zwischenstand 'Installieren' 65 }
        }
    }

    function Read-Protokoll {
        if (-not $st.Strom) {
            if (-not (Test-Path -LiteralPath $st.Protokoll)) { return }
            $st.Strom = New-Object IO.FileStream $st.Protokoll, ([IO.FileMode]::Open), ([IO.FileAccess]::Read), ([IO.FileShare]'ReadWrite, Delete')
        }
        $puffer = New-Object byte[] 8192
        while ($true) {
            $gelesen = $st.Strom.Read($puffer, 0, $puffer.Length)
            if ($gelesen -le 0) { break }
            $st.Rest += $latin.GetString($puffer, 0, $gelesen)
        }
        $teile = @($st.Rest -split '[\r\n]+')
        if ($teile.Count -le 1) { return }
        $st.Rest = $teile[-1]
        foreach ($zeile in $teile[0..($teile.Count - 2)]) { $st.Zeilen.Enqueue($zeile) }
    }

    function Close-Strom {
        if ($st.Strom) {
            try { $st.Strom.Dispose() } catch { }
            $st.Strom = $null
        }
    }

    function Complete-Lauf {
        $code = $st.Kind.ExitCode
        if ($st.AbbruchGewuenscht -or $st.Angehalten) {
            Show-Halt
            return
        }
        if (($code -eq 0) -and $st.FertigGesehen) {
            if ($st.Knoten[4].Art -ne 'laeuft') { Show-Lauf 4 }
            [void]$win.Dispatcher.BeginInvoke([Windows.Threading.DispatcherPriority]::Background, [Action] {
                    try {
                        $st.Oeffnen = Open-Vault
                        Set-KnotenOeffnen
                        Show-Fertig
                    }
                    catch { Show-Panne $_ }
                })
            return
        }
        $einzelheit = "Rueckgabecode $code in Schritt " + $st.SkriptSchritt
        try {
            if (Test-Path -LiteralPath $st.FehlerDatei) { $einzelheit += ' ' + ([IO.File]::ReadAllText($st.FehlerDatei)).Trim() }
        }
        catch { }
        if (($st.SkriptSchritt -le 1) -and (-not $st.SchonDa) -and (Test-Belegt $st.Ziel)) {
            Show-Ordner $true (Get-Vorschlag $st.Ziel)
        }
        elseif ($st.SkriptSchritt -eq 2) { Show-Fehler $txt.FehlerLaden $einzelheit }
        else {
            $schritt = 1
            foreach ($nr in 1..4) { if ($st.Knoten[$nr].Art -eq 'laeuft') { $schritt = $nr } }
            Show-Fehler ($txt.FehlerSchritt -f $schritt) $einzelheit
        }
    }

    function Watch-Lauf {
        # Erst nachsehen, dann lesen: Ist das Kind zu Ende, steht alles im Protokoll.
        $beendet = $st.Kind -and $st.Kind.HasExited
        Read-Protokoll
        if ($beendet -and $st.Rest) { $st.Zeilen.Enqueue($st.Rest); $st.Rest = '' }
        while ($st.Zeilen.Count -gt 0) {
            # Ist ein Schritt fertig, steht kurz "100 %" da, bevor der naechste
            # beginnt. Die Zeile wartet so lange. Nach "Abbrechen" entfaellt das.
            if ((-not $st.AbbruchGewuenscht) -and (Test-SchrittFertig $st.Zeilen.Peek())) {
                if ($st.Prozent -lt 100) {
                    Set-Prozent 100
                    $st.Takt.Restart()
                }
                if ($st.Takt.ElapsedMilliseconds -lt 500) { return }
            }
            Use-Zeile $st.Zeilen.Dequeue()
        }
        Update-Prozent
        if ($beendet) {
            $st.Uhr.Stop()
            Close-Strom
            Complete-Lauf
        }
    }

    function Select-Ordner {
        $dialog = New-Object System.Windows.Forms.FolderBrowserDialog
        $dialog.Description = $txt.Dialog
        $dialog.ShowNewFolderButton = $true
        $anfang = $st.Ziel
        while ($anfang -and (-not (Test-Path -LiteralPath $anfang))) { $anfang = Split-Path -Parent $anfang }
        if ($anfang) { $dialog.SelectedPath = $anfang }
        $besitzer = New-Object System.Windows.Forms.NativeWindow
        $besitzer.AssignHandle((New-Object Windows.Interop.WindowInteropHelper $win).Handle)
        $gewaehlt = $null
        try {
            if ($dialog.ShowDialog($besitzer) -eq [System.Windows.Forms.DialogResult]::OK) { $gewaehlt = $dialog.SelectedPath }
        }
        finally {
            $besitzer.ReleaseHandle()
            $dialog.Dispose()
        }
        if (-not $gewaehlt) { return }
        Set-Ziel $gewaehlt
        if ((-not (Test-Eingerichtet $st.Ziel)) -and (Test-Belegt $st.Ziel)) { Show-Ordner $true (Get-Vorschlag $st.Ziel) }
        else { Show-Ordner $false '' }
    }

    # ---- Bilder fuer die Pruefung ---------------------------------------

    function Set-Beispiel([string]$Name) {
        $st.Ziel = 'C:\Users\Du\Studium'
        $st.Vorgabe = $st.Ziel
        $st.SchonDa = $false
        $st.AbbruchGewuenscht = $false
        $st.AnzeigeSchritt = 0
        $st.JsonAngelegt = $true
        $st.Apps = @{ Obsidian = 'neu'; Claude = 'neu' }
        $st.Oeffnen = 'geoeffnet'
        Reset-Knoten
        switch ($Name) {
            'start' { Show-Ordner $false '' }
            'laeuft' {
                Set-Knoten 1 'fertig' $txt.Angelegt
                Show-Lauf 2
                Set-Zwischenstand 'Laden' 47
            }
            'abschluss' {
                Set-Knoten 1 'fertig' $txt.Angelegt
                Set-Knoten 2 'fertig' $txt.Installiert
                Set-Knoten 3 'fertig' $txt.Installiert
                Set-KnotenOeffnen
                Show-Fertig
            }
            'belegt' { Show-Ordner $true 'C:\Users\Du\Studium-knowLinked' }
            'abbruch' {
                Set-Knoten 1 'fertig' $txt.Angelegt
                Set-Knoten 2 'fertig' $txt.Installiert
                Show-Halt
            }
            'schon-eingerichtet' {
                $st.SchonDa = $true
                Set-Knoten 1 'fertig' $txt.SchonDa
                Set-Knoten 2 'fertig' $txt.SchonDa
                Set-Knoten 3 'fertig' $txt.Installiert
                Set-KnotenOeffnen
                Show-Fertig
            }
            'abschluss-offen' {
                $st.Apps = @{ Obsidian = 'da'; Claude = 'offen' }
                $st.Oeffnen = 'klick'
                Set-Knoten 1 'fertig' $txt.Angelegt
                Set-Knoten 2 'fertig' $txt.SchonDa
                Set-Knoten 3 'hinweis' $txt.NochOffen
                Set-KnotenOeffnen
                Show-Fertig
            }
            'fehler' {
                Set-Knoten 1 'laeuft' $txt.LaufNeben[1]
                Show-Fehler $txt.FehlerLaden ''
            }
        }
    }

    function Wait-Bild {
        $win.UpdateLayout()
        $win.Dispatcher.Invoke([Action] { }, [Windows.Threading.DispatcherPriority]::ApplicationIdle)
    }

    function Save-Bild([string]$Datei) {
        Wait-Bild
        $breit = [int]($ui.Flaeche.ActualWidth * 2)
        $hoch = [int]($ui.Flaeche.ActualHeight * 2)
        $raster = New-Object Windows.Media.Imaging.RenderTargetBitmap $breit, $hoch, 192, 192, ([Windows.Media.PixelFormats]::Pbgra32)
        $raster.Render($ui.Flaeche)
        $kodierer = New-Object Windows.Media.Imaging.PngBitmapEncoder
        $kodierer.Frames.Add([Windows.Media.Imaging.BitmapFrame]::Create($raster))
        $ausgabe = [IO.File]::Create($Datei)
        try { $kodierer.Save($ausgabe) } finally { $ausgabe.Dispose() }
    }

    # Ein Foto des echten Fensters samt Titelleiste. Klappt nur, wenn die
    # Pruefung einen Bildschirm hat; sonst bleibt es ohne Fehler aus.
    function Save-Foto([string]$Datei) {
        try {
            $win.Topmost = $true
            [void]$win.Activate()
            Wait-Bild
            Start-Sleep -Milliseconds 600
            Wait-Bild
            $quelle = [Windows.PresentationSource]::FromVisual($win)
            $mass = $quelle.CompositionTarget.TransformToDevice
            $links = [int](($win.Left - 8) * $mass.M11)
            $oben = [int](($win.Top - 8) * $mass.M22)
            $breit = [int](($win.ActualWidth + 16) * $mass.M11)
            $hoch = [int](($win.ActualHeight + 16) * $mass.M22)
            $foto = New-Object System.Drawing.Bitmap $breit, $hoch
            $zeichner = [System.Drawing.Graphics]::FromImage($foto)
            $zeichner.CopyFromScreen($links, $oben, 0, 0, $foto.Size)
            $zeichner.Dispose()
            $foto.Save($Datei, [System.Drawing.Imaging.ImageFormat]::Png)
            $foto.Dispose()
        }
        catch { }
    }

    function Save-Bilder {
        [void](New-Item -ItemType Directory -Path $Bilder -Force)
        $win.Show()
        foreach ($thema in 'dunkel', 'hell') {
            Set-Thema $thema
            $nr = 0
            foreach ($name in 'start', 'laeuft', 'abschluss', 'belegt', 'abbruch', 'schon-eingerichtet', 'abschluss-offen', 'fehler') {
                $nr++
                Set-Beispiel $name
                Save-Bild (Join-Path $Bilder ("{0}-{1}-{2}.png" -f $nr, $name, $thema))
            }
            Set-Beispiel 'start'
            Save-Foto (Join-Path $Bilder "fenster-$thema.png")
        }
        $win.Close()
    }

    # ---- Aufbau ---------------------------------------------------------

    try {
        Add-Type -AssemblyName PresentationFramework, PresentationCore, WindowsBase, System.Windows.Forms, System.Drawing
        if ([Threading.Thread]::CurrentThread.GetApartmentState() -ne [Threading.ApartmentState]::STA) {
            throw 'Das Fenster braucht Windows PowerShell im STA-Modus (powershell.exe -STA).'
        }
        try { [System.Windows.Forms.Application]::EnableVisualStyles() } catch { }

        $schritte = ''
        foreach ($nr in 1..4) { $schritte += $xamlHofKnoten.Replace('__N__', [string]$nr).Replace('__R__', [string](($nr - 1) * 2)) }
        foreach ($reihe in 1, 3, 5) { $schritte += $xamlKante.Replace('__R__', [string]$reihe) }
        foreach ($nr in 1..4) { $schritte += $xamlKnoten.Replace('__N__', [string]$nr).Replace('__R__', [string](($nr - 1) * 2)) }
        $punkte = $xamlPunkt.Replace('__N__', '1').Replace('__STIL__', 'KnopfHauptMittel') +
            $xamlPunkt.Replace('__N__', '2').Replace('__STIL__', 'KnopfZweitMittel') +
            $xamlPunkt.Replace('__N__', '3').Replace('__STIL__', 'KnopfZweitMittel')
        $xaml = $xamlFenster.Replace('__KNOPF_ZWEIT__', $knopfZweit).Replace('__KNOPF_KLEIN__', $knopfKlein).Replace('__KNOPF_HAUPT__', $knopfHaupt)
        $xaml = $xaml.Replace('__SCHRITTE__', $schritte).Replace('__PUNKTE__', $punkte)
        $xaml = $xaml.Replace('__MARKE_SCHRIFT__', $markeSchrift).Replace('__MARKE_KANTE__', $markeKante)

        $win = [Windows.Markup.XamlReader]::Parse($xaml)
        foreach ($treffer in [regex]::Matches($xaml, 'x:Name="([^"]+)"')) {
            $teil = $win.FindName($treffer.Groups[1].Value)
            if ($teil) { $ui[$treffer.Groups[1].Value] = $teil }
        }

        $win.Title = $txt.Fenster
        try { $win.Icon = New-Icon } catch { }
        $ui.LinkWas.Inlines.Add($txt.Link)
        $ui.LinkProtokoll.Inlines.Add($txt.Protokoll)
        foreach ($nr in 1..4) { $ui["K${nr}Name"].Text = $txt.Knoten[$nr] }
        $ui.TxtStartTitel.Text = $txt.StartTitel
        $ui.TxtEinstieg.Text = $txt.Einstieg
        $ui.TxtEtikett.Text = $txt.Etikett
        $ui.BtnAendern.Content = $txt.Aendern
        $ui.BtnStart.Content = $txt.Start
        $ui.TxtStartHinweis.Text = $txt.StartHinweis
        $ui.TxtBelegtTitel.Text = $txt.BelegtTitel
        $ui.TxtBelegtText.Text = $txt.BelegtText
        $ui.RunVorschlagVor.Text = $txt.Vorschlag
        $ui.BtnVorschlag.Content = $txt.VorschlagNehmen
        $ui.BtnAnderer.Content = $txt.AndererOrdner
        $ui.TxtLaufText.Text = $txt.LaufText
        $ui.BtnAbbrechen.Content = $txt.Abbrechen
        $ui.P3Titel.Text = $txt.P3Titel
        $ui.RunOrdnerVor.Text = $txt.DeinOrdner
        $ui.BtnSchliessen.Content = $txt.Schliessen
        $ui.BtnMeldungZu.Content = $txt.Schliessen

        $st.Vorgabe = Join-Path $env:USERPROFILE 'Studium'
        if ([string]::IsNullOrWhiteSpace($Ziel)) { Set-Ziel $st.Vorgabe } else { Set-Ziel $Ziel }
        $st.Uhr = New-Object Windows.Threading.DispatcherTimer
        $st.Uhr.Interval = [TimeSpan]::FromMilliseconds(150)

        $win.Add_SourceInitialized({ Set-Titelleiste ($st.Thema -eq 'dunkel') })
        Set-Thema (Get-Thema)
        Show-Ordner $false ''

        if ($Bilder) {
            Save-Bilder
            return $true
        }

        $st.Uhr.Add_Tick({ try { Watch-Lauf } catch { Show-Panne $_ } })
        $ui.BtnStart.Add_Click({ try { Start-Lauf } catch { Show-Panne $_ } })
        $ui.BtnAendern.Add_Click({ try { Select-Ordner } catch { Show-Panne $_ } })
        $ui.BtnAnderer.Add_Click({ try { Select-Ordner } catch { Show-Panne $_ } })
        $ui.BtnVorschlag.Add_Click({
                try {
                    Set-Ziel $st.Vorschlag
                    if ($st.StartGeklickt) { Start-Lauf } else { Show-Ordner $false '' }
                }
                catch { Show-Panne $_ }
            })
        $ui.BtnAbbrechen.Add_Click({ try { Request-Abbruch } catch { Show-Panne $_ } })
        $ui.BtnNochmal.Add_Click({ try { Start-Lauf } catch { Show-Panne $_ } })
        $ui.BtnSchliessen.Add_Click({ $win.Close() })
        $ui.BtnMeldungZu.Add_Click({ $win.Close() })
        $ui.BtnP1.Add_Click({ try { Open-Obsidian } catch { } })
        $ui.BtnP2.Add_Click({ try { [void](Open-Claude) } catch { } })
        $ui.BtnP3.Add_Click({
                try {
                    [Windows.Clipboard]::SetText($satz)
                    $ui.BtnP3.Content = $txt.Kopiert
                }
                catch { }
            })
        $ui.LinkWas.Add_Click({ try { Start-Process $seiteAnleitung } catch { } })
        $ui.LinkProtokoll.Add_Click({
                try {
                    if ($st.Protokoll -and (Test-Path -LiteralPath $st.Protokoll)) {
                        $zeigen = $st.Protokoll
                        try {
                            # Die Ausgabe kommt in der Codepage der Konsole an. Der Editor
                            # liest sie anders, darum eine Fassung in UTF-8 daneben.
                            $seite = [Text.Encoding]::GetEncoding([Globalization.CultureInfo]::CurrentCulture.TextInfo.OEMCodePage)
                            $lesbar = $st.Protokoll + '.lesbar.txt'
                            [IO.File]::WriteAllText($lesbar, $seite.GetString([IO.File]::ReadAllBytes($st.Protokoll)), (New-Object Text.UTF8Encoding $true))
                            $zeigen = $lesbar
                        }
                        catch { }
                        Start-Process -FilePath 'notepad.exe' -ArgumentList (Format-Wert $zeigen)
                    }
                }
                catch { }
            })
        # Das X der Titelleiste: Waehrend des Laufs haelt es an wie "Abbrechen".
        # Ein zweites X beendet den Lauf sofort.
        $win.Add_Closing({
                param($quelle, $ereignis)
                try {
                    if ($st.Zustand -eq 'laeuft') {
                        if (-not $st.AbbruchGewuenscht) {
                            $ereignis.Cancel = $true
                            Request-Abbruch
                        }
                        else {
                            $st.Uhr.Stop()
                            Stop-Kind
                        }
                    }
                }
                catch { }
            })
        $win.Add_ContentRendered({
                try {
                    # Die Startdatei oeffnet PowerShell verkleinert. Windows gibt
                    # das an das erste Fenster weiter, darum hier zurueckholen.
                    $st.Start = [string]$win.WindowState
                    if ($win.WindowState -ne [Windows.WindowState]::Normal) { $win.WindowState = [Windows.WindowState]::Normal }
                    $win.Topmost = $true
                    [void]$win.Activate()
                    $win.Topmost = $false
                    if ($Probe) { Start-Lauf }
                }
                catch { Show-Panne $_ }
            })

        [void]$win.ShowDialog()
        return $true
    }
    catch {
        $meldung = $_.Exception.Message + ' ' + $_.ScriptStackTrace
        if ($Ergebnis -and (-not $st.Gemeldet)) {
            try { [IO.File]::WriteAllLines($Ergebnis, [string[]]@('zustand=panne', ('fehler=' + $meldung)), (New-Object Text.UTF8Encoding $false)) } catch { }
        }
        if ($Probe -or $Bilder) { Write-Host $meldung }
        else {
            try { [void][Windows.MessageBox]::Show(($txt.KeinFenster + [Environment]::NewLine + [Environment]::NewLine + $_.Exception.Message), $txt.Fenster) }
            catch { Write-Host ($txt.KeinFenster + ' ' + $meldung) }
        }
        return $false
    }
    finally {
        if ($st.Uhr) { try { $st.Uhr.Stop() } catch { } }
        Close-Strom
        # Nach einem guten Ende braucht niemand das Protokoll. Sonst bleibt es
        # fuer die Fehlersuche liegen.
        if ($st.LaufOrdner -and ($st.Zustand -eq 'abschluss')) {
            try { Remove-Item -LiteralPath $st.LaufOrdner -Recurse -Force -ErrorAction SilentlyContinue } catch { }
        }
    }
}

$knowLinkedFenster = Start-KnowLinkedFenster `
    -Ziel $Ziel `
    -Probe $Probe `
    -Ergebnis $Ergebnis `
    -Bilder $Bilder `
    -SkriptOrdner $PSScriptRoot

# Fehlercode nur beim Start aus einer Datei. Bei "irm | iex" bleibt PowerShell offen.
if (($knowLinkedFenster -notcontains $true) -and $PSCommandPath) { exit 1 }
