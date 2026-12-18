unit FluiTheme4D;

interface

uses
  Winapi.Windows,
  System.SysUtils,
  System.Classes,
  System.UITypes,
  System.JSON,
  Vcl.Graphics,
  Vcl.Forms,
  FluiTheme.Types,
  FluiTheme.Applier,
  FluiTheme.Manager;

type
  TFluiTheme = class(TComponent)
  private
    FMode: TFluiThemeMode;
    FPreset: TFluiThemePreset;
    FScope: TFluiThemeScope;
    FPalette: TFluiThemePalette;
    FRoundingStyle: TFluiThemeRounding;
    FDefaultRounding: Integer;
    FApplyRounding: Boolean;
    FFontName: string;
    FApplyFont: Boolean;
    FAutoApply: Boolean;
    FThemeForm: Boolean;
    FThemeWindowTitleBar: Boolean;
    FThemeStandardControls: Boolean;
    FApplyMotion: Boolean;
    FMotionEnabled: Boolean;
    FReducedMotion: Boolean;
    FGlobalBorderBeam: Boolean;
    FMotionPreset: TFluiThemeMotionPreset;
    FInternalUpdating: Boolean;

    FOnThemeChanging: TFluiThemeChangingEvent;
    FOnThemeChange: TNotifyEvent;

    function IsFontNameStored: Boolean;
    function BuildApplyOptions: TFluiThemeApplyOptions;
    procedure PaletteChanged(Sender: TObject);
    procedure MaybeAutoApply;

    procedure SetMode(const Value: TFluiThemeMode);
    procedure SetPreset(const Value: TFluiThemePreset);
    procedure SetScope(const Value: TFluiThemeScope);
    procedure SetPalette(const Value: TFluiThemePalette);
    procedure SetRoundingStyle(const Value: TFluiThemeRounding);
    procedure SetDefaultRounding(const Value: Integer);
    procedure SetApplyRounding(const Value: Boolean);
    procedure SetFontName(const Value: string);
    procedure SetApplyFont(const Value: Boolean);
    procedure SetAutoApply(const Value: Boolean);
    procedure SetThemeForm(const Value: Boolean);
    procedure SetThemeWindowTitleBar(const Value: Boolean);
    procedure SetThemeStandardControls(const Value: Boolean);
    procedure SetApplyMotion(const Value: Boolean);
    procedure SetMotionEnabled(const Value: Boolean);
    procedure SetReducedMotion(const Value: Boolean);
    procedure SetGlobalBorderBeam(const Value: Boolean);
    procedure SetMotionPreset(const Value: TFluiThemeMotionPreset);
  protected
    procedure Loaded; override;
    function DoThemeChanging(ANewMode: TFluiThemeMode): Boolean; virtual;
    procedure DoThemeChange; virtual;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;

    procedure ApplyTheme;
    procedure ApplyTo(ARoot: TComponent);
    procedure ToggleDarkMode;
    procedure SetLightTheme;
    procedure SetDarkTheme;
    procedure ApplyPreset(APreset: TFluiThemePreset);
    function ExportToJSON: string;
    function ImportFromJSON(const AJSON: string): Boolean;
    function IsDark: Boolean;
  published
    property Mode: TFluiThemeMode read FMode write SetMode default ftmLight;
    property Preset: TFluiThemePreset read FPreset write SetPreset default ftpBlue;
    property Scope: TFluiThemeScope read FScope write SetScope default ftsOwnerForm;
    property Palette: TFluiThemePalette read FPalette write SetPalette;

    property RoundingStyle: TFluiThemeRounding read FRoundingStyle write SetRoundingStyle default ftrDefault;
    property DefaultRounding: Integer read FDefaultRounding write SetDefaultRounding default 8;
    property ApplyRounding: Boolean read FApplyRounding write SetApplyRounding default False;

    property FontName: string read FFontName write SetFontName stored IsFontNameStored;
    property ApplyFont: Boolean read FApplyFont write SetApplyFont default False;

    property AutoApply: Boolean read FAutoApply write SetAutoApply default True;
    property ThemeForm: Boolean read FThemeForm write SetThemeForm default True;
    property ThemeWindowTitleBar: Boolean read FThemeWindowTitleBar write SetThemeWindowTitleBar default True;
    property ThemeStandardControls: Boolean read FThemeStandardControls write SetThemeStandardControls default False;

    property ApplyMotion: Boolean read FApplyMotion write SetApplyMotion default False;
    property MotionEnabled: Boolean read FMotionEnabled write SetMotionEnabled default True;
    property ReducedMotion: Boolean read FReducedMotion write SetReducedMotion default False;
    property GlobalBorderBeam: Boolean read FGlobalBorderBeam write SetGlobalBorderBeam default False;
    property MotionPreset: TFluiThemeMotionPreset read FMotionPreset write SetMotionPreset default ftmpFluent;

    property OnThemeChanging: TFluiThemeChangingEvent read FOnThemeChanging write FOnThemeChanging;
    property OnThemeChange: TNotifyEvent read FOnThemeChange write FOnThemeChange;
  end;

procedure Register;

implementation

{ TFluiTheme }

constructor TFluiTheme.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FMode := ftmLight;
  FPreset := ftpBlue;
  FScope := ftsOwnerForm;

  FPalette := TFluiThemePalette.Create;
  FPalette.LoadPreset(FMode, FPreset);
  FPalette.OnChange := PaletteChanged;

  FRoundingStyle := ftrDefault;
  FDefaultRounding := 8;
  FApplyRounding := False;
  FFontName := 'Google Sans';
  FApplyFont := False;
  FAutoApply := True;
  FThemeForm := True;
  FThemeWindowTitleBar := True;
  FThemeStandardControls := False;
  FApplyMotion := False;
  FMotionEnabled := True;
  FReducedMotion := False;
  FGlobalBorderBeam := False;
  FMotionPreset := ftmpFluent;
  FInternalUpdating := False;
end;

destructor TFluiTheme.Destroy;
begin
  TFluiThemeManager.Instance.UnregisterTheme(Self);
  FreeAndNil(FPalette);
  inherited Destroy;
end;

procedure TFluiTheme.Loaded;
begin
  inherited Loaded;
  TFluiThemeManager.Instance.RegisterTheme(Self, FPalette, FMode, FPreset);
  if FAutoApply then
    ApplyTheme;
end;

function TFluiTheme.IsFontNameStored: Boolean;
begin
  Result := not SameText(FFontName, 'Google Sans');
end;

function TFluiTheme.IsDark: Boolean;
begin
  if FMode = ftmDark then
    Result := True
  else if FMode = ftmLight then
    Result := False
  else
    Result := FPalette.IsDarkSurface;
end;

function TFluiTheme.BuildApplyOptions: TFluiThemeApplyOptions;
begin
  Result.ApplyRounding := FApplyRounding;
  Result.RoundingValue := FluiResolveRounding(FRoundingStyle, FDefaultRounding);
  Result.ApplyFont := FApplyFont;
  Result.FontName := FFontName;
  Result.ThemeForm := FThemeForm;
  Result.ThemeWindowTitleBar := FThemeWindowTitleBar and (not (csDesigning in ComponentState));
  Result.ThemeStandardControls := FThemeStandardControls;
  Result.IsDark := IsDark;
  Result.ApplyMotion := FApplyMotion;
  Result.MotionEnabled := FMotionEnabled;
  Result.ReducedMotion := FReducedMotion;
  Result.GlobalBorderBeam := FGlobalBorderBeam;
  Result.MotionPreset := FMotionPreset;
end;

function TFluiTheme.DoThemeChanging(ANewMode: TFluiThemeMode): Boolean;
begin
  Result := True;
  if Assigned(FOnThemeChanging) and (not (csLoading in ComponentState)) then
    FOnThemeChanging(Self, ANewMode, Result);
end;

procedure TFluiTheme.DoThemeChange;
begin
  if Assigned(FOnThemeChange) and (not (csLoading in ComponentState)) then
    FOnThemeChange(Self);
end;

procedure TFluiTheme.PaletteChanged(Sender: TObject);
begin
  if FInternalUpdating or (csLoading in ComponentState) then
    Exit;

  FMode := ftmCustom;
  MaybeAutoApply;
end;

procedure TFluiTheme.MaybeAutoApply;
begin
  if FAutoApply and (not (csLoading in ComponentState)) then
    ApplyTheme;
end;

procedure TFluiTheme.SetMode(const Value: TFluiThemeMode);
begin
  if FMode = Value then
    Exit;

  if not DoThemeChanging(Value) then
    Exit;

  FMode := Value;
  if (FMode in [ftmLight, ftmDark]) and (not (csLoading in ComponentState)) then
  begin
    FInternalUpdating := True;
    try
      FPalette.LoadPreset(FMode, FPreset);
    finally
      FInternalUpdating := False;
    end;
  end;

  MaybeAutoApply;
end;

procedure TFluiTheme.SetPreset(const Value: TFluiThemePreset);
var
  LTargetMode: TFluiThemeMode;
begin
  if FPreset = Value then
    Exit;

  FPreset := Value;
  if not (csLoading in ComponentState) then
  begin
    if FMode = ftmCustom then
    begin
      if IsDark then
        LTargetMode := ftmDark
      else
        LTargetMode := ftmLight;
    end
    else
      LTargetMode := FMode;

    FInternalUpdating := True;
    try
      FPalette.LoadPreset(LTargetMode, FPreset);
    finally
      FInternalUpdating := False;
    end;
  end;

  MaybeAutoApply;
end;

procedure TFluiTheme.SetScope(const Value: TFluiThemeScope);
begin
  if FScope <> Value then
  begin
    FScope := Value;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetPalette(const Value: TFluiThemePalette);
begin
  FPalette.Assign(Value);
end;

procedure TFluiTheme.SetRoundingStyle(const Value: TFluiThemeRounding);
begin
  if FRoundingStyle <> Value then
  begin
    FRoundingStyle := Value;
    if FRoundingStyle <> ftrCustom then
      FDefaultRounding := FluiResolveRounding(FRoundingStyle, FDefaultRounding);
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetDefaultRounding(const Value: Integer);
var
  LClamped: Integer;
begin
  if Value < 0 then
    LClamped := 0
  else
    LClamped := Value;

  if FDefaultRounding <> LClamped then
  begin
    FDefaultRounding := LClamped;
    if not (csLoading in ComponentState) then
      FRoundingStyle := ftrCustom;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetApplyRounding(const Value: Boolean);
begin
  if FApplyRounding <> Value then
  begin
    FApplyRounding := Value;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetFontName(const Value: string);
begin
  if FFontName <> Value then
  begin
    FFontName := Value;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetApplyFont(const Value: Boolean);
begin
  if FApplyFont <> Value then
  begin
    FApplyFont := Value;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetAutoApply(const Value: Boolean);
begin
  if FAutoApply <> Value then
  begin
    FAutoApply := Value;
    if FAutoApply and (not (csLoading in ComponentState)) then
      ApplyTheme;
  end;
end;

procedure TFluiTheme.SetThemeForm(const Value: Boolean);
begin
  if FThemeForm <> Value then
  begin
    FThemeForm := Value;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetThemeWindowTitleBar(const Value: Boolean);
begin
  if FThemeWindowTitleBar <> Value then
  begin
    FThemeWindowTitleBar := Value;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetThemeStandardControls(const Value: Boolean);
begin
  if FThemeStandardControls <> Value then
  begin
    FThemeStandardControls := Value;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetApplyMotion(const Value: Boolean);
begin
  if FApplyMotion <> Value then
  begin
    FApplyMotion := Value;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetMotionEnabled(const Value: Boolean);
begin
  if FMotionEnabled <> Value then
  begin
    FMotionEnabled := Value;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetReducedMotion(const Value: Boolean);
begin
  if FReducedMotion <> Value then
  begin
    FReducedMotion := Value;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetGlobalBorderBeam(const Value: Boolean);
begin
  if FGlobalBorderBeam <> Value then
  begin
    FGlobalBorderBeam := Value;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.SetMotionPreset(const Value: TFluiThemeMotionPreset);
begin
  if FMotionPreset <> Value then
  begin
    FMotionPreset := Value;
    MaybeAutoApply;
  end;
end;

procedure TFluiTheme.ApplyTo(ARoot: TComponent);
begin
  if ARoot = nil then
    Exit;
  TFluiThemeApplier.ApplyToComponentTree(Self, FPalette, ARoot, BuildApplyOptions);
end;

procedure TFluiTheme.ApplyTheme;
var
  LOptions: TFluiThemeApplyOptions;
  I: Integer;
begin
  LOptions := BuildApplyOptions;
  TFluiThemeManager.Instance.RegisterTheme(Self, FPalette, FMode, FPreset);

  if csDesigning in ComponentState then
  begin
    if Owner <> nil then
      TFluiThemeApplier.ApplyToComponentTree(Self, FPalette, Owner, LOptions);
    Exit;
  end;

  case FScope of
    ftsOwnerForm:
      begin
        if Owner <> nil then
          TFluiThemeApplier.ApplyToComponentTree(Self, FPalette, Owner, LOptions);
        TFluiThemeManager.Instance.NotifyAll(Self);
      end;
    ftsAllOpenForms:
      begin
        if Screen <> nil then
          for I := 0 to Screen.FormCount - 1 do
            TFluiThemeApplier.ApplyToComponentTree(Self, FPalette, Screen.Forms[I], LOptions);
        TFluiThemeManager.Instance.NotifyAll(Self);
      end;
    ftsGlobal:
      begin
        TFluiThemeManager.Instance.ApplyGlobalTheme(Self, FPalette, LOptions);
      end;
  end;

  DoThemeChange;
end;

procedure TFluiTheme.ToggleDarkMode;
begin
  if IsDark then
    SetLightTheme
  else
    SetDarkTheme;
end;

procedure TFluiTheme.SetLightTheme;
begin
  Mode := ftmLight;
end;

procedure TFluiTheme.SetDarkTheme;
begin
  Mode := ftmDark;
end;

procedure TFluiTheme.ApplyPreset(APreset: TFluiThemePreset);
var
  LTargetMode: TFluiThemeMode;
begin
  FPreset := APreset;
  if FMode = ftmCustom then
  begin
    if IsDark then
      LTargetMode := ftmDark
    else
      LTargetMode := ftmLight;
  end
  else
    LTargetMode := FMode;

  FInternalUpdating := True;
  try
    FPalette.LoadPreset(LTargetMode, FPreset);
  finally
    FInternalUpdating := False;
  end;

  ApplyTheme;
end;

function TFluiTheme.ExportToJSON: string;
var
  LRoot: TJSONObject;
  LPalObj: TJSONObject;
begin
  LRoot := TJSONObject.Create;
  try
    LRoot.AddPair('mode', FluiModeToString(FMode));
    LRoot.AddPair('preset', FluiPresetToString(FPreset));
    LRoot.AddPair('roundingStyle', FluiRoundingToString(FRoundingStyle));
    LRoot.AddPair('defaultRounding', TJSONNumber.Create(FDefaultRounding));
    LRoot.AddPair('fontName', FFontName);

    LPalObj := TJSONObject.Create;
    LPalObj.AddPair('background', FluiColorToHex(FPalette.Background));
    LPalObj.AddPair('surface', FluiColorToHex(FPalette.Surface));
    LPalObj.AddPair('surfaceElevated', FluiColorToHex(FPalette.SurfaceElevated));
    LPalObj.AddPair('surfaceMuted', FluiColorToHex(FPalette.SurfaceMuted));
    LPalObj.AddPair('border', FluiColorToHex(FPalette.Border));
    LPalObj.AddPair('borderHover', FluiColorToHex(FPalette.BorderHover));
    LPalObj.AddPair('textPrimary', FluiColorToHex(FPalette.TextPrimary));
    LPalObj.AddPair('textSecondary', FluiColorToHex(FPalette.TextSecondary));
    LPalObj.AddPair('textMuted', FluiColorToHex(FPalette.TextMuted));
    LPalObj.AddPair('primary', FluiColorToHex(FPalette.Primary));
    LPalObj.AddPair('primaryHover', FluiColorToHex(FPalette.PrimaryHover));
    LPalObj.AddPair('primaryText', FluiColorToHex(FPalette.PrimaryText));
    LPalObj.AddPair('secondary', FluiColorToHex(FPalette.Secondary));
    LPalObj.AddPair('secondaryText', FluiColorToHex(FPalette.SecondaryText));
    LPalObj.AddPair('success', FluiColorToHex(FPalette.Success));
    LPalObj.AddPair('warning', FluiColorToHex(FPalette.Warning));
    LPalObj.AddPair('danger', FluiColorToHex(FPalette.Danger));
    LPalObj.AddPair('info', FluiColorToHex(FPalette.Info));
    LPalObj.AddPair('focusRing', FluiColorToHex(FPalette.FocusRing));
    LPalObj.AddPair('shadowColor', FluiColorToHex(FPalette.ShadowColor));
    LPalObj.AddPair('scrollTrack', FluiColorToHex(FPalette.ScrollTrack));
    LPalObj.AddPair('scrollThumb', FluiColorToHex(FPalette.ScrollThumb));
    LPalObj.AddPair('scrollThumbHover', FluiColorToHex(FPalette.ScrollThumbHover));
    LPalObj.AddPair('scrollThumbActive', FluiColorToHex(FPalette.ScrollThumbActive));
    LRoot.AddPair('palette', LPalObj);

    Result := LRoot.ToString;
  finally
    LRoot.Free;
  end;
end;

function TFluiTheme.ImportFromJSON(const AJSON: string): Boolean;
var
  LVal: TJSONValue;
  LRoot: TJSONObject;
  LPalObj: TJSONObject;
  LStr: string;
  LInt: Integer;
  LNewMode: TFluiThemeMode;
  function ReadColor(const AKey: string; ADefault: TColor): TColor;
  var
    LItem: TJSONValue;
  begin
    Result := ADefault;
    LItem := LPalObj.GetValue(AKey);
    if LItem is TJSONString then
      Result := FluiHexToColor(TJSONString(LItem).Value, ADefault);
  end;
begin
  Result := False;
  LVal := TJSONObject.ParseJSONValue(AJSON);
  if not (LVal is TJSONObject) then
  begin
    LVal.Free;
    Exit;
  end;

  try
    LRoot := TJSONObject(LVal);

    if LRoot.TryGetValue<string>('mode', LStr) then
      LNewMode := FluiStringToMode(LStr, FMode)
    else
      LNewMode := ftmCustom;

    if not DoThemeChanging(LNewMode) then
      Exit;

    FInternalUpdating := True;
    try
      FMode := LNewMode;
      if LRoot.TryGetValue<string>('preset', LStr) then
        FPreset := FluiStringToPreset(LStr, FPreset);
      if LRoot.TryGetValue<string>('roundingStyle', LStr) then
        FRoundingStyle := FluiStringToRounding(LStr, FRoundingStyle);
      if LRoot.TryGetValue<Integer>('defaultRounding', LInt) then
        FDefaultRounding := LInt;
      if LRoot.TryGetValue<string>('fontName', LStr) and (LStr <> '') then
        FFontName := LStr;

      if FMode in [ftmLight, ftmDark] then
        FPalette.LoadPreset(FMode, FPreset);

      if LRoot.TryGetValue<TJSONObject>('palette', LPalObj) and (LPalObj <> nil) then
      begin
        FPalette.BeginUpdate;
        try
          FPalette.Background := ReadColor('background', FPalette.Background);
          FPalette.Surface := ReadColor('surface', FPalette.Surface);
          FPalette.SurfaceElevated := ReadColor('surfaceElevated', FPalette.SurfaceElevated);
          FPalette.SurfaceMuted := ReadColor('surfaceMuted', FPalette.SurfaceMuted);
          FPalette.Border := ReadColor('border', FPalette.Border);
          FPalette.BorderHover := ReadColor('borderHover', FPalette.BorderHover);
          FPalette.TextPrimary := ReadColor('textPrimary', FPalette.TextPrimary);
          FPalette.TextSecondary := ReadColor('textSecondary', FPalette.TextSecondary);
          FPalette.TextMuted := ReadColor('textMuted', FPalette.TextMuted);
          FPalette.Primary := ReadColor('primary', FPalette.Primary);
          FPalette.PrimaryHover := ReadColor('primaryHover', FPalette.PrimaryHover);
          FPalette.PrimaryText := ReadColor('primaryText', FPalette.PrimaryText);
          FPalette.Secondary := ReadColor('secondary', FPalette.Secondary);
          FPalette.SecondaryText := ReadColor('secondaryText', FPalette.SecondaryText);
          FPalette.Success := ReadColor('success', FPalette.Success);
          FPalette.Warning := ReadColor('warning', FPalette.Warning);
          FPalette.Danger := ReadColor('danger', FPalette.Danger);
          FPalette.Info := ReadColor('info', FPalette.Info);
          FPalette.FocusRing := ReadColor('focusRing', FPalette.FocusRing);
          FPalette.ShadowColor := ReadColor('shadowColor', FPalette.ShadowColor);
          FPalette.ScrollTrack := ReadColor('scrollTrack', FPalette.ScrollTrack);
          FPalette.ScrollThumb := ReadColor('scrollThumb', FPalette.ScrollThumb);
          FPalette.ScrollThumbHover := ReadColor('scrollThumbHover', FPalette.ScrollThumbHover);
          FPalette.ScrollThumbActive := ReadColor('scrollThumbActive', FPalette.ScrollThumbActive);
        finally
          FPalette.EndUpdate(False);
        end;
      end;
    finally
      FInternalUpdating := False;
    end;

    ApplyTheme;
    Result := True;
  finally
    LVal.Free;
  end;
end;

procedure Register;
begin
  RegisterComponents('FLUI', [TFluiTheme]);
end;

end.
