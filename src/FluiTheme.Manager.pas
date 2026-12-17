unit FluiTheme.Manager;

interface

uses
  System.SysUtils,
  System.Classes,
  System.Generics.Collections,
  Vcl.Forms,
  FluiTheme.Types,
  FluiTheme.Applier;

type
  TFluiThemeListener = procedure(Sender: TObject) of object;

  TFluiThemeManager = class
  private
    class var FInstance: TFluiThemeManager;
  private
    FActiveTheme: TObject;
    FActivePalette: TFluiThemePalette;
    FActiveMode: TFluiThemeMode;
    FActivePreset: TFluiThemePreset;
    FListeners: TList<TFluiThemeListener>;
    function GetIsDark: Boolean;
  public
    constructor Create;
    destructor Destroy; override;

    class function Instance: TFluiThemeManager;
    class procedure ReleaseInstance;

    procedure Subscribe(const ACallback: TFluiThemeListener);
    procedure Unsubscribe(const ACallback: TFluiThemeListener);

    procedure RegisterTheme(AThemeObj: TObject; APalette: TFluiThemePalette;
      AMode: TFluiThemeMode; APreset: TFluiThemePreset);
    procedure UnregisterTheme(AThemeObj: TObject);
    procedure ApplyGlobalTheme(AThemeObj: TObject; APalette: TFluiThemePalette;
      const AOptions: TFluiThemeApplyOptions);
    procedure NotifyAll(ASender: TObject);

    property ActiveTheme: TObject read FActiveTheme;
    property ActivePalette: TFluiThemePalette read FActivePalette;
    property ActiveMode: TFluiThemeMode read FActiveMode;
    property ActivePreset: TFluiThemePreset read FActivePreset;
    property IsDark: Boolean read GetIsDark;
  end;

implementation

{ TFluiThemeManager }

constructor TFluiThemeManager.Create;
begin
  inherited Create;
  FActiveTheme := nil;
  FActiveMode := ftmLight;
  FActivePreset := ftpBlue;
  FActivePalette := TFluiThemePalette.Create;
  FListeners := TList<TFluiThemeListener>.Create;
end;

destructor TFluiThemeManager.Destroy;
begin
  FreeAndNil(FListeners);
  FreeAndNil(FActivePalette);
  inherited Destroy;
end;

class function TFluiThemeManager.Instance: TFluiThemeManager;
begin
  if FInstance = nil then
    FInstance := TFluiThemeManager.Create;
  Result := FInstance;
end;

class procedure TFluiThemeManager.ReleaseInstance;
begin
  FreeAndNil(FInstance);
end;

function TFluiThemeManager.GetIsDark: Boolean;
begin
  if FActiveMode = ftmDark then
    Result := True
  else if FActiveMode = ftmLight then
    Result := False
  else
    Result := FActivePalette.IsDarkSurface;
end;

procedure TFluiThemeManager.Subscribe(const ACallback: TFluiThemeListener);
var
  I: Integer;
begin
  if not Assigned(ACallback) then
    Exit;

  for I := 0 to FListeners.Count - 1 do
    if TMethod(FListeners[I]) = TMethod(ACallback) then
      Exit;

  FListeners.Add(ACallback);
end;

procedure TFluiThemeManager.Unsubscribe(const ACallback: TFluiThemeListener);
var
  I: Integer;
begin
  if not Assigned(ACallback) then
    Exit;

  for I := FListeners.Count - 1 downto 0 do
    if TMethod(FListeners[I]) = TMethod(ACallback) then
      FListeners.Delete(I);
end;

procedure TFluiThemeManager.RegisterTheme(AThemeObj: TObject;
  APalette: TFluiThemePalette; AMode: TFluiThemeMode; APreset: TFluiThemePreset);
begin
  FActiveTheme := AThemeObj;
  FActiveMode := AMode;
  FActivePreset := APreset;
  if APalette <> nil then
    FActivePalette.Assign(APalette);
end;

procedure TFluiThemeManager.UnregisterTheme(AThemeObj: TObject);
begin
  if FActiveTheme = AThemeObj then
    FActiveTheme := nil;
end;

procedure TFluiThemeManager.ApplyGlobalTheme(AThemeObj: TObject;
  APalette: TFluiThemePalette; const AOptions: TFluiThemeApplyOptions);
var
  I: Integer;
begin
  if APalette <> nil then
    FActivePalette.Assign(APalette);

  if Screen <> nil then
  begin
    for I := 0 to Screen.FormCount - 1 do
      TFluiThemeApplier.ApplyToComponentTree(AThemeObj, FActivePalette, Screen.Forms[I], AOptions);
  end;

  NotifyAll(AThemeObj);
end;

procedure TFluiThemeManager.NotifyAll(ASender: TObject);
var
  I: Integer;
  LSnapshot: TArray<TFluiThemeListener>;
begin
  if FListeners.Count = 0 then
    Exit;

  LSnapshot := FListeners.ToArray;
  for I := Low(LSnapshot) to High(LSnapshot) do
    if Assigned(LSnapshot[I]) then
      LSnapshot[I](ASender);
end;

initialization

finalization
  TFluiThemeManager.ReleaseInstance;

end.
