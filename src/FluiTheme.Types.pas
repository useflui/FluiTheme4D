unit FluiTheme.Types;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  Vcl.Graphics;

const
  WM_FLUI_THEME_CHANGED = WM_USER + 750;
  WM_FLUI_MOTION_CONFIG = WM_USER + 751;

  // Neutros Zinc (formato Delphi BGR $00BBGGRR)
  FLUI_WHITE     = $00FFFFFF; // #FFFFFF
  FLUI_ZINC_50   = $00FAFAFA; // #FAFAFA
  FLUI_ZINC_100  = $00F5F4F4; // #F4F4F5
  FLUI_ZINC_200  = $00E7E4E4; // #E4E4E7
  FLUI_ZINC_300  = $00D8D4D4; // #D4D4D8
  FLUI_ZINC_400  = $00AAA1A1; // #A1A1AA
  FLUI_ZINC_500  = $007A7171; // #71717A
  FLUI_ZINC_600  = $005B5252; // #52525B
  FLUI_ZINC_700  = $00463F3F; // #3F3F46
  FLUI_ZINC_800  = $002A2727; // #27272A
  FLUI_ZINC_900  = $001B1818; // #18181B
  FLUI_ZINC_950  = $000B0909; // #09090B

  // Slate (formato BGR)
  FLUI_SLATE_50  = $00FCFAF8; // #F8FAFC
  FLUI_SLATE_100 = $00F9F5F1; // #F1F5F9
  FLUI_SLATE_200 = $00F0E8E2; // #E2E8F0
  FLUI_SLATE_300 = $00E1D5CB; // #CBD5E1
  FLUI_SLATE_400 = $00B8A394; // #94A3B8
  FLUI_SLATE_500 = $008B7464; // #64748B
  FLUI_SLATE_600 = $00695547; // #475569
  FLUI_SLATE_700 = $00554133; // #334155
  FLUI_SLATE_800 = $003B291E; // #1E293B
  FLUI_SLATE_900 = $002A170F; // #0F172A
  FLUI_SLATE_950 = $00170602; // #020617

  // Cores de Destaque & Semânticas (formato BGR)
  FLUI_BLUE_500    = $00F6823B; // #3B82F6
  FLUI_BLUE_600    = $00EB6325; // #2563EB
  FLUI_BLUE_700    = $00D84E1D; // #1D4ED8
  FLUI_VIOLET_500  = $00F65C8B; // #8B5CF6
  FLUI_VIOLET_600  = $00ED3A7C; // #7C3AED
  FLUI_VIOLET_700  = $00D9286D; // #6D28D9
  FLUI_EMERALD_500 = $0081B910; // #10B981
  FLUI_EMERALD_600 = $00699605; // #059669
  FLUI_EMERALD_700 = $00577804; // #047857
  FLUI_ROSE_500    = $005E3FF4; // #F43F5E
  FLUI_ROSE_600    = $00481DE1; // #E11D48
  FLUI_ROSE_700    = $003C12BE; // #BE123C
  FLUI_AMBER_500   = $000B9EF5; // #F59E0B
  FLUI_AMBER_600   = $000677D9; // #D97706
  FLUI_AMBER_700   = $000953B4; // #B45309
  FLUI_INDIGO_500  = $00F16663; // #6366F1
  FLUI_INDIGO_600  = $00E5464F; // #4F46E5
  FLUI_INDIGO_700  = $00CA3843; // #4338CA
  FLUI_SKY_500     = $00E9A50E; // #0EA5E9
  FLUI_SKY_600     = $00C78402; // #0284C7

type
  TFluiThemeMode = (
    ftmLight,
    ftmDark,
    ftmCustom
  );

  TFluiThemePreset = (
    ftpZinc,
    ftpBlue,
    ftpViolet,
    ftpEmerald,
    ftpRose,
    ftpAmber,
    ftpIndigo,
    ftpSlate
  );

  TFluiThemeScope = (
    ftsOwnerForm,
    ftsAllOpenForms,
    ftsGlobal
  );

  TFluiThemeRounding = (
    ftrSharp,
    ftrDefault,
    ftrRounded,
    ftrPill,
    ftrCustom
  );

  TFluiThemeMotionPreset = (
    ftmpSubtle,
    ftmpFluent,
    ftmpBouncy,
    ftmpNone
  );

  TFluiThemeChangingEvent = procedure(Sender: TObject; NewMode: TFluiThemeMode;
    var Allow: Boolean) of object;

  IFluiThemeAware = interface
    ['{E4A1B9C2-7F3D-48E1-9A56-2C8D1F4B6E90}']
    procedure ApplyFluiTheme(Sender: TObject);
  end;

  TFluiThemePalette = class(TPersistent)
  private
    FUpdateCount: Integer;
    FOnChange: TNotifyEvent;

    FBackground: TColor;
    FSurface: TColor;
    FSurfaceElevated: TColor;
    FSurfaceMuted: TColor;
    FBorder: TColor;
    FBorderHover: TColor;
    FTextPrimary: TColor;
    FTextSecondary: TColor;
    FTextMuted: TColor;
    FPrimary: TColor;
    FPrimaryHover: TColor;
    FPrimaryText: TColor;
    FSecondary: TColor;
    FSecondaryText: TColor;
    FSuccess: TColor;
    FWarning: TColor;
    FDanger: TColor;
    FInfo: TColor;
    FFocusRing: TColor;
    FShadowColor: TColor;
    FScrollTrack: TColor;
    FScrollThumb: TColor;
    FScrollThumbHover: TColor;
    FScrollThumbActive: TColor;

    procedure Changed;
    procedure SetBackground(const Value: TColor);
    procedure SetSurface(const Value: TColor);
    procedure SetSurfaceElevated(const Value: TColor);
    procedure SetSurfaceMuted(const Value: TColor);
    procedure SetBorder(const Value: TColor);
    procedure SetBorderHover(const Value: TColor);
    procedure SetTextPrimary(const Value: TColor);
    procedure SetTextSecondary(const Value: TColor);
    procedure SetTextMuted(const Value: TColor);
    procedure SetPrimary(const Value: TColor);
    procedure SetPrimaryHover(const Value: TColor);
    procedure SetPrimaryText(const Value: TColor);
    procedure SetSecondary(const Value: TColor);
    procedure SetSecondaryText(const Value: TColor);
    procedure SetSuccess(const Value: TColor);
    procedure SetWarning(const Value: TColor);
    procedure SetDanger(const Value: TColor);
    procedure SetInfo(const Value: TColor);
    procedure SetFocusRing(const Value: TColor);
    procedure SetShadowColor(const Value: TColor);
    procedure SetScrollTrack(const Value: TColor);
    procedure SetScrollThumb(const Value: TColor);
    procedure SetScrollThumbHover(const Value: TColor);
    procedure SetScrollThumbActive(const Value: TColor);
  public
    constructor Create;
    procedure Assign(Source: TPersistent); override;
    procedure BeginUpdate;
    procedure EndUpdate(ANotify: Boolean = True);
    procedure LoadPreset(AMode: TFluiThemeMode; APreset: TFluiThemePreset);
    function IsDarkSurface: Boolean;

    property OnChange: TNotifyEvent read FOnChange write FOnChange;
  published
    property Background: TColor read FBackground write SetBackground default FLUI_ZINC_50;
    property Surface: TColor read FSurface write SetSurface default FLUI_WHITE;
    property SurfaceElevated: TColor read FSurfaceElevated write SetSurfaceElevated default FLUI_WHITE;
    property SurfaceMuted: TColor read FSurfaceMuted write SetSurfaceMuted default FLUI_ZINC_100;
    property Border: TColor read FBorder write SetBorder default FLUI_ZINC_200;
    property BorderHover: TColor read FBorderHover write SetBorderHover default FLUI_ZINC_300;
    property TextPrimary: TColor read FTextPrimary write SetTextPrimary default FLUI_ZINC_900;
    property TextSecondary: TColor read FTextSecondary write SetTextSecondary default FLUI_ZINC_500;
    property TextMuted: TColor read FTextMuted write SetTextMuted default FLUI_ZINC_400;
    property Primary: TColor read FPrimary write SetPrimary default FLUI_BLUE_600;
    property PrimaryHover: TColor read FPrimaryHover write SetPrimaryHover default FLUI_BLUE_700;
    property PrimaryText: TColor read FPrimaryText write SetPrimaryText default FLUI_WHITE;
    property Secondary: TColor read FSecondary write SetSecondary default FLUI_ZINC_100;
    property SecondaryText: TColor read FSecondaryText write SetSecondaryText default FLUI_ZINC_900;
    property Success: TColor read FSuccess write SetSuccess default FLUI_EMERALD_600;
    property Warning: TColor read FWarning write SetWarning default FLUI_AMBER_600;
    property Danger: TColor read FDanger write SetDanger default FLUI_ROSE_600;
    property Info: TColor read FInfo write SetInfo default FLUI_SKY_600;
    property FocusRing: TColor read FFocusRing write SetFocusRing default FLUI_BLUE_600;
    property ShadowColor: TColor read FShadowColor write SetShadowColor default FLUI_ZINC_900;
    property ScrollTrack: TColor read FScrollTrack write SetScrollTrack default FLUI_ZINC_100;
    property ScrollThumb: TColor read FScrollThumb write SetScrollThumb default FLUI_ZINC_300;
    property ScrollThumbHover: TColor read FScrollThumbHover write SetScrollThumbHover default FLUI_ZINC_400;
    property ScrollThumbActive: TColor read FScrollThumbActive write SetScrollThumbActive default FLUI_ZINC_500;
  end;

function FluiColorToHex(AColor: TColor): string;
function FluiHexToColor(const AHex: string; ADefault: TColor): TColor;
function FluiResolveRounding(AStyle: TFluiThemeRounding; ACustomValue: Integer): Integer;
function FluiBlendColor(AColor1, AColor2: TColor; AWeight: Single): TColor;
function FluiColorLuminance(AColor: TColor): Double;
function FluiModeToString(AMode: TFluiThemeMode): string;
function FluiStringToMode(const S: string; ADefault: TFluiThemeMode): TFluiThemeMode;
function FluiPresetToString(APreset: TFluiThemePreset): string;
function FluiStringToPreset(const S: string; ADefault: TFluiThemePreset): TFluiThemePreset;
function FluiRoundingToString(ARounding: TFluiThemeRounding): string;
function FluiStringToRounding(const S: string; ADefault: TFluiThemeRounding): TFluiThemeRounding;
function FluiMotionPresetToString(APreset: TFluiThemeMotionPreset): string;
function FluiStringToMotionPreset(const S: string; ADefault: TFluiThemeMotionPreset): TFluiThemeMotionPreset;

implementation

function ClampByte(AValue: Integer): Byte;
begin
  if AValue < 0 then
    Result := 0
  else if AValue > 255 then
    Result := 255
  else
    Result := Byte(AValue);
end;

function FluiColorToHex(AColor: TColor): string;
var
  LRGB: COLORREF;
begin
  LRGB := ColorToRGB(AColor);
  Result := Format('#%.2X%.2X%.2X', [GetRValue(LRGB), GetGValue(LRGB), GetBValue(LRGB)]);
end;

function FluiHexToColor(const AHex: string; ADefault: TColor): TColor;
var
  S: string;
  LR, LG, LB: Integer;
begin
  Result := ADefault;
  S := Trim(AHex);
  if (Length(S) > 0) and (S[1] = '#') then
    Delete(S, 1, 1);

  if Length(S) <> 6 then
    Exit;

  if TryStrToInt('$' + Copy(S, 1, 2), LR) and
     TryStrToInt('$' + Copy(S, 3, 2), LG) and
     TryStrToInt('$' + Copy(S, 5, 2), LB) then
    Result := RGB(ClampByte(LR), ClampByte(LG), ClampByte(LB));
end;

function FluiResolveRounding(AStyle: TFluiThemeRounding; ACustomValue: Integer): Integer;
begin
  case AStyle of
    ftrSharp:   Result := 0;
    ftrDefault: Result := 8;
    ftrRounded: Result := 14;
    ftrPill:    Result := 999;
    ftrCustom:  if ACustomValue < 0 then Result := 0 else Result := ACustomValue;
  else
    Result := 8;
  end;
end;

function FluiBlendColor(AColor1, AColor2: TColor; AWeight: Single): TColor;
var
  LC1, LC2: COLORREF;
  LW: Single;
  LR, LG, LB: Byte;
begin
  if AWeight < 0.0 then
    LW := 0.0
  else if AWeight > 1.0 then
    LW := 1.0
  else
    LW := AWeight;

  LC1 := ColorToRGB(AColor1);
  LC2 := ColorToRGB(AColor2);

  LR := ClampByte(Round(GetRValue(LC1) + (GetRValue(LC2) - GetRValue(LC1)) * LW));
  LG := ClampByte(Round(GetGValue(LC1) + (GetGValue(LC2) - GetGValue(LC1)) * LW));
  LB := ClampByte(Round(GetBValue(LC1) + (GetBValue(LC2) - GetBValue(LC1)) * LW));
  Result := RGB(LR, LG, LB);
end;

function FluiColorLuminance(AColor: TColor): Double;
var
  LRGB: COLORREF;
begin
  LRGB := ColorToRGB(AColor);
  Result := 0.299 * GetRValue(LRGB) + 0.587 * GetGValue(LRGB) + 0.114 * GetBValue(LRGB);
end;

function FluiModeToString(AMode: TFluiThemeMode): string;
begin
  case AMode of
    ftmLight:  Result := 'light';
    ftmDark:   Result := 'dark';
    ftmCustom: Result := 'custom';
  else
    Result := 'light';
  end;
end;

function FluiStringToMode(const S: string; ADefault: TFluiThemeMode): TFluiThemeMode;
var
  LLow: string;
begin
  LLow := LowerCase(Trim(S));
  if LLow = 'light' then
    Result := ftmLight
  else if LLow = 'dark' then
    Result := ftmDark
  else if LLow = 'custom' then
    Result := ftmCustom
  else
    Result := ADefault;
end;

function FluiPresetToString(APreset: TFluiThemePreset): string;
begin
  case APreset of
    ftpZinc:    Result := 'zinc';
    ftpBlue:    Result := 'blue';
    ftpViolet:  Result := 'violet';
    ftpEmerald: Result := 'emerald';
    ftpRose:    Result := 'rose';
    ftpAmber:   Result := 'amber';
    ftpIndigo:  Result := 'indigo';
    ftpSlate:   Result := 'slate';
  else
    Result := 'blue';
  end;
end;

function FluiStringToPreset(const S: string; ADefault: TFluiThemePreset): TFluiThemePreset;
var
  LLow: string;
begin
  LLow := LowerCase(Trim(S));
  if LLow = 'zinc' then Result := ftpZinc
  else if LLow = 'blue' then Result := ftpBlue
  else if LLow = 'violet' then Result := ftpViolet
  else if LLow = 'emerald' then Result := ftpEmerald
  else if LLow = 'rose' then Result := ftpRose
  else if LLow = 'amber' then Result := ftpAmber
  else if LLow = 'indigo' then Result := ftpIndigo
  else if LLow = 'slate' then Result := ftpSlate
  else Result := ADefault;
end;

function FluiRoundingToString(ARounding: TFluiThemeRounding): string;
begin
  case ARounding of
    ftrSharp:   Result := 'sharp';
    ftrDefault: Result := 'default';
    ftrRounded: Result := 'rounded';
    ftrPill:    Result := 'pill';
    ftrCustom:  Result := 'custom';
  else
    Result := 'default';
  end;
end;

function FluiStringToRounding(const S: string; ADefault: TFluiThemeRounding): TFluiThemeRounding;
var
  LLow: string;
begin
  LLow := LowerCase(Trim(S));
  if LLow = 'sharp' then Result := ftrSharp
  else if LLow = 'default' then Result := ftrDefault
  else if LLow = 'rounded' then Result := ftrRounded
  else if LLow = 'pill' then Result := ftrPill
  else if LLow = 'custom' then Result := ftrCustom
  else Result := ADefault;
end;

function FluiMotionPresetToString(APreset: TFluiThemeMotionPreset): string;
begin
  case APreset of
    ftmpSubtle: Result := 'subtle';
    ftmpFluent: Result := 'fluent';
    ftmpBouncy: Result := 'bouncy';
    ftmpNone:   Result := 'none';
  else
    Result := 'fluent';
  end;
end;

function FluiStringToMotionPreset(const S: string; ADefault: TFluiThemeMotionPreset): TFluiThemeMotionPreset;
var
  LLow: string;
begin
  LLow := LowerCase(Trim(S));
  if LLow = 'subtle' then Result := ftmpSubtle
  else if LLow = 'fluent' then Result := ftmpFluent
  else if LLow = 'bouncy' then Result := ftmpBouncy
  else if LLow = 'none' then Result := ftmpNone
  else Result := ADefault;
end;

{ TFluiThemePalette }

constructor TFluiThemePalette.Create;
begin
  inherited Create;
  FUpdateCount := 0;
  LoadPreset(ftmLight, ftpBlue);
end;

procedure TFluiThemePalette.BeginUpdate;
begin
  Inc(FUpdateCount);
end;

procedure TFluiThemePalette.EndUpdate(ANotify: Boolean);
begin
  if FUpdateCount > 0 then
    Dec(FUpdateCount);
  if (FUpdateCount = 0) and ANotify then
    Changed;
end;

procedure TFluiThemePalette.Changed;
begin
  if (FUpdateCount = 0) and Assigned(FOnChange) then
    FOnChange(Self);
end;

procedure TFluiThemePalette.Assign(Source: TPersistent);
var
  LSrc: TFluiThemePalette;
begin
  if Source is TFluiThemePalette then
  begin
    LSrc := TFluiThemePalette(Source);
    BeginUpdate;
    try
      FBackground := LSrc.FBackground;
      FSurface := LSrc.FSurface;
      FSurfaceElevated := LSrc.FSurfaceElevated;
      FSurfaceMuted := LSrc.FSurfaceMuted;
      FBorder := LSrc.FBorder;
      FBorderHover := LSrc.FBorderHover;
      FTextPrimary := LSrc.FTextPrimary;
      FTextSecondary := LSrc.FTextSecondary;
      FTextMuted := LSrc.FTextMuted;
      FPrimary := LSrc.FPrimary;
      FPrimaryHover := LSrc.FPrimaryHover;
      FPrimaryText := LSrc.FPrimaryText;
      FSecondary := LSrc.FSecondary;
      FSecondaryText := LSrc.FSecondaryText;
      FSuccess := LSrc.FSuccess;
      FWarning := LSrc.FWarning;
      FDanger := LSrc.FDanger;
      FInfo := LSrc.FInfo;
      FFocusRing := LSrc.FFocusRing;
      FShadowColor := LSrc.FShadowColor;
      FScrollTrack := LSrc.FScrollTrack;
      FScrollThumb := LSrc.FScrollThumb;
      FScrollThumbHover := LSrc.FScrollThumbHover;
      FScrollThumbActive := LSrc.FScrollThumbActive;
    finally
      EndUpdate(True);
    end;
  end
  else
    inherited Assign(Source);
end;

function TFluiThemePalette.IsDarkSurface: Boolean;
begin
  Result := FluiColorLuminance(FBackground) < 128.0;
end;

procedure TFluiThemePalette.LoadPreset(AMode: TFluiThemeMode; APreset: TFluiThemePreset);
var
  LIsDark: Boolean;
  LIsSlate: Boolean;
begin
  LIsDark := (AMode = ftmDark);
  LIsSlate := (APreset = ftpSlate);

  BeginUpdate;
  try
    if not LIsDark then
    begin
      if LIsSlate then
      begin
        FBackground := FLUI_SLATE_50;
        FSurface := FLUI_WHITE;
        FSurfaceElevated := FLUI_WHITE;
        FSurfaceMuted := FLUI_SLATE_100;
        FBorder := FLUI_SLATE_200;
        FBorderHover := FLUI_SLATE_300;
        FTextPrimary := FLUI_SLATE_900;
        FTextSecondary := FLUI_SLATE_500;
        FTextMuted := FLUI_SLATE_400;
        FSecondary := FLUI_SLATE_100;
        FSecondaryText := FLUI_SLATE_900;
        FShadowColor := FLUI_SLATE_900;
        FScrollTrack := FLUI_SLATE_100;
        FScrollThumb := FLUI_SLATE_300;
        FScrollThumbHover := FLUI_SLATE_400;
        FScrollThumbActive := FLUI_SLATE_500;
      end
      else
      begin
        FBackground := FLUI_ZINC_50;
        FSurface := FLUI_WHITE;
        FSurfaceElevated := FLUI_WHITE;
        FSurfaceMuted := FLUI_ZINC_100;
        FBorder := FLUI_ZINC_200;
        FBorderHover := FLUI_ZINC_300;
        FTextPrimary := FLUI_ZINC_900;
        FTextSecondary := FLUI_ZINC_500;
        FTextMuted := FLUI_ZINC_400;
        FSecondary := FLUI_ZINC_100;
        FSecondaryText := FLUI_ZINC_900;
        FShadowColor := FLUI_ZINC_900;
        FScrollTrack := FLUI_ZINC_100;
        FScrollThumb := FLUI_ZINC_300;
        FScrollThumbHover := FLUI_ZINC_400;
        FScrollThumbActive := FLUI_ZINC_500;
      end;

      FSuccess := FLUI_EMERALD_600;
      FWarning := FLUI_AMBER_600;
      FDanger := FLUI_ROSE_600;
      FInfo := FLUI_SKY_600;
      FPrimaryText := FLUI_WHITE;

      case APreset of
        ftpZinc:
          begin
            FPrimary := FLUI_ZINC_900;
            FPrimaryHover := FLUI_ZINC_800;
          end;
        ftpBlue:
          begin
            FPrimary := FLUI_BLUE_600;
            FPrimaryHover := FLUI_BLUE_700;
          end;
        ftpViolet:
          begin
            FPrimary := FLUI_VIOLET_600;
            FPrimaryHover := FLUI_VIOLET_700;
          end;
        ftpEmerald:
          begin
            FPrimary := FLUI_EMERALD_600;
            FPrimaryHover := FLUI_EMERALD_700;
          end;
        ftpRose:
          begin
            FPrimary := FLUI_ROSE_600;
            FPrimaryHover := FLUI_ROSE_700;
          end;
        ftpAmber:
          begin
            FPrimary := FLUI_AMBER_600;
            FPrimaryHover := FLUI_AMBER_700;
          end;
        ftpIndigo:
          begin
            FPrimary := FLUI_INDIGO_600;
            FPrimaryHover := FLUI_INDIGO_700;
          end;
        ftpSlate:
          begin
            FPrimary := FLUI_SLATE_900;
            FPrimaryHover := FLUI_SLATE_800;
          end;
      end;
      FFocusRing := FPrimary;
    end
    else
    begin
      // Shadcn Dark Mode Tokens
      if LIsSlate then
      begin
        FBackground := FLUI_SLATE_950;
        FSurface := FLUI_SLATE_900;
        FSurfaceElevated := FLUI_SLATE_800;
        FSurfaceMuted := FLUI_SLATE_800;
        FBorder := FLUI_SLATE_700;
        FBorderHover := FLUI_SLATE_600;
        FTextPrimary := FLUI_SLATE_50;
        FTextSecondary := FLUI_SLATE_400;
        FTextMuted := FLUI_SLATE_500;
        FSecondary := FLUI_SLATE_800;
        FSecondaryText := FLUI_SLATE_50;
        FShadowColor := $00000000;
        FScrollTrack := FLUI_SLATE_900;
        FScrollThumb := FLUI_SLATE_700;
        FScrollThumbHover := FLUI_SLATE_600;
        FScrollThumbActive := FLUI_SLATE_500;
      end
      else
      begin
        FBackground := FLUI_ZINC_950;
        FSurface := FLUI_ZINC_900;
        FSurfaceElevated := FLUI_ZINC_800;
        FSurfaceMuted := FLUI_ZINC_800;
        FBorder := FLUI_ZINC_800;
        FBorderHover := FLUI_ZINC_700;
        FTextPrimary := FLUI_ZINC_50;
        FTextSecondary := FLUI_ZINC_400;
        FTextMuted := FLUI_ZINC_500;
        FSecondary := FLUI_ZINC_800;
        FSecondaryText := FLUI_ZINC_50;
        FShadowColor := $00000000;
        FScrollTrack := FLUI_ZINC_900;
        FScrollThumb := FLUI_ZINC_700;
        FScrollThumbHover := FLUI_ZINC_600;
        FScrollThumbActive := FLUI_ZINC_500;
      end;

      FSuccess := FLUI_EMERALD_500;
      FWarning := FLUI_AMBER_500;
      FDanger := FLUI_ROSE_500;
      FInfo := FLUI_SKY_500;
      FPrimaryText := FLUI_WHITE;

      case APreset of
        ftpZinc:
          begin
            FPrimary := FLUI_ZINC_50;
            FPrimaryHover := FLUI_ZINC_200;
            FPrimaryText := FLUI_ZINC_900;
          end;
        ftpBlue:
          begin
            FPrimary := FLUI_BLUE_500;
            FPrimaryHover := FLUI_BLUE_600;
          end;
        ftpViolet:
          begin
            FPrimary := FLUI_VIOLET_500;
            FPrimaryHover := FLUI_VIOLET_600;
          end;
        ftpEmerald:
          begin
            FPrimary := FLUI_EMERALD_500;
            FPrimaryHover := FLUI_EMERALD_600;
          end;
        ftpRose:
          begin
            FPrimary := FLUI_ROSE_500;
            FPrimaryHover := FLUI_ROSE_600;
          end;
        ftpAmber:
          begin
            FPrimary := FLUI_AMBER_500;
            FPrimaryHover := FLUI_AMBER_600;
            FPrimaryText := FLUI_ZINC_950;
          end;
        ftpIndigo:
          begin
            FPrimary := FLUI_INDIGO_500;
            FPrimaryHover := FLUI_INDIGO_600;
          end;
        ftpSlate:
          begin
            FPrimary := FLUI_SLATE_50;
            FPrimaryHover := FLUI_SLATE_200;
            FPrimaryText := FLUI_SLATE_900;
          end;
      end;
      FFocusRing := FPrimary;
    end;
  finally
    EndUpdate(False);
  end;
end;

procedure TFluiThemePalette.SetBackground(const Value: TColor);
begin
  if FBackground <> Value then begin FBackground := Value; Changed; end;
end;

procedure TFluiThemePalette.SetSurface(const Value: TColor);
begin
  if FSurface <> Value then begin FSurface := Value; Changed; end;
end;

procedure TFluiThemePalette.SetSurfaceElevated(const Value: TColor);
begin
  if FSurfaceElevated <> Value then begin FSurfaceElevated := Value; Changed; end;
end;

procedure TFluiThemePalette.SetSurfaceMuted(const Value: TColor);
begin
  if FSurfaceMuted <> Value then begin FSurfaceMuted := Value; Changed; end;
end;

procedure TFluiThemePalette.SetBorder(const Value: TColor);
begin
  if FBorder <> Value then begin FBorder := Value; Changed; end;
end;

procedure TFluiThemePalette.SetBorderHover(const Value: TColor);
begin
  if FBorderHover <> Value then begin FBorderHover := Value; Changed; end;
end;

procedure TFluiThemePalette.SetTextPrimary(const Value: TColor);
begin
  if FTextPrimary <> Value then begin FTextPrimary := Value; Changed; end;
end;

procedure TFluiThemePalette.SetTextSecondary(const Value: TColor);
begin
  if FTextSecondary <> Value then begin FTextSecondary := Value; Changed; end;
end;

procedure TFluiThemePalette.SetTextMuted(const Value: TColor);
begin
  if FTextMuted <> Value then begin FTextMuted := Value; Changed; end;
end;

procedure TFluiThemePalette.SetPrimary(const Value: TColor);
begin
  if FPrimary <> Value then begin FPrimary := Value; Changed; end;
end;

procedure TFluiThemePalette.SetPrimaryHover(const Value: TColor);
begin
  if FPrimaryHover <> Value then begin FPrimaryHover := Value; Changed; end;
end;

procedure TFluiThemePalette.SetPrimaryText(const Value: TColor);
begin
  if FPrimaryText <> Value then begin FPrimaryText := Value; Changed; end;
end;

procedure TFluiThemePalette.SetSecondary(const Value: TColor);
begin
  if FSecondary <> Value then begin FSecondary := Value; Changed; end;
end;

procedure TFluiThemePalette.SetSecondaryText(const Value: TColor);
begin
  if FSecondaryText <> Value then begin FSecondaryText := Value; Changed; end;
end;

procedure TFluiThemePalette.SetSuccess(const Value: TColor);
begin
  if FSuccess <> Value then begin FSuccess := Value; Changed; end;
end;

procedure TFluiThemePalette.SetWarning(const Value: TColor);
begin
  if FWarning <> Value then begin FWarning := Value; Changed; end;
end;

procedure TFluiThemePalette.SetDanger(const Value: TColor);
begin
  if FDanger <> Value then begin FDanger := Value; Changed; end;
end;

procedure TFluiThemePalette.SetInfo(const Value: TColor);
begin
  if FInfo <> Value then begin FInfo := Value; Changed; end;
end;

procedure TFluiThemePalette.SetFocusRing(const Value: TColor);
begin
  if FFocusRing <> Value then begin FFocusRing := Value; Changed; end;
end;

procedure TFluiThemePalette.SetShadowColor(const Value: TColor);
begin
  if FShadowColor <> Value then begin FShadowColor := Value; Changed; end;
end;

procedure TFluiThemePalette.SetScrollTrack(const Value: TColor);
begin
  if FScrollTrack <> Value then begin FScrollTrack := Value; Changed; end;
end;

procedure TFluiThemePalette.SetScrollThumb(const Value: TColor);
begin
  if FScrollThumb <> Value then begin FScrollThumb := Value; Changed; end;
end;

procedure TFluiThemePalette.SetScrollThumbHover(const Value: TColor);
begin
  if FScrollThumbHover <> Value then begin FScrollThumbHover := Value; Changed; end;
end;

procedure TFluiThemePalette.SetScrollThumbActive(const Value: TColor);
begin
  if FScrollThumbActive <> Value then begin FScrollThumbActive := Value; Changed; end;
end;

end.
