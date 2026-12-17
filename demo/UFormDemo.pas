unit UFormDemo;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.Types,
  System.UITypes,
  System.Math,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.Dialogs,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  Vcl.Imaging.pngimage,
  Winapi.GDIPAPI,
  Winapi.GDIPOBJ,
  FluiTheme.Types,
  FluiTheme.Manager,
  FluiTheme4D;

type
  TFluiThemeDashboard = class(TCustomControl, IFluiThemeAware)
  private
    FTheme: TFluiTheme;
    FRounding: Integer;
    FSwitch1On: Boolean;
    FSwitch2On: Boolean;
    FActiveButtonIdx: Integer;
    FLastActionText: string;
    FBroadcastCount: Integer;
    FBtnRects: array[0..2] of TGPRectF;
    FSwitchRects: array[0..1] of TGPRectF;

    function ColorToGDIP(AColor: TColor; AAlpha: Byte = 255): TGPColor;
    function CreateRoundedPath(const ARect: TGPRectF; ARadius: Single): TGPGraphicsPath;
    function CreateFontFamilySafe(const AFontName: string): TGPFontFamily;
    procedure DrawTextGP(AGraphics: TGPGraphics; const AText: string;
      const AFontName: string; ASize: Single; AStyle: Integer;
      const ARect: TGPRectF; AHAlign, AVAlign: TStringAlignment;
      AColor: TColor; AAlpha: Byte = 255);
    procedure DrawCard(AGraphics: TGPGraphics; const ARect: TGPRectF;
      AFill, ABorder: TColor; ARadius: Single);
    procedure DrawPillBadge(AGraphics: TGPGraphics; const ARect: TGPRectF;
      const AText: string; ABgColor, ATextColor: TColor);
    procedure DrawSwitchWidget(AGraphics: TGPGraphics; const ARect: TGPRectF;
      AChecked: Boolean; APal: TFluiThemePalette);
    procedure WMFluiThemeChanged(var Message: TMessage); message WM_FLUI_THEME_CHANGED;
    procedure WMEraseBkgnd(var Message: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
      X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
    procedure ApplyFluiTheme(Sender: TObject);
    property LastActionText: string read FLastActionText write FLastActionText;
  end;

  TFormDemo = class(TForm)
    pnlLeftHeader: TPanel;
    imgFlui: TImage;
    lbTitleSettings: TLabel;
    pnlPreviewContainer: TPanel;
    ScrollBox1: TScrollBox;
    gbModePreset: TGroupBox;
    lbMode: TLabel;
    lbPreset: TLabel;
    lbRounding: TLabel;
    cbbMode: TComboBox;
    cbbPreset: TComboBox;
    cbbRounding: TComboBox;
    btnToggleDark: TButton;
    btnQuickLight: TButton;
    btnQuickDark: TButton;
    gbEngineOpts: TGroupBox;
    chkTitleBar: TCheckBox;
    chkStdControls: TCheckBox;
    chkApplyRounding: TCheckBox;
    chkApplyFont: TCheckBox;
    gbCustomPalette: TGroupBox;
    lbBg: TLabel;
    lbSurf: TLabel;
    lbPrim: TLabel;
    lbBord: TLabel;
    lbText: TLabel;
    lbDang: TLabel;
    cbBackground: TColorBox;
    cbSurface: TColorBox;
    cbPrimary: TColorBox;
    cbBorder: TColorBox;
    cbTextPrimary: TColorBox;
    cbDanger: TColorBox;
    gbJsonTools: TGroupBox;
    memJson: TMemo;
    btnExportJson: TButton;
    btnImportJson: TButton;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure cbbModeChange(Sender: TObject);
    procedure cbbPresetChange(Sender: TObject);
    procedure LiveConfigChange(Sender: TObject);
    procedure CustomColorChange(Sender: TObject);
    procedure btnToggleDarkClick(Sender: TObject);
    procedure btnQuickLightClick(Sender: TObject);
    procedure btnQuickDarkClick(Sender: TObject);
    procedure btnExportJsonClick(Sender: TObject);
    procedure btnImportJsonClick(Sender: TObject);
  private
    FLoadedFontPath: string;
    FUpdatingUI: Boolean;
    FInitialShown: Boolean;
    FTheme: TFluiTheme;
    FDashboard: TFluiThemeDashboard;
    procedure RegisterGoogleSansFont;
    procedure UnregisterGoogleSansFont;
    procedure LoadFluiLogo;
    procedure SyncControlsFromTheme;
    procedure HandleThemeChange(Sender: TObject);
  end;

var
  FormDemo: TFormDemo;

implementation

{$R *.dfm}

const
  FLUI_FR_PRIVATE = $10;

function PtInGPRectF(AX, AY: Single; const ARect: TGPRectF): Boolean;
begin
  Result := (AX >= ARect.X) and (AX <= ARect.X + ARect.Width) and
            (AY >= ARect.Y) and (AY <= ARect.Y + ARect.Height);
end;

{ TFluiThemeDashboard }

constructor TFluiThemeDashboard.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  ControlStyle := ControlStyle + [csOpaque, csClickEvents];
  DoubleBuffered := True;
  Cursor := crHandPoint;
  FRounding := 10;
  FSwitch1On := True;
  FSwitch2On := False;
  FActiveButtonIdx := 0;
  FLastActionText := 'Motor pronto • IFluiThemeAware + RTTI (17 componentes) ativos';
  FBroadcastCount := 0;
end;

procedure TFluiThemeDashboard.ApplyFluiTheme(Sender: TObject);
begin
  if Sender is TFluiTheme then
  begin
    FTheme := TFluiTheme(Sender);
    if FTheme.ApplyRounding then
      FRounding := System.Math.Min(18, FluiResolveRounding(FTheme.RoundingStyle, FTheme.DefaultRounding))
    else
      FRounding := 10;
    Color := FTheme.Palette.Background;
    Invalidate;
  end;
end;

procedure TFluiThemeDashboard.WMFluiThemeChanged(var Message: TMessage);
begin
  Inc(FBroadcastCount);
  Invalidate;
end;

procedure TFluiThemeDashboard.WMEraseBkgnd(var Message: TWMEraseBkgnd);
begin
  Message.Result := 1;
end;

function TFluiThemeDashboard.ColorToGDIP(AColor: TColor; AAlpha: Byte): TGPColor;
var
  LRGB: COLORREF;
begin
  LRGB := ColorToRGB(AColor);
  Result := MakeColor(AAlpha, GetRValue(LRGB), GetGValue(LRGB), GetBValue(LRGB));
end;

function TFluiThemeDashboard.CreateRoundedPath(const ARect: TGPRectF;
  ARadius: Single): TGPGraphicsPath;
var
  LR, LDiam, LRight, LBottom: Single;
begin
  Result := TGPGraphicsPath.Create;
  if (ARect.Width <= 0.1) or (ARect.Height <= 0.1) then
    Exit;

  LR := System.Math.Max(0.0, System.Math.Min(ARadius, System.Math.Min(ARect.Width, ARect.Height) * 0.5));
  if LR <= 0.5 then
  begin
    Result.AddRectangle(ARect);
    Exit;
  end;

  LDiam := LR * 2.0;
  LRight := ARect.X + ARect.Width;
  LBottom := ARect.Y + ARect.Height;
  Result.AddArc(ARect.X, ARect.Y, LDiam, LDiam, 180.0, 90.0);
  Result.AddArc(LRight - LDiam, ARect.Y, LDiam, LDiam, 270.0, 90.0);
  Result.AddArc(LRight - LDiam, LBottom - LDiam, LDiam, LDiam, 0.0, 90.0);
  Result.AddArc(ARect.X, LBottom - LDiam, LDiam, LDiam, 90.0, 90.0);
  Result.CloseFigure;
end;

function TFluiThemeDashboard.CreateFontFamilySafe(const AFontName: string): TGPFontFamily;
begin
  Result := TGPFontFamily.Create(AFontName);
  if Result.GetLastStatus <> Ok then
  begin
    Result.Free;
    Result := TGPFontFamily.Create('Segoe UI');
    if Result.GetLastStatus <> Ok then
    begin
      Result.Free;
      Result := TGPFontFamily.GenericSansSerif.Clone;
    end;
  end;
end;

procedure TFluiThemeDashboard.DrawTextGP(AGraphics: TGPGraphics;
  const AText, AFontName: string; ASize: Single; AStyle: Integer;
  const ARect: TGPRectF; AHAlign, AVAlign: TStringAlignment;
  AColor: TColor; AAlpha: Byte);
var
  LFam: TGPFontFamily;
  LFnt: TGPFont;
  LFmt: TGPStringFormat;
  LBrush: TGPSolidBrush;
begin
  if (AText = '') or (ARect.Width <= 1.0) or (ARect.Height <= 1.0) then
    Exit;

  LFam := CreateFontFamilySafe(AFontName);
  try
    LFnt := TGPFont.Create(LFam, ASize, AStyle, UnitPoint);
    try
      LFmt := TGPStringFormat.Create;
      try
        LFmt.SetAlignment(AHAlign);
        LFmt.SetLineAlignment(AVAlign);
        LFmt.SetTrimming(StringTrimmingEllipsisCharacter);
        LFmt.SetFormatFlags(StringFormatFlagsNoWrap);
        LBrush := TGPSolidBrush.Create(ColorToGDIP(AColor, AAlpha));
        try
          AGraphics.DrawString(AText, -1, LFnt, ARect, LFmt, LBrush);
        finally
          LBrush.Free;
        end;
      finally
        LFmt.Free;
      end;
    finally
      LFnt.Free;
    end;
  finally
    LFam.Free;
  end;
end;

procedure TFluiThemeDashboard.DrawCard(AGraphics: TGPGraphics;
  const ARect: TGPRectF; AFill, ABorder: TColor; ARadius: Single);
var
  LPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
begin
  LPath := CreateRoundedPath(ARect, ARadius);
  try
    LBrush := TGPSolidBrush.Create(ColorToGDIP(AFill));
    try
      AGraphics.FillPath(LBrush, LPath);
    finally
      LBrush.Free;
    end;

    LPen := TGPPen.Create(ColorToGDIP(ABorder), 1.0);
    try
      AGraphics.DrawPath(LPen, LPath);
    finally
      LPen.Free;
    end;
  finally
    LPath.Free;
  end;
end;

procedure TFluiThemeDashboard.DrawPillBadge(AGraphics: TGPGraphics;
  const ARect: TGPRectF; const AText: string; ABgColor, ATextColor: TColor);
var
  LPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
begin
  LPath := CreateRoundedPath(ARect, ARect.Height * 0.5);
  try
    LBrush := TGPSolidBrush.Create(ColorToGDIP(ABgColor, 44));
    try
      AGraphics.FillPath(LBrush, LPath);
    finally
      LBrush.Free;
    end;

    LPen := TGPPen.Create(ColorToGDIP(ABgColor, 140), 1.0);
    try
      AGraphics.DrawPath(LPen, LPath);
    finally
      LPen.Free;
    end;
  finally
    LPath.Free;
  end;

  DrawTextGP(AGraphics, AText, 'Google Sans', 8.0, FontStyleBold, ARect,
    StringAlignmentCenter, StringAlignmentCenter, ATextColor);
end;

procedure TFluiThemeDashboard.DrawSwitchWidget(AGraphics: TGPGraphics;
  const ARect: TGPRectF; AChecked: Boolean; APal: TFluiThemePalette);
var
  LTrackPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LThumbD: Single;
  LThumbX: Single;
  LTrackColor: TColor;
begin
  if AChecked then
    LTrackColor := APal.Primary
  else
    LTrackColor := APal.BorderHover;

  LTrackPath := CreateRoundedPath(ARect, ARect.Height * 0.5);
  try
    LBrush := TGPSolidBrush.Create(ColorToGDIP(LTrackColor));
    try
      AGraphics.FillPath(LBrush, LTrackPath);
    finally
      LBrush.Free;
    end;
  finally
    LTrackPath.Free;
  end;

  LThumbD := ARect.Height - 4.0;
  if AChecked then
    LThumbX := ARect.X + ARect.Width - LThumbD - 2.0
  else
    LThumbX := ARect.X + 2.0;

  LBrush := TGPSolidBrush.Create(ColorToGDIP(FLUI_WHITE));
  try
    AGraphics.FillEllipse(LBrush, LThumbX, ARect.Y + 2.0, LThumbD, LThumbD);
  finally
    LBrush.Free;
  end;
end;

procedure TFluiThemeDashboard.MouseDown(Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  I: Integer;
begin
  inherited MouseDown(Button, Shift, X, Y);
  if Button <> mbLeft then
    Exit;

  for I := 0 to 2 do
  begin
    if PtInGPRectF(X, Y, FBtnRects[I]) then
    begin
      FActiveButtonIdx := I;
      case I of
        0: FLastActionText := 'Ação disparada: Botão Primário (Primary / PrimaryText)';
        1: FLastActionText := 'Ação disparada: Botão Secundário (Secondary / Border)';
        2: FLastActionText := 'Ação disparada: Botão Destrutivo (Danger)';
      end;
      Invalidate;
      Exit;
    end;
  end;

  if PtInGPRectF(X, Y, FSwitchRects[0]) then
  begin
    FSwitch1On := not FSwitch1On;
    FLastActionText := Format('Switch 1 alternado -> %s', [BoolToStr(FSwitch1On, True)]);
    Invalidate;
    Exit;
  end;

  if PtInGPRectF(X, Y, FSwitchRects[1]) then
  begin
    FSwitch2On := not FSwitch2On;
    FLastActionText := Format('Switch 2 alternado -> %s', [BoolToStr(FSwitch2On, True)]);
    Invalidate;
    Exit;
  end;
end;

procedure TFluiThemeDashboard.Paint;
var
  LBuf: TBitmap;
  LG: TGPGraphics;
  LPal: TFluiThemePalette;
  LFontName: string;
  LCardR: Single;
  LBtnR: Single;
  LModeLabel: string;
  LModeColor: TColor;
  LRect: TGPRectF;
  LSubRect: TGPRectF;
  LPath: TGPGraphicsPath;
  LBrush: TGPSolidBrush;
  LPen: TGPPen;
  I: Integer;
  LStepW: Single;
  LSwatches: array[0..7] of record
    Name: string;
    Col: TColor;
  end;
  LSwW: Single;
begin
  if (ClientWidth <= 0) or (ClientHeight <= 0) then
    Exit;

  if FTheme <> nil then
  begin
    LPal := FTheme.Palette;
    if FTheme.ApplyFont and (FTheme.FontName <> '') then
      LFontName := FTheme.FontName
    else
      LFontName := 'Google Sans';
  end
  else
  begin
    LPal := TFluiThemeManager.Instance.ActivePalette;
    LFontName := 'Google Sans';
  end;

  LCardR := System.Math.Min(16.0, FRounding);
  LBtnR := System.Math.Min(16.0, FRounding);

  LBuf := TBitmap.Create;
  try
    LBuf.PixelFormat := pf32bit;
    LBuf.SetSize(ClientWidth, ClientHeight);
    LBuf.Canvas.Brush.Style := bsSolid;
    LBuf.Canvas.Brush.Color := LPal.Background;
    LBuf.Canvas.FillRect(ClientRect);

    LG := TGPGraphics.Create(LBuf.Canvas.Handle);
    try
      LG.SetSmoothingMode(SmoothingModeAntiAlias);
      LG.SetPixelOffsetMode(PixelOffsetModeHighQuality);
      LG.SetTextRenderingHint(TextRenderingHintAntiAliasGridFit);

      // ================================================================
      // 1. HEADER CARD (Title + Mode Pill + 3 Action Buttons)
      // ================================================================
      LRect := MakeRect(20.0, 18.0, ClientWidth - 40.0, 128.0);
      DrawCard(LG, LRect, LPal.Surface, LPal.Border, LCardR);

      DrawTextGP(LG, 'Painel FLUI • Preview em Tempo Real', LFontName, 13.0, FontStyleBold,
        MakeRect(38.0, 32.0, 360.0, 24.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextPrimary);

      DrawTextGP(LG, 'IFluiThemeAware + RTTI sincronizando 17 componentes instantaneamente', LFontName, 8.5, FontStyleRegular,
        MakeRect(38.0, 56.0, 440.0, 18.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextSecondary);

      if (FTheme <> nil) and (FTheme.Mode = ftmDark) then
      begin
        LModeLabel := 'DARK MODE';
        LModeColor := LPal.Primary;
      end
      else if (FTheme <> nil) and (FTheme.Mode = ftmCustom) then
      begin
        LModeLabel := 'CUSTOM';
        LModeColor := LPal.Warning;
      end
      else
      begin
        LModeLabel := 'LIGHT MODE';
        LModeColor := LPal.Success;
      end;

      DrawPillBadge(LG, MakeRect(ClientWidth - 134.0, 34.0, 96.0, 24.0), LModeLabel, LModeColor, LModeColor);

      // Action Buttons (Primary, Secondary, Danger)
      FBtnRects[0] := MakeRect(38.0, 88.0, 152.0, 38.0);
      FBtnRects[1] := MakeRect(202.0, 88.0, 148.0, 38.0);
      FBtnRects[2] := MakeRect(362.0, 88.0, 148.0, 38.0);

      // Primary Button
      DrawCard(LG, FBtnRects[0], LPal.Primary, LPal.PrimaryHover, LBtnR);
      DrawTextGP(LG, 'Salvar Alterações', LFontName, 9.0, FontStyleBold,
        FBtnRects[0], StringAlignmentCenter, StringAlignmentCenter, LPal.PrimaryText);

      // Secondary Button
      DrawCard(LG, FBtnRects[1], LPal.Secondary, LPal.Border, LBtnR);
      DrawTextGP(LG, 'Exportar Relatório', LFontName, 9.0, FontStyleBold,
        FBtnRects[1], StringAlignmentCenter, StringAlignmentCenter, LPal.SecondaryText);

      // Destructive Button
      DrawCard(LG, FBtnRects[2], LPal.Danger, LPal.Danger, LBtnR);
      DrawTextGP(LG, 'Excluir Registro', LFontName, 9.0, FontStyleBold,
        FBtnRects[2], StringAlignmentCenter, StringAlignmentCenter, FLUI_WHITE);

      // ================================================================
      // 2. FORM INPUTS, SWITCHES & SEMANTIC BADGES CARD
      // ================================================================
      LRect := MakeRect(20.0, 160.0, ClientWidth - 40.0, 198.0);
      DrawCard(LG, LRect, LPal.Surface, LPal.Border, LCardR);

      DrawTextGP(LG, 'Controles de Formulário, Switches e Estados Semânticos', LFontName, 10.5, FontStyleBold,
        MakeRect(38.0, 174.0, 480.0, 20.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextPrimary);

      // Left column: Input with Focus Ring + Select box
      DrawTextGP(LG, 'E-mail Corporativo (Focado)', LFontName, 8.2, FontStyleBold,
        MakeRect(38.0, 202.0, 240.0, 16.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextSecondary);

      LSubRect := MakeRect(38.0, 222.0, 248.0, 34.0);
      LPath := CreateRoundedPath(MakeRect(LSubRect.X - 2.5, LSubRect.Y - 2.5, LSubRect.Width + 5.0, LSubRect.Height + 5.0),
        System.Math.Min(14.0, LBtnR + 2.0));
      try
        LPen := TGPPen.Create(ColorToGDIP(LPal.FocusRing, 90), 2.5);
        try
          LG.DrawPath(LPen, LPath);
        finally
          LPen.Free;
        end;
      finally
        LPath.Free;
      end;
      DrawCard(LG, LSubRect, LPal.SurfaceElevated, LPal.Primary, System.Math.Min(12.0, LBtnR));
      DrawTextGP(LG, 'engenharia@fluicomponents.dev', LFontName, 8.8, FontStyleRegular,
        MakeRect(LSubRect.X + 12.0, LSubRect.Y, LSubRect.Width - 20.0, LSubRect.Height),
        StringAlignmentNear, StringAlignmentCenter, LPal.TextPrimary);

      DrawTextGP(LG, 'Escopo de Aplicação (TFluiComboBox4D)', LFontName, 8.2, FontStyleBold,
        MakeRect(38.0, 268.0, 248.0, 16.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextSecondary);

      LSubRect := MakeRect(38.0, 288.0, 248.0, 34.0);
      DrawCard(LG, LSubRect, LPal.SurfaceElevated, LPal.Border, System.Math.Min(12.0, LBtnR));
      DrawTextGP(LG, 'Todos os Formulários (ftsGlobal)', LFontName, 8.8, FontStyleRegular,
        MakeRect(LSubRect.X + 12.0, LSubRect.Y, LSubRect.Width - 34.0, LSubRect.Height),
        StringAlignmentNear, StringAlignmentCenter, LPal.TextPrimary);
      DrawTextGP(LG, 'v', LFontName, 8.5, FontStyleBold,
        MakeRect(LSubRect.X + LSubRect.Width - 26.0, LSubRect.Y, 18.0, LSubRect.Height),
        StringAlignmentCenter, StringAlignmentCenter, LPal.TextMuted);

      // Right column: Interactive Switches + Semantic Badges
      DrawTextGP(LG, 'Sincronização Automática', LFontName, 8.8, FontStyleBold,
        MakeRect(306.0, 212.0, 180.0, 18.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextPrimary);
      DrawTextGP(LG, 'Propaga cores via RTTI', LFontName, 7.8, FontStyleRegular,
        MakeRect(306.0, 230.0, 180.0, 15.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextSecondary);
      FSwitchRects[0] := MakeRect(ClientWidth - 82.0, 218.0, 42.0, 22.0);
      DrawSwitchWidget(LG, FSwitchRects[0], FSwitch1On, LPal);

      DrawTextGP(LG, 'Alertas de Segurança', LFontName, 8.8, FontStyleBold,
        MakeRect(306.0, 260.0, 180.0, 18.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextPrimary);
      DrawTextGP(LG, 'Notificações Toast FLUI', LFontName, 7.8, FontStyleRegular,
        MakeRect(306.0, 278.0, 180.0, 15.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextSecondary);
      FSwitchRects[1] := MakeRect(ClientWidth - 82.0, 266.0, 42.0, 22.0);
      DrawSwitchWidget(LG, FSwitchRects[1], FSwitch2On, LPal);

      // Semantic Status Pills
      DrawPillBadge(LG, MakeRect(306.0, 312.0, 62.0, 24.0), 'Sucesso', LPal.Success, LPal.Success);
      DrawPillBadge(LG, MakeRect(374.0, 312.0, 58.0, 24.0), 'Alerta', LPal.Warning, LPal.Warning);
      DrawPillBadge(LG, MakeRect(438.0, 312.0, 56.0, 24.0), 'Perigo', LPal.Danger, LPal.Danger);
      DrawPillBadge(LG, MakeRect(500.0, 312.0, 56.0, 24.0), 'Info', LPal.Info, LPal.Info);

      // ================================================================
      // 3. METRIC CARDS & PROGRESS / GAUGE ROW (3 Cards)
      // ================================================================
      // Card 3A: Revenue + Linear Progress
      LRect := MakeRect(20.0, 372.0, 178.0, 146.0);
      DrawCard(LG, LRect, LPal.Surface, LPal.Border, LCardR);
      DrawTextGP(LG, 'Receita Mensal', LFontName, 8.5, FontStyleBold,
        MakeRect(34.0, 386.0, 140.0, 16.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextSecondary);
      DrawTextGP(LG, 'R$ 84.290', LFontName, 16.0, FontStyleBold,
        MakeRect(34.0, 408.0, 150.0, 28.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextPrimary);
      DrawTextGP(LG, '+18,4% vs mês anterior', LFontName, 7.8, FontStyleBold,
        MakeRect(34.0, 438.0, 150.0, 16.0), StringAlignmentNear, StringAlignmentCenter, LPal.Success);

      // Mini Linear Progress
      LSubRect := MakeRect(34.0, 466.0, 150.0, 8.0);
      LPath := CreateRoundedPath(LSubRect, 4.0);
      try
        LBrush := TGPSolidBrush.Create(ColorToGDIP(LPal.SurfaceMuted));
        try LG.FillPath(LBrush, LPath); finally LBrush.Free; end;
      finally LPath.Free; end;
      LPath := CreateRoundedPath(MakeRect(34.0, 466.0, 150.0 * 0.78, 8.0), 4.0);
      try
        LBrush := TGPSolidBrush.Create(ColorToGDIP(LPal.Primary));
        try LG.FillPath(LBrush, LPath); finally LBrush.Free; end;
      finally LPath.Free; end;
      DrawTextGP(LG, 'Meta: 78% concluída', LFontName, 7.5, FontStyleRegular,
        MakeRect(34.0, 482.0, 150.0, 16.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextMuted);

      // Card 3B: Uptime + Segmented Steps
      LRect := MakeRect(211.0, 372.0, 178.0, 146.0);
      DrawCard(LG, LRect, LPal.Surface, LPal.Border, LCardR);
      DrawTextGP(LG, 'Disponibilidade API', LFontName, 8.5, FontStyleBold,
        MakeRect(225.0, 386.0, 150.0, 16.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextSecondary);
      DrawTextGP(LG, '99,94%', LFontName, 16.0, FontStyleBold,
        MakeRect(225.0, 408.0, 150.0, 28.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextPrimary);
      DrawTextGP(LG, 'Serviços operacionais', LFontName, 7.8, FontStyleBold,
        MakeRect(225.0, 438.0, 150.0, 16.0), StringAlignmentNear, StringAlignmentCenter, LPal.Info);

      LStepW := (150.0 - 16.0) / 5.0;
      for I := 0 to 4 do
      begin
        LPath := CreateRoundedPath(MakeRect(225.0 + I * (LStepW + 4.0), 466.0, LStepW, 8.0), 4.0);
        try
          if I < 4 then
            LBrush := TGPSolidBrush.Create(ColorToGDIP(LPal.Success))
          else
            LBrush := TGPSolidBrush.Create(ColorToGDIP(LPal.SurfaceMuted));
          try LG.FillPath(LBrush, LPath); finally LBrush.Free; end;
        finally LPath.Free; end;
      end;
      DrawTextGP(LG, 'Etapa 4 de 5 • Ativo', LFontName, 7.5, FontStyleRegular,
        MakeRect(225.0, 482.0, 150.0, 16.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextMuted);

      // Card 3C: Circular Ring Gauge
      LRect := MakeRect(402.0, 372.0, 178.0, 146.0);
      DrawCard(LG, LRect, LPal.Surface, LPal.Border, LCardR);
      DrawTextGP(LG, 'Uso do Cluster', LFontName, 8.5, FontStyleBold,
        MakeRect(412.0, 384.0, 158.0, 16.0), StringAlignmentCenter, StringAlignmentCenter, LPal.TextSecondary);

      LSubRect := MakeRect(453.0, 412.0, 76.0, 76.0);
      LPen := TGPPen.Create(ColorToGDIP(LPal.SurfaceMuted), 8.0);
      try LG.DrawEllipse(LPen, LSubRect); finally LPen.Free; end;
      LPen := TGPPen.Create(ColorToGDIP(LPal.Primary), 8.0);
      try
        LPen.SetStartCap(LineCapRound);
        LPen.SetEndCap(LineCapRound);
        LG.DrawArc(LPen, LSubRect, -90.0, 360.0 * 0.68);
      finally LPen.Free; end;
      DrawTextGP(LG, '68%', LFontName, 12.5, FontStyleBold,
        LSubRect, StringAlignmentCenter, StringAlignmentCenter, LPal.TextPrimary);
      DrawTextGP(LG, 'Performance ideal', LFontName, 7.5, FontStyleRegular,
        MakeRect(412.0, 494.0, 158.0, 16.0), StringAlignmentCenter, StringAlignmentCenter, LPal.TextMuted);

      // ================================================================
      // 4. PALETTE TOKENS SWATCH STRIP CARD
      // ================================================================
      LRect := MakeRect(20.0, 532.0, ClientWidth - 40.0, 178.0);
      DrawCard(LG, LRect, LPal.Surface, LPal.Border, LCardR);

      DrawTextGP(LG, 'Tokens Ativos da Paleta (TFluiThemePalette)', LFontName, 10.5, FontStyleBold,
        MakeRect(38.0, 546.0, 420.0, 20.0), StringAlignmentNear, StringAlignmentCenter, LPal.TextPrimary);

      LSwatches[0].Name := 'Background'; LSwatches[0].Col := LPal.Background;
      LSwatches[1].Name := 'Surface';    LSwatches[1].Col := LPal.Surface;
      LSwatches[2].Name := 'Elevated';   LSwatches[2].Col := LPal.SurfaceElevated;
      LSwatches[3].Name := 'Border';     LSwatches[3].Col := LPal.Border;
      LSwatches[4].Name := 'Primary';    LSwatches[4].Col := LPal.Primary;
      LSwatches[5].Name := 'Success';    LSwatches[5].Col := LPal.Success;
      LSwatches[6].Name := 'Warning';    LSwatches[6].Col := LPal.Warning;
      LSwatches[7].Name := 'Danger';     LSwatches[7].Col := LPal.Danger;

      LSwW := (ClientWidth - 76.0 - 7.0 * 8.0) / 8.0;
      for I := 0 to 7 do
      begin
        LSubRect := MakeRect(38.0 + I * (LSwW + 8.0), 578.0, LSwW, 66.0);
        DrawCard(LG, LSubRect, LSwatches[I].Col, LPal.BorderHover, 8.0);
        DrawTextGP(LG, LSwatches[I].Name, LFontName, 7.5, FontStyleBold,
          MakeRect(LSubRect.X - 4.0, 650.0, LSwW + 8.0, 15.0),
          StringAlignmentCenter, StringAlignmentCenter, LPal.TextPrimary);
        DrawTextGP(LG, FluiColorToHex(LSwatches[I].Col), 'Consolas', 7.2, FontStyleRegular,
          MakeRect(LSubRect.X - 4.0, 666.0, LSwW + 8.0, 14.0),
          StringAlignmentCenter, StringAlignmentCenter, LPal.TextMuted);
      end;

      // ================================================================
      // 5. LIVE ENGINE STATUS FOOTER
      // ================================================================
      LRect := MakeRect(20.0, 722.0, ClientWidth - 40.0, 40.0);
      DrawCard(LG, LRect, LPal.SurfaceElevated, LPal.Border, System.Math.Min(10.0, LCardR));
      DrawTextGP(LG, Format('%s  |  WM_FLUI_THEME_CHANGED: %dx', [FLastActionText, FBroadcastCount]),
        LFontName, 8.2, FontStyleBold,
        MakeRect(34.0, 722.0, ClientWidth - 68.0, 40.0),
        StringAlignmentNear, StringAlignmentCenter, LPal.Primary);
    finally
      LG.Free;
    end;

    Canvas.Draw(0, 0, LBuf);
  finally
    LBuf.Free;
  end;
end;

{ TFormDemo }

procedure TFormDemo.RegisterGoogleSansFont;
var
  LBaseDir: string;
  LCandidates: array[0..3] of string;
  I: Integer;
begin
  FLoadedFontPath := '';
  LBaseDir := ExtractFilePath(ParamStr(0));
  LCandidates[0] := LBaseDir + 'fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';
  LCandidates[1] := LBaseDir + '..\fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';
  LCandidates[2] := LBaseDir + '..\..\fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';
  LCandidates[3] := LBaseDir + '..\..\..\fonts-style\GoogleSans-VariableFont_GRAD,opsz,wght.ttf';

  for I := Low(LCandidates) to High(LCandidates) do
  begin
    if FileExists(LCandidates[I]) then
    begin
      if AddFontResourceEx(PChar(LCandidates[I]), FLUI_FR_PRIVATE, nil) > 0 then
      begin
        FLoadedFontPath := LCandidates[I];
        Font.Name := 'Google Sans';
        lbTitleSettings.Font.Name := 'Google Sans';
      end;
      Break;
    end;
  end;
end;

procedure TFormDemo.UnregisterGoogleSansFont;
begin
  if FLoadedFontPath <> '' then
  begin
    RemoveFontResourceEx(PChar(FLoadedFontPath), FLUI_FR_PRIVATE, nil);
    FLoadedFontPath := '';
  end;
end;

procedure TFormDemo.LoadFluiLogo;
var
  LStream: TResourceStream;
  LPng: TPngImage;
  LBaseDir: string;
  LCandidates: array[0..3] of string;
  I: Integer;
begin
  if FindResource(HInstance, 'FLUI_LOGO', RT_RCDATA) <> 0 then
  begin
    LStream := TResourceStream.Create(HInstance, 'FLUI_LOGO', RT_RCDATA);
    try
      LPng := TPngImage.Create;
      try
        LPng.LoadFromStream(LStream);
        imgFlui.Picture.Assign(LPng);
        Exit;
      finally
        LPng.Free;
      end;
    finally
      LStream.Free;
    end;
  end;

  LBaseDir := ExtractFilePath(ParamStr(0));
  LCandidates[0] := LBaseDir + 'assets\FLUI-logo.png';
  LCandidates[1] := LBaseDir + '..\assets\FLUI-logo.png';
  LCandidates[2] := LBaseDir + '..\..\assets\FLUI-logo.png';
  LCandidates[3] := LBaseDir + '..\..\..\assets\FLUI-logo.png';

  for I := Low(LCandidates) to High(LCandidates) do
  begin
    if FileExists(LCandidates[I]) then
    begin
      imgFlui.Picture.LoadFromFile(LCandidates[I]);
      Exit;
    end;
  end;
end;

procedure TFormDemo.FormCreate(Sender: TObject);
begin
  RegisterGoogleSansFont;
  LoadFluiLogo;

  FDashboard := TFluiThemeDashboard.Create(Self);
  FDashboard.Parent := pnlPreviewContainer;
  FDashboard.Align := alClient;

  FTheme := TFluiTheme.Create(Self);
  FTheme.AutoApply := False;
  FTheme.ThemeForm := False;
  FTheme.ThemeWindowTitleBar := True;
  FTheme.ThemeStandardControls := False;
  FTheme.ApplyRounding := True;
  FTheme.RoundingStyle := ftrDefault;
  FTheme.Preset := ftpBlue;
  FTheme.Mode := ftmDark;
  FTheme.OnThemeChange := HandleThemeChange;
  FTheme.AutoApply := True;

  FUpdatingUI := True;
  try
    FTheme.ApplyTheme;
    SyncControlsFromTheme;
    memJson.Text := FTheme.ExportToJSON;
  finally
    FUpdatingUI := False;
  end;
end;

procedure TFormDemo.FormDestroy(Sender: TObject);
begin
  UnregisterGoogleSansFont;
end;

procedure TFormDemo.FormShow(Sender: TObject);
begin
  if not FInitialShown then
  begin
    FInitialShown := True;
    if Assigned(FTheme) then
    begin
      FUpdatingUI := True;
      try
        FTheme.ApplyTheme;
      finally
        FUpdatingUI := False;
      end;
    end;
  end;
end;

procedure TFormDemo.SyncControlsFromTheme;
begin
  if FTheme = nil then
    Exit;

  cbbMode.ItemIndex := Ord(FTheme.Mode);
  cbbPreset.ItemIndex := Ord(FTheme.Preset);
  if Ord(FTheme.RoundingStyle) <= 3 then
    cbbRounding.ItemIndex := Ord(FTheme.RoundingStyle)
  else
    cbbRounding.ItemIndex := 1;

  chkTitleBar.Checked := FTheme.ThemeWindowTitleBar;
  chkStdControls.Checked := FTheme.ThemeStandardControls;
  chkApplyRounding.Checked := FTheme.ApplyRounding;
  chkApplyFont.Checked := FTheme.ApplyFont;

  cbBackground.Selected := FTheme.Palette.Background;
  cbSurface.Selected := FTheme.Palette.Surface;
  cbPrimary.Selected := FTheme.Palette.Primary;
  cbBorder.Selected := FTheme.Palette.Border;
  cbTextPrimary.Selected := FTheme.Palette.TextPrimary;
  cbDanger.Selected := FTheme.Palette.Danger;
end;

procedure TFormDemo.HandleThemeChange(Sender: TObject);
begin
  if FTheme = nil then
    Exit;

  pnlPreviewContainer.Color := FTheme.Palette.Background;
  if not FTheme.ThemeStandardControls then
  begin
    pnlLeftHeader.Color := clWhite;
    lbTitleSettings.Font.Color := FLUI_ZINC_900;
    ScrollBox1.Color := clWhite;
  end;

  if Assigned(FDashboard) then
    FDashboard.LastActionText := Format('OnThemeChange: Modo %s • Preset %s • Rounding %dpx',
      [UpperCase(FluiModeToString(FTheme.Mode)),
       UpperCase(FluiPresetToString(FTheme.Preset)),
       FluiResolveRounding(FTheme.RoundingStyle, FTheme.DefaultRounding)]);

  if not FUpdatingUI then
  begin
    FUpdatingUI := True;
    try
      SyncControlsFromTheme;
      memJson.Text := FTheme.ExportToJSON;
    finally
      FUpdatingUI := False;
    end;
  end;
end;

procedure TFormDemo.cbbModeChange(Sender: TObject);
begin
  if FUpdatingUI or (FTheme = nil) then
    Exit;
  if cbbMode.ItemIndex >= 0 then
    FTheme.Mode := TFluiThemeMode(cbbMode.ItemIndex);
end;

procedure TFormDemo.cbbPresetChange(Sender: TObject);
begin
  if FUpdatingUI or (FTheme = nil) then
    Exit;
  if cbbPreset.ItemIndex >= 0 then
    FTheme.ApplyPreset(TFluiThemePreset(cbbPreset.ItemIndex));
end;

procedure TFormDemo.LiveConfigChange(Sender: TObject);
begin
  if FUpdatingUI or (FTheme = nil) then
    Exit;

  FUpdatingUI := True;
  try
    FTheme.AutoApply := False;
    if cbbRounding.ItemIndex >= 0 then
      FTheme.RoundingStyle := TFluiThemeRounding(cbbRounding.ItemIndex);
    FTheme.ThemeWindowTitleBar := chkTitleBar.Checked;
    FTheme.ThemeStandardControls := chkStdControls.Checked;
    FTheme.ThemeForm := chkStdControls.Checked;
    FTheme.ApplyRounding := chkApplyRounding.Checked;
    FTheme.ApplyFont := chkApplyFont.Checked;
    FTheme.AutoApply := True;
    FTheme.ApplyTheme;
    if not FTheme.ThemeStandardControls then
    begin
      Color := clWhite;
      pnlLeftHeader.Color := clWhite;
      lbTitleSettings.Font.Color := FLUI_ZINC_900;
      ScrollBox1.Color := clWhite;
    end;
    memJson.Text := FTheme.ExportToJSON;
  finally
    FUpdatingUI := False;
  end;
end;

procedure TFormDemo.CustomColorChange(Sender: TObject);
begin
  if FUpdatingUI or (FTheme = nil) then
    Exit;

  FUpdatingUI := True;
  try
    FTheme.Palette.BeginUpdate;
    try
      FTheme.Palette.Background := cbBackground.Selected;
      FTheme.Palette.Surface := cbSurface.Selected;
      FTheme.Palette.Primary := cbPrimary.Selected;
      FTheme.Palette.PrimaryHover := FluiBlendColor(cbPrimary.Selected, FLUI_ZINC_900, 0.14);
      FTheme.Palette.FocusRing := cbPrimary.Selected;
      FTheme.Palette.Border := cbBorder.Selected;
      FTheme.Palette.TextPrimary := cbTextPrimary.Selected;
      FTheme.Palette.Danger := cbDanger.Selected;
    finally
      FTheme.Palette.EndUpdate(True);
    end;
    SyncControlsFromTheme;
    memJson.Text := FTheme.ExportToJSON;
  finally
    FUpdatingUI := False;
  end;
end;

procedure TFormDemo.btnToggleDarkClick(Sender: TObject);
begin
  if Assigned(FTheme) then
    FTheme.ToggleDarkMode;
end;

procedure TFormDemo.btnQuickLightClick(Sender: TObject);
begin
  if Assigned(FTheme) then
    FTheme.SetLightTheme;
end;

procedure TFormDemo.btnQuickDarkClick(Sender: TObject);
begin
  if Assigned(FTheme) then
    FTheme.SetDarkTheme;
end;

procedure TFormDemo.btnExportJsonClick(Sender: TObject);
begin
  if Assigned(FTheme) then
  begin
    memJson.Text := FTheme.ExportToJSON;
    if Assigned(FDashboard) then
    begin
      FDashboard.LastActionText := 'Tema exportado em JSON com sucesso (24 tokens BGR -> #RRGGBB)!';
      FDashboard.Invalidate;
    end;
  end;
end;

procedure TFormDemo.btnImportJsonClick(Sender: TObject);
begin
  if Assigned(FTheme) then
  begin
    if FTheme.ImportFromJSON(memJson.Text) then
    begin
      if Assigned(FDashboard) then
      begin
        FDashboard.LastActionText := 'JSON importado e aplicado em tempo real com sucesso!';
        FDashboard.Invalidate;
      end;
    end
    else
      ShowMessage('JSON inválido. Verifique a sintaxe antes de importar.');
  end;
end;

end.
