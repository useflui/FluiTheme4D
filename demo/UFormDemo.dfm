object FormDemo: TFormDemo
  Left = 0
  Top = 0
  Caption = 'FluiTheme4D - Demonstra'#231#227'o do Motor de Temas FLUI'
  ClientHeight = 780
  ClientWidth = 1040
  Color = clWhite
  DoubleBuffered = True
  Font.Charset = DEFAULT_CHARSET
  Font.Color = 1775640
  Font.Height = -12
  Font.Name = 'Google Sans'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnShow = FormShow
  PixelsPerInch = 96
  TextHeight = 15
  object pnlLeftHeader: TPanel
    Left = 0
    Top = 0
    Width = 438
    Height = 90
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 2
    object imgFlui: TImage
      Left = 20
      Top = 8
      Width = 174
      Height = 76
      Center = True
      Proportional = True
    end
    object lbTitleSettings: TLabel
      Left = 204
      Top = 28
      Width = 220
      Height = 30
      Caption = 'Configura'#231#245'es | Props'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 1775640
      Font.Height = -21
      Font.Name = 'Google Sans'
      Font.Style = [fsBold]
      ParentFont = False
    end
  end
  object pnlPreviewContainer: TPanel
    Left = 440
    Top = 0
    Width = 600
    Height = 780
    Align = alRight
    BevelOuter = bvNone
    Color = 723209
    ParentBackground = False
    TabOrder = 0
  end
  object ScrollBox1: TScrollBox
    Left = 0
    Top = 90
    Width = 438
    Height = 690
    Anchors = [akLeft, akTop, akBottom]
    BevelInner = bvNone
    BevelOuter = bvNone
    BorderStyle = bsNone
    Color = clWhite
    ParentColor = False
    TabOrder = 1
    object gbModePreset: TGroupBox
      Left = 14
      Top = 6
      Width = 398
      Height = 166
      Caption = ' Modo, Preset e Arredondamento '
      TabOrder = 0
      object lbMode: TLabel
        Left = 14
        Top = 24
        Width = 96
        Height = 15
        Caption = 'Modo (Mode):'
      end
      object lbPreset: TLabel
        Left = 208
        Top = 24
        Width = 112
        Height = 15
        Caption = 'Preset de Cores:'
      end
      object lbRounding: TLabel
        Left = 14
        Top = 76
        Width = 146
        Height = 15
        Caption = 'Estilo de Borda (Rounding):'
      end
      object cbbMode: TComboBox
        Left = 14
        Top = 42
        Width = 178
        Height = 23
        Style = csDropDownList
        TabOrder = 0
        OnChange = cbbModeChange
        Items.Strings = (
          'ftmLight (Claro)'
          'ftmDark (Escuro)'
          'ftmCustom (Personalizado)')
      end
      object cbbPreset: TComboBox
        Left = 208
        Top = 42
        Width = 174
        Height = 23
        Style = csDropDownList
        TabOrder = 1
        OnChange = cbbPresetChange
        Items.Strings = (
          'ftpZinc (Neutro)'
          'ftpBlue (Azul)'
          'ftpViolet (Violeta)'
          'ftpEmerald (Esmeralda)'
          'ftpRose (Rosa)'
          'ftpAmber ('#194'mbar)'
          'ftpIndigo ('#205'ndigo)'
          'ftpSlate (Ard'#243'sia)')
      end
      object cbbRounding: TComboBox
        Left = 14
        Top = 94
        Width = 178
        Height = 23
        Style = csDropDownList
        TabOrder = 2
        OnChange = LiveConfigChange
        Items.Strings = (
          'ftrSharp (0 px)'
          'ftrDefault (8 px)'
          'ftrRounded (14 px)'
          'ftrPill (P'#237'lula)')
      end
      object btnToggleDark: TButton
        Left = 208
        Top = 92
        Width = 174
        Height = 27
        Caption = 'Alternar Claro / Escuro'
        TabOrder = 3
        OnClick = btnToggleDarkClick
      end
      object btnQuickLight: TButton
        Left = 14
        Top = 128
        Width = 178
        Height = 26
        Caption = 'Aplicar Tema Claro'
        TabOrder = 4
        OnClick = btnQuickLightClick
      end
      object btnQuickDark: TButton
        Left = 208
        Top = 128
        Width = 174
        Height = 26
        Caption = 'Aplicar Tema Escuro'
        TabOrder = 5
        OnClick = btnQuickDarkClick
      end
    end
    object gbEngineOpts: TGroupBox
      Left = 14
      Top = 180
      Width = 398
      Height = 86
      Caption = ' Op'#231#245'es do Motor TFluiTheme '
      TabOrder = 1
      object chkTitleBar: TCheckBox
        Left = 14
        Top = 24
        Width = 188
        Height = 17
        Caption = 'Barra de T'#237'tulo Escura (DWM)'
        Checked = True
        State = cbChecked
        TabOrder = 0
        OnClick = LiveConfigChange
      end
      object chkStdControls: TCheckBox
        Left = 208
        Top = 24
        Width = 182
        Height = 17
        Caption = 'Tematizar VCL Padr'#227'o'
        TabOrder = 1
        OnClick = LiveConfigChange
      end
      object chkApplyRounding: TCheckBox
        Left = 14
        Top = 52
        Width = 188
        Height = 17
        Caption = 'Propagar Arredondamento'
        Checked = True
        State = cbChecked
        TabOrder = 2
        OnClick = LiveConfigChange
      end
      object chkApplyFont: TCheckBox
        Left = 208
        Top = 52
        Width = 182
        Height = 17
        Caption = 'Propagar Google Sans'
        TabOrder = 3
        OnClick = LiveConfigChange
      end
    end
    object gbCustomPalette: TGroupBox
      Left = 14
      Top = 274
      Width = 398
      Height = 192
      Caption = ' Paleta Personalizada (Tokens BGR) '
      TabOrder = 2
      object lbBg: TLabel
        Left = 14
        Top = 22
        Width = 120
        Height = 15
        Caption = 'Fundo (Background):'
      end
      object lbSurf: TLabel
        Left = 208
        Top = 22
        Width = 126
        Height = 15
        Caption = 'Superf'#237'cie (Surface):'
      end
      object lbPrim: TLabel
        Left = 14
        Top = 74
        Width = 114
        Height = 15
        Caption = 'Prim'#225'ria (Primary):'
      end
      object lbBord: TLabel
        Left = 208
        Top = 74
        Width = 96
        Height = 15
        Caption = 'Borda (Border):'
      end
      object lbText: TLabel
        Left = 14
        Top = 126
        Width = 124
        Height = 15
        Caption = 'Texto (TextPrimary):'
      end
      object lbDang: TLabel
        Left = 208
        Top = 126
        Width = 104
        Height = 15
        Caption = 'Perigo (Danger):'
      end
      object cbBackground: TColorBox
        Left = 14
        Top = 40
        Width = 178
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 0
        OnChange = CustomColorChange
      end
      object cbSurface: TColorBox
        Left = 208
        Top = 40
        Width = 174
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 1
        OnChange = CustomColorChange
      end
      object cbPrimary: TColorBox
        Left = 14
        Top = 92
        Width = 178
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 2
        OnChange = CustomColorChange
      end
      object cbBorder: TColorBox
        Left = 208
        Top = 92
        Width = 174
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 3
        OnChange = CustomColorChange
      end
      object cbTextPrimary: TColorBox
        Left = 14
        Top = 144
        Width = 178
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 4
        OnChange = CustomColorChange
      end
      object cbDanger: TColorBox
        Left = 208
        Top = 144
        Width = 174
        Height = 22
        Style = [cbStandardColors, cbExtendedColors, cbCustomColor]
        TabOrder = 5
        OnChange = CustomColorChange
      end
    end
    object gbJsonTools: TGroupBox
      Left = 14
      Top = 474
      Width = 398
      Height = 202
      Caption = ' Exporta'#231#227'o / Importa'#231#227'o JSON '
      TabOrder = 3
      object memJson: TMemo
        Left = 14
        Top = 24
        Width = 368
        Height = 128
        Font.Charset = DEFAULT_CHARSET
        Font.Color = 1775640
        Font.Height = -11
        Font.Name = 'Consolas'
        Font.Style = []
        ParentFont = False
        ScrollBars = ssVertical
        TabOrder = 0
      end
      object btnExportJson: TButton
        Left = 14
        Top = 160
        Width = 178
        Height = 27
        Caption = 'Exportar Tema (JSON)'
        TabOrder = 1
        OnClick = btnExportJsonClick
      end
      object btnImportJson: TButton
        Left = 208
        Top = 160
        Width = 174
        Height = 27
        Caption = 'Importar JSON Acima'
        TabOrder = 2
        OnClick = btnImportJsonClick
      end
    end
  end
end
