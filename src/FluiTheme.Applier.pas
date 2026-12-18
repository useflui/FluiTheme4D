unit FluiTheme.Applier;

interface

uses
  Winapi.Windows,
  Winapi.Messages,
  System.SysUtils,
  System.Classes,
  System.TypInfo,
  System.Rtti,
  System.UITypes,
  Vcl.Graphics,
  Vcl.Controls,
  Vcl.Forms,
  Vcl.StdCtrls,
  Vcl.ExtCtrls,
  FluiTheme.Types;

type
  TFluiThemeApplyOptions = record
    ApplyRounding: Boolean;
    RoundingValue: Integer;
    ApplyFont: Boolean;
    FontName: string;
    ThemeForm: Boolean;
    ThemeWindowTitleBar: Boolean;
    ThemeStandardControls: Boolean;
    IsDark: Boolean;
    ApplyMotion: Boolean;
    MotionEnabled: Boolean;
    ReducedMotion: Boolean;
    GlobalBorderBeam: Boolean;
    MotionPreset: TFluiThemeMotionPreset;
  end;

  TFluiThemeApplier = class
  private
    class function TrySetColorProp(AObj: TObject; const APropName: string;
      AColor: TColor): Boolean;
    class function TrySetIntProp(AObj: TObject; const APropName: string;
      AValue: Integer): Boolean;
    class function TrySetBoolProp(AObj: TObject; const APropName: string;
      AValue: Boolean): Boolean;
    class function TrySetRttiColor(ARttiType: TRttiType; AObj: TObject;
      const APropName: string; AColor: TColor): Boolean;
    class function TrySetRttiBool(ARttiType: TRttiType; AObj: TObject;
      const APropName: string; AValue: Boolean): Boolean;
    class function TryGetBoolProp(AObj: TObject; const APropName: string;
      ADefault: Boolean): Boolean;
    class function TrySetSubFontColor(AObj: TObject; const AFontPropName: string;
      AColor: TColor): Boolean;
    class function TrySetSubFontName(AObj: TObject; const AFontPropName: string;
      const AFontName: string): Boolean;
    class procedure ApplyMotionRTTI(AComp: TComponent;
      APalette: TFluiThemePalette; const AOptions: TFluiThemeApplyOptions);
    class function ApplyFluiComponentRTTI(AComp: TComponent;
      APalette: TFluiThemePalette; const AOptions: TFluiThemeApplyOptions): Boolean;
    class procedure ApplyStandardControlTheme(AComp: TComponent;
      APalette: TFluiThemePalette; const AOptions: TFluiThemeApplyOptions);
    class procedure ApplyComponentInternal(AThemeObj: TObject;
      APalette: TFluiThemePalette; AComp: TComponent;
      const AOptions: TFluiThemeApplyOptions; AVisited: TList);
  public
    class procedure ApplyDarkTitleBar(AForm: TCustomForm; ADark: Boolean);
    class procedure ApplyToComponentTree(AThemeObj: TObject;
      APalette: TFluiThemePalette; ARoot: TComponent;
      const AOptions: TFluiThemeApplyOptions);
  end;

implementation

type
  TDwmSetWindowAttributeFunc = function(hwnd: HWND; dwAttribute: DWORD;
    pvAttribute: Pointer; cbAttribute: DWORD): HRESULT; stdcall;

const
  DWMWA_USE_IMMERSIVE_DARK_MODE_20 = 20;
  DWMWA_USE_IMMERSIVE_DARK_MODE_19 = 19;

{ TFluiThemeApplier }

class procedure TFluiThemeApplier.ApplyDarkTitleBar(AForm: TCustomForm; ADark: Boolean);
var
  LHMod: HMODULE;
  LLoadedHere: Boolean;
  LFunc: TDwmSetWindowAttributeFunc;
  LDarkVal: BOOL;
  LHR: HRESULT;
begin
  if (AForm = nil) or (not AForm.HandleAllocated) then
    Exit;

  LLoadedHere := False;
  LHMod := GetModuleHandle('dwmapi.dll');
  if LHMod = 0 then
  begin
    LHMod := LoadLibrary('dwmapi.dll');
    LLoadedHere := (LHMod <> 0);
  end;

  if LHMod = 0 then
    Exit;

  try
    @LFunc := GetProcAddress(LHMod, 'DwmSetWindowAttribute');
    if Assigned(LFunc) then
    begin
      if ADark then
        LDarkVal := True
      else
        LDarkVal := False;

      LHR := LFunc(AForm.Handle, DWMWA_USE_IMMERSIVE_DARK_MODE_20, @LDarkVal, SizeOf(LDarkVal));
      if Failed(LHR) then
        LFunc(AForm.Handle, DWMWA_USE_IMMERSIVE_DARK_MODE_19, @LDarkVal, SizeOf(LDarkVal));

      // Força repintura da área não-cliente em Windows 10/11
      SetWindowPos(AForm.Handle, 0, 0, 0, 0, 0,
        SWP_NOMOVE or SWP_NOSIZE or SWP_NOZORDER or SWP_NOACTIVATE or SWP_FRAMECHANGED);
    end;
  finally
    if LLoadedHere then
      FreeLibrary(LHMod);
  end;
end;

class function TFluiThemeApplier.TrySetColorProp(AObj: TObject;
  const APropName: string; AColor: TColor): Boolean;
var
  LPropInfo: PPropInfo;
begin
  Result := False;
  if AObj = nil then
    Exit;

  LPropInfo := GetPropInfo(AObj, APropName);
  if (LPropInfo <> nil) and (LPropInfo^.SetProc <> nil) and
     (LPropInfo^.PropType^.Kind = tkInteger) then
  begin
    SetOrdProp(AObj, LPropInfo, Integer(AColor));
    Result := True;
  end;
end;

class function TFluiThemeApplier.TrySetIntProp(AObj: TObject;
  const APropName: string; AValue: Integer): Boolean;
var
  LPropInfo: PPropInfo;
begin
  Result := False;
  if AObj = nil then
    Exit;

  LPropInfo := GetPropInfo(AObj, APropName);
  if (LPropInfo <> nil) and (LPropInfo^.SetProc <> nil) and
     (LPropInfo^.PropType^.Kind = tkInteger) then
  begin
    SetOrdProp(AObj, LPropInfo, AValue);
    Result := True;
  end;
end;

class function TFluiThemeApplier.TrySetBoolProp(AObj: TObject;
  const APropName: string; AValue: Boolean): Boolean;
var
  LPropInfo: PPropInfo;
begin
  Result := False;
  if AObj = nil then
    Exit;

  LPropInfo := GetPropInfo(AObj, APropName);
  if (LPropInfo <> nil) and (LPropInfo^.SetProc <> nil) and
     (LPropInfo^.PropType^.Kind = tkEnumeration) and
     SameText(string(LPropInfo^.PropType^.Name), 'Boolean') then
  begin
    SetOrdProp(AObj, LPropInfo, Ord(AValue));
    Result := True;
  end;
end;

class function TFluiThemeApplier.TryGetBoolProp(AObj: TObject;
  const APropName: string; ADefault: Boolean): Boolean;
var
  LPropInfo: PPropInfo;
begin
  Result := ADefault;
  if AObj = nil then
    Exit;

  LPropInfo := GetPropInfo(AObj, APropName);
  if (LPropInfo <> nil) and (LPropInfo^.GetProc <> nil) and
     (LPropInfo^.PropType^.Kind = tkEnumeration) and
     SameText(string(LPropInfo^.PropType^.Name), 'Boolean') then
    Result := GetOrdProp(AObj, LPropInfo) <> 0;
end;

class function TFluiThemeApplier.TrySetRttiColor(ARttiType: TRttiType;
  AObj: TObject; const APropName: string; AColor: TColor): Boolean;
var
  LProp: TRttiProperty;
begin
  Result := False;
  if (ARttiType = nil) or (AObj = nil) then
    Exit;

  LProp := ARttiType.GetProperty(APropName);
  if (LProp <> nil) and LProp.IsWritable then
  begin
    LProp.SetValue(AObj, TValue.From<TColor>(AColor));
    Result := True;
  end;
end;

class function TFluiThemeApplier.TrySetRttiBool(ARttiType: TRttiType;
  AObj: TObject; const APropName: string; AValue: Boolean): Boolean;
var
  LProp: TRttiProperty;
begin
  Result := False;
  if (ARttiType = nil) or (AObj = nil) then
    Exit;

  LProp := ARttiType.GetProperty(APropName);
  if (LProp <> nil) and LProp.IsWritable then
  begin
    LProp.SetValue(AObj, TValue.From<Boolean>(AValue));
    Result := True;
  end;
end;

class procedure TFluiThemeApplier.ApplyMotionRTTI(AComp: TComponent;
  APalette: TFluiThemePalette; const AOptions: TFluiThemeApplyOptions);
var
  LPropInfo: PPropInfo;
  LMotionObj: TObject;
  LEffectiveEnabled: Boolean;
  LBeamOn: Boolean;
  LDurationMs: Integer;
begin
  if (not AOptions.ApplyMotion) or (AComp = nil) or (APalette = nil) then
    Exit;

  LPropInfo := GetPropInfo(AComp, 'Motion');
  if (LPropInfo = nil) or (LPropInfo^.PropType^.Kind <> tkClass) then
    Exit;

  LMotionObj := GetObjectProp(AComp, LPropInfo);
  if LMotionObj = nil then
    Exit;

  LEffectiveEnabled := AOptions.MotionEnabled and (not AOptions.ReducedMotion) and
    (AOptions.MotionPreset <> ftmpNone);
  LBeamOn := AOptions.GlobalBorderBeam and LEffectiveEnabled;

  TrySetBoolProp(LMotionObj, 'Enabled', LEffectiveEnabled);
  TrySetBoolProp(LMotionObj, 'BorderBeamEnabled', LBeamOn);
  TrySetBoolProp(LMotionObj, 'BorderBeamOnFocus', LBeamOn);
  TrySetBoolProp(LMotionObj, 'BorderBeamOnActiveTab', LBeamOn);
  TrySetColorProp(LMotionObj, 'BorderBeamColorStart', APalette.Primary);
  TrySetColorProp(LMotionObj, 'BorderBeamColorEnd', APalette.FocusRing);

  case AOptions.MotionPreset of
    ftmpSubtle: LDurationMs := 260;
    ftmpFluent: LDurationMs := 220;
    ftmpBouncy: LDurationMs := 180;
  else
    LDurationMs := 220;
  end;
  TrySetIntProp(LMotionObj, 'TransitionDurationMs', LDurationMs);
end;

class function TFluiThemeApplier.TrySetSubFontColor(AObj: TObject;
  const AFontPropName: string; AColor: TColor): Boolean;
var
  LPropInfo: PPropInfo;
  LSubObj: TObject;
begin
  Result := False;
  if AObj = nil then
    Exit;

  LPropInfo := GetPropInfo(AObj, AFontPropName);
  if (LPropInfo <> nil) and (LPropInfo^.PropType^.Kind = tkClass) then
  begin
    LSubObj := GetObjectProp(AObj, LPropInfo);
    if LSubObj is TFont then
    begin
      TFont(LSubObj).Color := AColor;
      Result := True;
    end;
  end;
end;

class function TFluiThemeApplier.TrySetSubFontName(AObj: TObject;
  const AFontPropName, AFontName: string): Boolean;
var
  LPropInfo: PPropInfo;
  LSubObj: TObject;
begin
  Result := False;
  if (AObj = nil) or (AFontName = '') then
    Exit;

  LPropInfo := GetPropInfo(AObj, AFontPropName);
  if (LPropInfo <> nil) and (LPropInfo^.PropType^.Kind = tkClass) then
  begin
    LSubObj := GetObjectProp(AObj, LPropInfo);
    if LSubObj is TFont then
    begin
      TFont(LSubObj).Name := AFontName;
      Result := True;
    end;
  end;
end;

class function TFluiThemeApplier.ApplyFluiComponentRTTI(AComp: TComponent;
  APalette: TFluiThemePalette; const AOptions: TFluiThemeApplyOptions): Boolean;
var
  LCls: string;
  LRttiCtx: TRttiContext;
  LRttiType: TRttiType;
  LParentSurf: TColor;
begin
  Result := False;
  if (AComp = nil) or (APalette = nil) then
    Exit;

  LCls := AComp.ClassName;
  if not LCls.StartsWith('TFlui', True) then
    Exit;
  if SameText(LCls, 'TFluiTheme') then
    Exit;

  Result := True;
  LParentSurf := APalette.Surface;
  if (AComp is TControl) and (TControl(AComp).Parent is TCustomForm) then
    LParentSurf := APalette.Background;

  // Mapeamento dedicado para os 17 componentes oficiais do ecossistema FLUI
  if SameText(LCls, 'TFluiButton') then
  begin
    TrySetColorProp(AComp, 'FocusRingColor', APalette.FocusRing);
    if GetPropInfo(AComp, 'Variant') <> nil then
    begin
      if SameText(GetEnumProp(AComp, 'Variant'), 'bvDefault') then
      begin
        TrySetColorProp(AComp, 'ButtonColor', APalette.Primary);
        TrySetColorProp(AComp, 'TextColor', APalette.PrimaryText);
        TrySetColorProp(AComp, 'HoverColor', APalette.PrimaryHover);
      end
      else if SameText(GetEnumProp(AComp, 'Variant'), 'bvSecondary') then
      begin
        TrySetColorProp(AComp, 'ButtonColor', APalette.Secondary);
        TrySetColorProp(AComp, 'TextColor', APalette.SecondaryText);
        TrySetColorProp(AComp, 'HoverColor', APalette.SurfaceMuted);
      end
      else if SameText(GetEnumProp(AComp, 'Variant'), 'bvOutline') then
      begin
        TrySetColorProp(AComp, 'ButtonColor', clNone);
        TrySetColorProp(AComp, 'TextColor', APalette.TextPrimary);
        TrySetColorProp(AComp, 'BorderColor', APalette.Border);
        TrySetColorProp(AComp, 'HoverColor', APalette.SurfaceMuted);
      end
      else if SameText(GetEnumProp(AComp, 'Variant'), 'bvGhost') then
      begin
        TrySetColorProp(AComp, 'ButtonColor', clNone);
        TrySetColorProp(AComp, 'TextColor', APalette.TextPrimary);
        TrySetColorProp(AComp, 'HoverColor', APalette.SurfaceMuted);
      end
      else if SameText(GetEnumProp(AComp, 'Variant'), 'bvDestructive') then
      begin
        TrySetColorProp(AComp, 'ButtonColor', APalette.Danger);
        TrySetColorProp(AComp, 'TextColor', APalette.PrimaryText);
      end
      else if SameText(GetEnumProp(AComp, 'Variant'), 'bvLink') then
      begin
        TrySetColorProp(AComp, 'ButtonColor', clNone);
        TrySetColorProp(AComp, 'TextColor', APalette.Primary);
      end
      else if SameText(GetEnumProp(AComp, 'Variant'), 'bvSoft') then
      begin
        TrySetColorProp(AComp, 'ButtonColor', APalette.SurfaceElevated);
        TrySetColorProp(AComp, 'TextColor', APalette.Primary);
      end;
    end
    else
    begin
      TrySetColorProp(AComp, 'ButtonColor', APalette.Primary);
      TrySetColorProp(AComp, 'TextColor', APalette.PrimaryText);
      TrySetColorProp(AComp, 'BorderColor', APalette.Border);
      TrySetColorProp(AComp, 'HoverColor', APalette.PrimaryHover);
    end;
  end
  else if SameText(LCls, 'TFluiEdit4D') then
  begin
    TrySetColorProp(AComp, 'BackgroundColor', APalette.Surface);
    TrySetColorProp(AComp, 'DisabledColor', APalette.SurfaceMuted);
    TrySetColorProp(AComp, 'BorderColor', APalette.Border);
    TrySetColorProp(AComp, 'HoverBorderColor', APalette.BorderHover);
    TrySetColorProp(AComp, 'FocusedColor', APalette.Primary);
    TrySetColorProp(AComp, 'ErrorColor', APalette.Danger);
    TrySetColorProp(AComp, 'SuccessColor', APalette.Success);
    TrySetColorProp(AComp, 'WarningColor', APalette.Warning);
    TrySetColorProp(AComp, 'Color', LParentSurf);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
    TrySetSubFontColor(AComp, 'LabelFont', APalette.TextPrimary);
    TrySetSubFontColor(AComp, 'HelperTextFont', APalette.TextSecondary);
  end
  else if SameText(LCls, 'TFluiPanel') then
  begin
    TrySetColorProp(AComp, 'Color', APalette.Surface);
    TrySetColorProp(AComp, 'BorderColor', APalette.Border);
    TrySetColorProp(AComp, 'HoverColor', APalette.SurfaceElevated);
    TrySetColorProp(AComp, 'HoverBorderColor', APalette.BorderHover);
    TrySetColorProp(AComp, 'DropShadowColor', APalette.ShadowColor);
    TrySetColorProp(AComp, 'AccentBarColor', APalette.Primary);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
  end
  else if SameText(LCls, 'TFluiSwitch') then
  begin
    TrySetColorProp(AComp, 'Color', LParentSurf);
    TrySetColorProp(AComp, 'TrackColorOff', APalette.Border);
    TrySetColorProp(AComp, 'TrackColorOn', APalette.Primary);
    TrySetColorProp(AComp, 'TrackBorderColorOff', APalette.BorderHover);
    TrySetColorProp(AComp, 'TrackBorderColorOn', APalette.Primary);
    TrySetColorProp(AComp, 'ThumbColorOn', APalette.PrimaryText);
    TrySetColorProp(AComp, 'ThumbColorOff', APalette.Surface);
    TrySetColorProp(AComp, 'OutlineThumbColorOff', APalette.TextSecondary);
    TrySetColorProp(AComp, 'IconColorOn', APalette.PrimaryText);
    TrySetColorProp(AComp, 'IconColorOff', APalette.TextSecondary);
    TrySetColorProp(AComp, 'FocusRingColor', APalette.FocusRing);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
    TrySetSubFontColor(AComp, 'DescriptionFont', APalette.TextSecondary);
  end
  else if SameText(LCls, 'TFluiComboBox4D') then
  begin
    TrySetColorProp(AComp, 'BackgroundColor', APalette.Surface);
    TrySetColorProp(AComp, 'DisabledColor', APalette.SurfaceMuted);
    TrySetColorProp(AComp, 'BorderColor', APalette.Border);
    TrySetColorProp(AComp, 'HoverBorderColor', APalette.BorderHover);
    TrySetColorProp(AComp, 'FocusedColor', APalette.Primary);
    TrySetColorProp(AComp, 'HoverColor', APalette.SurfaceMuted);
    TrySetColorProp(AComp, 'PopupBackgroundColor', APalette.SurfaceElevated);
    TrySetColorProp(AComp, 'PopupBorderColor', APalette.Border);
    TrySetColorProp(AComp, 'PopupItemHoverColor', APalette.SurfaceMuted);
    TrySetColorProp(AComp, 'PopupSearchColor', APalette.Surface);
    TrySetColorProp(AComp, 'ChipColor', APalette.Secondary);
    TrySetColorProp(AComp, 'ChipTextColor', APalette.SecondaryText);
    TrySetColorProp(AComp, 'ChipBorderColor', APalette.Border);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
  end
  else if SameText(LCls, 'TFluiCheckBox4D') then
  begin
    TrySetColorProp(AComp, 'ColorStart', APalette.Surface);
    TrySetColorProp(AComp, 'ColorEnd', APalette.Surface);
    TrySetColorProp(AComp, 'BorderColor', APalette.BorderHover);
    TrySetColorProp(AComp, 'CheckedColor', APalette.Primary);
    TrySetColorProp(AComp, 'ColorCheckedStart', APalette.Primary);
    TrySetColorProp(AComp, 'ColorCheckedEnd', APalette.PrimaryHover);
    TrySetColorProp(AComp, 'CheckmarkColor', APalette.PrimaryText);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
  end
  else if SameText(LCls, 'TFluiRadioButton') or SameText(LCls, 'TFluiRadioGroup') then
  begin
    TrySetColorProp(AComp, 'Color', LParentSurf);
    TrySetColorProp(AComp, 'AccentColor', APalette.Primary);
    TrySetColorProp(AComp, 'BorderColor', APalette.BorderHover);
    TrySetColorProp(AComp, 'HoverBorderColor', APalette.Primary);
    TrySetColorProp(AComp, 'DotColor', APalette.PrimaryText);
    TrySetColorProp(AComp, 'CardColor', APalette.Surface);
    TrySetColorProp(AComp, 'CardHoverColor', APalette.SurfaceElevated);
    TrySetColorProp(AComp, 'CardSelectedColor', APalette.SurfaceMuted);
    TrySetColorProp(AComp, 'CardBorderColor', APalette.Border);
    TrySetColorProp(AComp, 'CardSelectedBorderColor', APalette.Primary);
    TrySetColorProp(AComp, 'FrameColor', APalette.Border);
    TrySetColorProp(AComp, 'FocusRingColor', APalette.FocusRing);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
    TrySetSubFontColor(AComp, 'CaptionFont', APalette.TextPrimary);
    TrySetSubFontColor(AComp, 'DescriptionFont', APalette.TextSecondary);
  end
  else if SameText(LCls, 'TFluiDatePicker') then
  begin
    TrySetColorProp(AComp, 'Color', LParentSurf);
    TrySetColorProp(AComp, 'BackgroundColor', APalette.Surface);
    TrySetColorProp(AComp, 'BorderColor', APalette.Border);
    TrySetColorProp(AComp, 'FocusedColor', APalette.Primary);
    TrySetColorProp(AComp, 'HoverColor', APalette.SurfaceMuted);
    TrySetColorProp(AComp, 'PlaceholderColor', APalette.TextMuted);
    TrySetColorProp(AComp, 'IconColor', APalette.TextSecondary);
    TrySetColorProp(AComp, 'AccentColor', APalette.Primary);
    TrySetColorProp(AComp, 'AccentTextColor', APalette.PrimaryText);
    TrySetColorProp(AComp, 'RangeFillColor', APalette.SurfaceMuted);
    TrySetColorProp(AComp, 'TodayRingColor', APalette.Primary);
    TrySetColorProp(AComp, 'HoverDayColor', APalette.SurfaceMuted);
    TrySetColorProp(AComp, 'PopupBackgroundColor', APalette.SurfaceElevated);
    TrySetColorProp(AComp, 'PopupBorderColor', APalette.Border);
    TrySetColorProp(AComp, 'HeaderTextColor', APalette.TextPrimary);
    TrySetColorProp(AComp, 'WeekdayTextColor', APalette.TextSecondary);
    TrySetColorProp(AComp, 'OutsideMonthTextColor', APalette.TextMuted);
    TrySetColorProp(AComp, 'DisabledDayTextColor', APalette.TextMuted);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
    TrySetSubFontColor(AComp, 'LabelFont', APalette.TextPrimary);
    TrySetSubFontColor(AComp, 'HelperTextFont', APalette.TextSecondary);
  end
  else if SameText(LCls, 'TFluiDBGrid') then
  begin
    TrySetColorProp(AComp, 'Color', APalette.Surface);
    TrySetColorProp(AComp, 'BorderColor', APalette.Border);
    TrySetColorProp(AComp, 'HeaderColor', APalette.SurfaceMuted);
    TrySetColorProp(AComp, 'HeaderHoverColor', APalette.SurfaceElevated);
    TrySetColorProp(AComp, 'HeaderBottomBorderColor', APalette.Border);
    TrySetColorProp(AComp, 'GridLineColor', APalette.Border);
    TrySetColorProp(AComp, 'OddRowColor', APalette.Surface);
    TrySetColorProp(AComp, 'EvenRowColor', APalette.Background);
    TrySetColorProp(AComp, 'HoverRowColor', APalette.SurfaceElevated);
    TrySetColorProp(AComp, 'SelectedRowColor', APalette.Primary);
    TrySetColorProp(AComp, 'SelectedFontColor', APalette.PrimaryText);
    TrySetColorProp(AComp, 'ActiveBarColor', APalette.Primary);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
    TrySetSubFontColor(AComp, 'HeaderFont', APalette.TextSecondary);
  end
  else if SameText(LCls, 'TFluiPageControl') then
  begin
    TrySetColorProp(AComp, 'Color', APalette.Surface);
    TrySetColorProp(AComp, 'ContentColor', APalette.Surface);
    TrySetColorProp(AComp, 'IndicatorColor', APalette.Primary);
    TrySetColorProp(AComp, 'BorderColor', APalette.Border);
    TrySetColorProp(AComp, 'DividerColor', APalette.Border);
    TrySetColorProp(AComp, 'TrackColor', APalette.SurfaceMuted);
    TrySetColorProp(AComp, 'ActiveTabColor', APalette.SurfaceElevated);
    TrySetColorProp(AComp, 'HoverTabColor', APalette.SurfaceMuted);
    TrySetColorProp(AComp, 'TabTextColor', APalette.TextSecondary);
    TrySetColorProp(AComp, 'ActiveTabTextColor', APalette.TextPrimary);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
  end
  else if SameText(LCls, 'TFluiCalendar') then
  begin
    TrySetColorProp(AComp, 'Color', APalette.Surface);
    TrySetColorProp(AComp, 'BackgroundColor', APalette.Surface);
    TrySetColorProp(AComp, 'SidebarColor', APalette.Background);
    TrySetColorProp(AComp, 'BorderColor', APalette.Border);
    TrySetColorProp(AComp, 'GridLineColor', APalette.Border);
    TrySetColorProp(AComp, 'AccentColor', APalette.Primary);
    TrySetColorProp(AComp, 'TodayColor', APalette.Primary);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
  end
  else if SameText(LCls, 'TFluiProgressBar') then
  begin
    TrySetColorProp(AComp, 'Color', LParentSurf);
    TrySetColorProp(AComp, 'TrackColor', APalette.SurfaceMuted);
    TrySetColorProp(AComp, 'FillColor', APalette.Primary);
    TrySetColorProp(AComp, 'FillColorEnd', APalette.PrimaryHover);
    TrySetColorProp(AComp, 'BorderColor', APalette.Border);
    TrySetColorProp(AComp, 'ColorSuccess', APalette.Success);
    TrySetColorProp(AComp, 'ColorWarning', APalette.Warning);
    TrySetColorProp(AComp, 'ColorDanger', APalette.Danger);
    TrySetColorProp(AComp, 'UptimeNoDataColor', APalette.SurfaceMuted);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
    TrySetSubFontColor(AComp, 'SubtitleFont', APalette.TextSecondary);
    TrySetSubFontColor(AComp, 'ValueFont', APalette.TextPrimary);
  end
  else if SameText(LCls, 'TFluiScrollBox') then
  begin
    TrySetColorProp(AComp, 'BackgroundColor', APalette.Surface);
    TrySetColorProp(AComp, 'Color', APalette.Surface);
    TrySetColorProp(AComp, 'BorderColor', APalette.Border);
    TrySetColorProp(AComp, 'ScrollBarTrackColor', APalette.ScrollTrack);
    TrySetColorProp(AComp, 'ScrollBarThumbColor', APalette.ScrollThumb);
    TrySetColorProp(AComp, 'ScrollBarThumbHoverColor', APalette.ScrollThumbHover);
    TrySetColorProp(AComp, 'ScrollBarThumbActiveColor', APalette.ScrollThumbActive);
  end
  else if SameText(LCls, 'TFluiSlider') then
  begin
    TrySetColorProp(AComp, 'Color', LParentSurf);
    TrySetColorProp(AComp, 'TrackColor', APalette.Border);
    TrySetColorProp(AComp, 'FillColor', APalette.Primary);
    TrySetColorProp(AComp, 'FillColorEnd', APalette.PrimaryHover);
    TrySetColorProp(AComp, 'ThumbColor', APalette.Surface);
    TrySetColorProp(AComp, 'ThumbBorderColor', APalette.Primary);
    TrySetColorProp(AComp, 'FocusRingColor', APalette.FocusRing);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
    TrySetSubFontColor(AComp, 'LabelFont', APalette.TextSecondary);
  end
  else if SameText(LCls, 'TFluiStepper') then
  begin
    TrySetColorProp(AComp, 'Color', LParentSurf);
    TrySetColorProp(AComp, 'ActiveColor', APalette.Primary);
    TrySetColorProp(AComp, 'CompletedColor', APalette.Success);
    TrySetColorProp(AComp, 'PendingColor', APalette.Border);
    TrySetColorProp(AComp, 'ErrorColor', APalette.Danger);
    TrySetColorProp(AComp, 'ConnectorColor', APalette.Border);
    TrySetColorProp(AComp, 'TitleColor', APalette.TextPrimary);
    TrySetColorProp(AComp, 'DescriptionColor', APalette.TextSecondary);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
  end
  else if SameText(LCls, 'TFluiInputOTP') then
  begin
    TrySetColorProp(AComp, 'Color', LParentSurf);
    TrySetColorProp(AComp, 'BackgroundColor', APalette.Surface);
    TrySetColorProp(AComp, 'BorderColor', APalette.Border);
    TrySetColorProp(AComp, 'FocusedColor', APalette.Primary);
    TrySetColorProp(AComp, 'FocusRingColor', APalette.FocusRing);
    TrySetColorProp(AComp, 'ErrorColor', APalette.Danger);
    TrySetColorProp(AComp, 'SuccessColor', APalette.Success);
    TrySetColorProp(AComp, 'WarningColor', APalette.Warning);
    TrySetColorProp(AComp, 'TextColor', APalette.TextPrimary);
    TrySetColorProp(AComp, 'SeparatorColor', APalette.TextSecondary);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
  end
  else if SameText(LCls, 'TFluiToast') then
  begin
    TrySetColorProp(AComp, 'DefaultBackgroundColor', APalette.SurfaceElevated);
    TrySetColorProp(AComp, 'DefaultBorderColor', APalette.Border);
    TrySetColorProp(AComp, 'DefaultTitleColor', APalette.TextPrimary);
    TrySetColorProp(AComp, 'DefaultMessageColor', APalette.TextSecondary);
  end
  else if SameText(LCls, 'TFluiLabel') then
  begin
    if TryGetBoolProp(AComp, 'AutoTheme', True) then
    begin
      LRttiCtx := TRttiContext.Create;
      try
        LRttiType := LRttiCtx.GetType(AComp.ClassType);
        if LRttiType <> nil then
        begin
          TrySetRttiBool(LRttiType, AComp, 'ThemeIsDark', AOptions.IsDark);
          TrySetRttiColor(LRttiType, AComp, 'ThemeTextPrimary', APalette.TextPrimary);
          TrySetRttiColor(LRttiType, AComp, 'ThemeTextSecondary', APalette.TextSecondary);
          TrySetRttiColor(LRttiType, AComp, 'ThemeTextMuted', APalette.TextMuted);
          TrySetRttiColor(LRttiType, AComp, 'ThemePrimary', APalette.Primary);
          TrySetRttiColor(LRttiType, AComp, 'ThemePrimaryHover', APalette.PrimaryHover);
          TrySetRttiColor(LRttiType, AComp, 'ThemeSurface', APalette.Surface);
          TrySetRttiColor(LRttiType, AComp, 'ThemeSurfaceMuted', APalette.SurfaceMuted);
          TrySetRttiColor(LRttiType, AComp, 'ThemeBorder', APalette.Border);
          TrySetRttiColor(LRttiType, AComp, 'ThemeSuccess', APalette.Success);
          TrySetRttiColor(LRttiType, AComp, 'ThemeWarning', APalette.Warning);
          TrySetRttiColor(LRttiType, AComp, 'ThemeDanger', APalette.Danger);
          TrySetRttiColor(LRttiType, AComp, 'ThemeFocusRing', APalette.FocusRing);
        end;
      finally
        LRttiCtx.Free;
      end;
      TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
    end;
  end
  else if SameText(LCls, 'TFluiMotionCard') then
  begin
    TrySetColorProp(AComp, 'CardColor', APalette.Surface);
    TrySetColorProp(AComp, 'BorderColor', APalette.Border);
    TrySetColorProp(AComp, 'TitleColor', APalette.TextPrimary);
    TrySetColorProp(AComp, 'SubtitleColor', APalette.TextSecondary);
    TrySetColorProp(AComp, 'AccentColor', APalette.Primary);
    TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
  end
  else if SameText(LCls, 'TFluiMotionButton') then
  begin
    TrySetColorProp(AComp, 'ButtonColor', APalette.Primary);
    TrySetColorProp(AComp, 'HoverColor', APalette.PrimaryHover);
    TrySetColorProp(AComp, 'TextColor', APalette.PrimaryText);
    TrySetSubFontColor(AComp, 'Font', APalette.PrimaryText);
  end
  else
  begin
    // Fallback RTTI inteligente para futuros componentes TFlui*
    LRttiCtx := TRttiContext.Create;
    try
      LRttiType := LRttiCtx.GetType(AComp.ClassType);
      if LRttiType <> nil then
      begin
        TrySetColorProp(AComp, 'BackgroundColor', APalette.Surface);
        TrySetColorProp(AComp, 'BorderColor', APalette.Border);
        TrySetColorProp(AComp, 'FocusedColor', APalette.Primary);
        TrySetColorProp(AComp, 'FocusRingColor', APalette.FocusRing);
        TrySetColorProp(AComp, 'AccentColor', APalette.Primary);
        TrySetSubFontColor(AComp, 'Font', APalette.TextPrimary);
      end;
    finally
      LRttiCtx.Free;
    end;
  end;

  if AOptions.ApplyRounding then
  begin
    if not TrySetIntProp(AComp, 'Rounding', AOptions.RoundingValue) then
      if not TrySetIntProp(AComp, 'BorderRadius', AOptions.RoundingValue) then
        TrySetIntProp(AComp, 'CornerRadius', AOptions.RoundingValue);
  end;

  if AOptions.ApplyFont and (AOptions.FontName <> '') then
  begin
    TrySetSubFontName(AComp, 'Font', AOptions.FontName);
    TrySetSubFontName(AComp, 'LabelFont', AOptions.FontName);
    TrySetSubFontName(AComp, 'DescriptionFont', AOptions.FontName);
    TrySetSubFontName(AComp, 'SubtitleFont', AOptions.FontName);
    TrySetSubFontName(AComp, 'HelperTextFont', AOptions.FontName);
    TrySetSubFontName(AComp, 'ValueFont', AOptions.FontName);
  end;

  if AOptions.ApplyMotion then
    ApplyMotionRTTI(AComp, APalette, AOptions);
end;

class procedure TFluiThemeApplier.ApplyStandardControlTheme(AComp: TComponent;
  APalette: TFluiThemePalette; const AOptions: TFluiThemeApplyOptions);
begin
  if (AComp = nil) or (APalette = nil) then
    Exit;

  if AComp is TCustomPanel then
  begin
    TPanel(AComp).ParentBackground := False;
    TPanel(AComp).Color := APalette.Surface;
    TPanel(AComp).Font.Color := APalette.TextPrimary;
  end
  else if AComp is TScrollBox then
  begin
    TScrollBox(AComp).ParentColor := False;
    TScrollBox(AComp).Color := APalette.Background;
    TScrollBox(AComp).Font.Color := APalette.TextPrimary;
  end
  else if AComp is TCustomGroupBox then
  begin
    TGroupBox(AComp).Font.Color := APalette.TextPrimary;
  end
  else if AComp is TCustomLabel then
  begin
    TLabel(AComp).Font.Color := APalette.TextPrimary;
  end
  else if AComp is TCustomEdit then
  begin
    TEdit(AComp).Color := APalette.Surface;
    TEdit(AComp).Font.Color := APalette.TextPrimary;
  end
  else if AComp is TCustomComboBox then
  begin
    TComboBox(AComp).Color := APalette.Surface;
    TComboBox(AComp).Font.Color := APalette.TextPrimary;
  end
  else if AComp is TCustomCheckBox then
  begin
    TCheckBox(AComp).Font.Color := APalette.TextPrimary;
  end;

  if AOptions.ApplyFont and (AOptions.FontName <> '') then
    TrySetSubFontName(AComp, 'Font', AOptions.FontName);
end;

class procedure TFluiThemeApplier.ApplyComponentInternal(AThemeObj: TObject;
  APalette: TFluiThemePalette; AComp: TComponent;
  const AOptions: TFluiThemeApplyOptions; AVisited: TList);
var
  LAware: IFluiThemeAware;
  I: Integer;
  LWinCtrl: TWinControl;
  LForm: TCustomForm;
  LHandledByFlui: Boolean;
  LMotionEnabled: Boolean;
  LMotionLParam: NativeInt;
begin
  if (AComp = nil) or (AVisited.IndexOf(AComp) >= 0) then
    Exit;
  AVisited.Add(AComp);

  // Passo A: Interface IFluiThemeAware tem prioridade máxima
  if Supports(AComp, IFluiThemeAware, LAware) then
  begin
    LAware.ApplyFluiTheme(AThemeObj);
    if AOptions.ApplyMotion then
      ApplyMotionRTTI(AComp, APalette, AOptions);
  end
  else
  begin
    // Passo C (Form host)
    if AComp is TCustomForm then
    begin
      LForm := TCustomForm(AComp);
      if AOptions.ThemeForm then
      begin
        LForm.Color := APalette.Background;
        LForm.Font.Color := APalette.TextPrimary;
        if AOptions.ApplyFont and (AOptions.FontName <> '') then
          LForm.Font.Name := AOptions.FontName;
      end;
      if AOptions.ThemeWindowTitleBar then
        ApplyDarkTitleBar(LForm, AOptions.IsDark);
    end
    else
    begin
      // Passo B: Mapeador RTTI inteligente para componentes TFlui*
      LHandledByFlui := ApplyFluiComponentRTTI(AComp, APalette, AOptions);

      // Passo C (Controles VCL padrão, se habilitado)
      if (not LHandledByFlui) and AOptions.ThemeStandardControls then
        ApplyStandardControlTheme(AComp, APalette, AOptions);
    end;
  end;

  // Recursão sobre Controls[] (hierarquia visual)
  if AComp is TWinControl then
  begin
    LWinCtrl := TWinControl(AComp);
    for I := 0 to LWinCtrl.ControlCount - 1 do
      ApplyComponentInternal(AThemeObj, APalette, LWinCtrl.Controls[I], AOptions, AVisited);
  end;

  // Recursão sobre Components[] (componentes não-visuais como TFluiToast ou controles owned)
  for I := 0 to AComp.ComponentCount - 1 do
    ApplyComponentInternal(AThemeObj, APalette, AComp.Components[I], AOptions, AVisited);

  // Passo D: Broadcast WM_FLUI_THEME_CHANGED + WM_FLUI_MOTION_CONFIG + repintura
  if AComp is TWinControl then
  begin
    LWinCtrl := TWinControl(AComp);
    if LWinCtrl.HandleAllocated then
    begin
      SendMessage(LWinCtrl.Handle, WM_FLUI_THEME_CHANGED,
        WPARAM(Ord(AOptions.IsDark)), LPARAM(AThemeObj));

      if AOptions.ApplyMotion then
      begin
        LMotionEnabled := AOptions.MotionEnabled and (not AOptions.ReducedMotion) and
          (AOptions.MotionPreset <> ftmpNone);
        LMotionLParam := (Ord(AOptions.MotionPreset) and $FF) or $400;
        if AOptions.GlobalBorderBeam and LMotionEnabled then
          LMotionLParam := LMotionLParam or $100;
        if AOptions.ReducedMotion then
          LMotionLParam := LMotionLParam or $200;
        SendMessage(LWinCtrl.Handle, WM_FLUI_MOTION_CONFIG,
          WPARAM(Ord(LMotionEnabled)), LPARAM(LMotionLParam));
      end;
    end;
    LWinCtrl.Invalidate;
  end
  else if AComp is TControl then
    TControl(AComp).Invalidate;
end;

class procedure TFluiThemeApplier.ApplyToComponentTree(AThemeObj: TObject;
  APalette: TFluiThemePalette; ARoot: TComponent;
  const AOptions: TFluiThemeApplyOptions);
var
  LVisited: TList;
begin
  if (ARoot = nil) or (APalette = nil) then
    Exit;

  LVisited := TList.Create;
  try
    ApplyComponentInternal(AThemeObj, APalette, ARoot, AOptions, LVisited);
  finally
    LVisited.Free;
  end;
end;

end.
