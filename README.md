<p align="center">
  <img src="assets/FLUI-logo.png" alt="FLUI Theme 4D Logo" width="280">
</p>

<h1 align="center">FluiTheme4D</h1>

<p align="center">
  <strong>Motor mestre de temas (Light, Dark e Custom) para todo o ecossistema FLUI Delphi VCL — com 8 presets Shadcn, 24 tokens de paleta, mapeamento RTTI inteligente para todos os 18 componentes FLUI, barra de título escura nativa Windows 10/11 (DWM), broadcast <code>WM_FLUI_THEME_CHANGED</code> e serialização JSON.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Delphi-VCL-red.svg" alt="Delphi VCL">
  <img src="https://img.shields.io/badge/Engine-RTTI%20%2B%20IFluiThemeAware-blue.svg" alt="RTTI + Interface">
  <img src="https://img.shields.io/badge/Palette-FLUI-2563EB.svg" alt="Palette FLUI">
  <img src="https://img.shields.io/badge/License-MIT-green.svg" alt="License">
  <img src="https://img.shields.io/badge/Platform-Windows-lightgrey.svg" alt="Windows">
</p>

---

## 📸 Demonstração

<p align="center">
  <img src="assets/demo-preview.png" alt="Demonstração Interativa FluiTheme4D em Dark Mode" width="850">
</p>

---

## 🌟 Destaques e Arquitetura Multi-Unit

O **FluiTheme4D** foi projetado com arquitetura limpa em **4 units independentes** dentro de `src/`, zero dependências externas e acoplamento nulo entre pacotes:

- 📦 **`src\FluiTheme.Types.pas`:** Enumeradores (`TFluiThemeMode`, `TFluiThemePreset`, `TFluiThemeScope`, `TFluiThemeRounding`), constante de mensagem `WM_FLUI_THEME_CHANGED = WM_USER + 750`, interface `IFluiThemeAware`, paleta completa `TFluiThemePalette` com **24 tokens BGR (`$00BBGGRR`)** inspirados no Shadcn Light & Dark, e utilitários de conversão Hex/Luminância/Blend.
- 🧠 **`src\FluiTheme.Applier.pas`:** Motor recursivo de aplicação de tema em 4 estágios:
  1. **Prioridade `IFluiThemeAware`:** Se o controle implementar a interface, chama diretamente `ApplyFluiTheme(ATheme)`.
  2. **Mapeador RTTI Inteligente (18 Componentes FLUI):** Via `System.TypInfo` e `System.Rtti` (sem depender diretamente das units dos componentes!), tematiza automaticamente todos os 18 componentes do ecossistema FLUI e propaga `Rounding` e `FontName`.
  3. **Formulário, DWM & VCL Padrão:** Tematiza `TCustomForm`, ativa **Dark Title Bar** no Windows 10/11 via carregamento dinâmico de `DwmSetWindowAttribute` (`dwmapi.dll`, atributo 20 com fallback 19) e opcionalmente controles VCL padrão (`ThemeStandardControls`).
  4. **Broadcast `WM_FLUI_THEME_CHANGED`:** Notifica todos os `TWinControl` filhos via `SendMessage` para atualização imediata de componentes personalizados.
- 🌐 **`src\FluiTheme.Manager.pas`:** Singleton global `TFluiThemeManager` com referência ao tema ativo, lista de assinantes (`Subscribe`/`Unsubscribe`), `ApplyGlobalTheme` e `NotifyAll`.
- 🎛️ **`src\FluiTheme4D.pas`:** Componente não-visual mestre **`TFluiTheme`**, registrado na paleta **FLUI**, funcionando ao vivo tanto em **Design-Time** (no Object Inspector) quanto em **Runtime**, com `ExportToJSON` e `ImportFromJSON`.

---

## 🧩 18 Componentes FLUI Tematizados Automaticamente

Sem adicionar uma única unit extra ao seu `uses`, o `TFluiTheme` detecta e aplica os tokens da paleta em toda a família FLUI:

| Componente | Propriedades Mapeadas via RTTI |
| :--- | :--- |
| `TFluiButton` | `ButtonColor`, `TextColor`, `BorderColor`, `FocusRingColor`, `HoverColor` |
| `TFluiEdit4D` | `BackgroundColor`, `DisabledColor`, `BorderColor`, `HoverBorderColor`, `FocusedColor`, `ErrorColor`, `SuccessColor`, `WarningColor`, `Color`, `Font`, `LabelFont`, `HelperTextFont` |
| `TFluiPanel` | `Color`, `BorderColor`, `HoverColor`, `HoverBorderColor`, `DropShadowColor`, `AccentBarColor`, `Font` |
| `TFluiSwitch` | `Color`, `TrackColorOff`, `TrackColorOn`, `TrackBorderColorOn`, `ThumbColorOn`, `ThumbColorOff`, `FocusRingColor`, `Font`, `DescriptionFont` |
| `TFluiComboBox4D` | `BackgroundColor`, `DisabledColor`, `BorderColor`, `HoverBorderColor`, `FocusedColor`, `HoverColor`, `PopupBackgroundColor`, `PopupBorderColor`, `PopupItemHoverColor`, `PopupSearchColor`, `ChipColor`, `ChipTextColor`, `ChipBorderColor`, `Font` |
| `TFluiCheckBox4D` | `ColorStart`, `ColorEnd`, `BorderColor`, `CheckedColor`, `ColorCheckedStart`, `ColorCheckedEnd`, `CheckmarkColor`, `Font` |
| `TFluiRadioButton` / `TFluiRadioGroup` | `Color`, `BorderColor`, `CheckedColor`, `FocusRingColor`, `Font`, `DescriptionFont` |
| `TFluiDatePicker` | `BackgroundColor`, `BorderColor`, `FocusedColor`, `AccentColor`, `PopupBackgroundColor`, `Font` |
| `TFluiDBGrid` | `Color`, `FixedColor`, `AlternateRowColor`, `GridLineColor`, `SelectionColor`, `BorderColor`, `Font` |
| `TFluiPageControl` | `Color`, `ContentColor`, `IndicatorColor`, `BorderColor`, `ActiveTabColor`, `TabTextColor`, `ActiveTabTextColor`, `Font` |
| `TFluiCalendar` | `Color`, `BackgroundColor`, `SurfaceColor`, `BorderColor`, `AccentColor`, `TextColor`, `MutedTextColor`, `Font` |
| `TFluiProgressBar` | `Color`, `TrackColor`, `FillColor`, `FillColorEnd`, `BorderColor`, `ColorSuccess`, `ColorWarning`, `ColorDanger`, `Font`, `SubtitleFont`, `ValueFont` |
| `TFluiScrollBox` | `BackgroundColor`, `Color`, `BorderColor`, `ScrollBarTrackColor`, `ScrollBarThumbColor`, `ScrollBarThumbHoverColor`, `ScrollBarThumbActiveColor` |
| `TFluiSlider` | `Color`, `TrackColor`, `FillColor`, `FillColorEnd`, `ThumbColor`, `ThumbBorderColor`, `FocusRingColor`, `Font`, `LabelFont` |
| `TFluiStepper` | `Color`, `ActiveColor`, `CompletedColor`, `PendingColor`, `ErrorColor`, `ConnectorColor`, `TitleColor`, `DescriptionColor`, `Font` |
| `TFluiInputOTP` | `Color`, `BackgroundColor`, `BorderColor`, `FocusedColor`, `FocusRingColor`, `ErrorColor`, `SuccessColor`, `WarningColor`, `TextColor`, `Font` |
| `TFluiToast` | `DefaultBackgroundColor`, `DefaultBorderColor`, `DefaultTitleColor`, `DefaultMessageColor` |
| `TFluiLabel` | `ThemeIsDark`, `ThemeTextPrimary`, `ThemeTextSecondary`, `ThemeTextMuted`, `ThemePrimary`, `ThemePrimaryHover`, `ThemeSurface`, `ThemeSurfaceMuted`, `ThemeBorder`, `ThemeSuccess`, `ThemeWarning`, `ThemeDanger`, `ThemeFocusRing`, `Font` (respeitando `AutoTheme`) |

---

## 📦 Instalação

1. Abra o Delphi IDE (compatível do Delphi XE ao Delphi 12 Athens).
2. Abra o pacote `FluiTheme4D.dpk` localizado na raiz do projeto.
3. No painel **Project Manager**, clique com o botão direito em `FluiTheme4D.bpl`:
   - Selecione **Build** (ou `Shift + F9`).
   - Selecione **Install**.
4. O componente **`TFluiTheme`** será registrado na paleta de componentes sob a categoria **FLUI**.
5. Adicione a pasta `src` ao **Library Path** do Delphi:
   - Acesse **Tools > Options > Language > Delphi > Library**.
   - Em **Selected Platform** (Win32 / Win64), adicione `...\FluiTheme4D\src` ao campo **Library Path**.

---

## 📋 Propriedades e Métodos do `TFluiTheme`

### ⚙️ Propriedades Publicadas

| Propriedade | Tipo | Padrão | Descrição |
| :--- | :--- | :--- | :--- |
| `Mode` | `TFluiThemeMode` | `ftmLight` | Modo de cor ativo: `ftmLight`, `ftmDark` ou `ftmCustom`. |
| `Preset` | `TFluiThemePreset` | `ftpBlue` | Esquema de destaque (`ftpZinc`, `ftpBlue`, `ftpViolet`, `ftpEmerald`, `ftpRose`, `ftpAmber`, `ftpIndigo`, `ftpSlate`). |
| `Scope` | `TFluiThemeScope` | `ftsOwnerForm` | Escopo de aplicação: formulário dono (`ftsOwnerForm`), todos os forms abertos (`ftsAllOpenForms`) ou global (`ftsGlobal`). |
| `Palette` | `TFluiThemePalette` | Light Blue | Conjunto editável de 24 tokens de cor (`Background`, `Surface`, `SurfaceElevated`, `SurfaceMuted`, `Border`, `BorderHover`, `TextPrimary`, `TextSecondary`, `TextMuted`, `Primary`, `PrimaryHover`, `PrimaryText`, `Secondary`, `SecondaryText`, `Success`, `Warning`, `Danger`, `Info`, `FocusRing`, `ShadowColor`, `ScrollTrack`, `ScrollThumb`, `ScrollThumbHover`, `ScrollThumbActive`). |
| `RoundingStyle` | `TFluiThemeRounding` | `ftrDefault` | Curvatura padronizada (`ftrSharp` 0px, `ftrDefault` 8px, `ftrRounded` 14px, `ftrPill` 999px, `ftrCustom`). |
| `DefaultRounding` | `Integer` | `8` | Raio em pixels usado quando `RoundingStyle = ftrCustom`. |
| `ApplyRounding` | `Boolean` | `False` | Propaga o arredondamento para componentes FLUI com `Rounding`/`BorderRadius`/`CornerRadius`. |
| `FontName` | `string` | `'Google Sans'` | Nome da família tipográfica propagada quando `ApplyFont = True`. |
| `ApplyFont` | `Boolean` | `False` | Propaga `FontName` para o formulário e componentes da árvore. |
| `AutoApply` | `Boolean` | `True` | Reaplica o tema automaticamente ao carregar e em qualquer alteração de propriedade (inclusive em Design-Time). |
| `ThemeForm` | `Boolean` | `True` | Aplica `Background` e `TextPrimary` ao `TCustomForm` hospedeiro. |
| `ThemeWindowTitleBar` | `Boolean` | `True` | Ativa a barra de título escura nativa do Windows 10/11 via `dwmapi.dll` (`DwmSetWindowAttribute`). |
| `ThemeStandardControls` | `Boolean` | `False` | Estende a tematização para controles VCL nativos (`TPanel`, `TScrollBox`, `TLabel`, `TGroupBox`, `TEdit`, `TComboBox`, `TCheckBox`). |

### ⚡ Métodos Públicos e Eventos

| Membro | Assinatura | Descrição |
| :--- | :--- | :--- |
| `ApplyTheme` | `procedure ApplyTheme;` | Aplica a paleta atual conforme `Scope` e dispara `OnThemeChange`. |
| `ApplyTo` | `procedure ApplyTo(ARoot: TComponent);` | Aplica o tema a qualquer formulário, frame ou contêiner específico. |
| `ToggleDarkMode` | `procedure ToggleDarkMode;` | Alterna instantaneamente entre `ftmLight` e `ftmDark`. |
| `SetLightTheme` / `SetDarkTheme` | `procedure SetLightTheme;` / `SetDarkTheme;` | Define diretamente o tema claro ou escuro. |
| `ApplyPreset` | `procedure ApplyPreset(APreset: TFluiThemePreset);` | Carrega um dos 8 presets respeitando o modo Claro/Escuro atual. |
| `ExportToJSON` | `function ExportToJSON: string;` | Serializa modo, preset, arredondamento, fonte e todos os 24 tokens em JSON (`#RRGGBB`). |
| `ImportFromJSON` | `function ImportFromJSON(const AJSON: string): Boolean;` | Importa e aplica um tema JSON em tempo real. |
| `IsDark` | `function IsDark: Boolean;` | Indica se o tema atual é escuro (calcula luminância em `ftmCustom`). |
| `OnThemeChanging` | `procedure(Sender: TObject; NewMode: TFluiThemeMode; var Allow: Boolean)` | Permite validar ou cancelar uma troca de modo antes da aplicação. |
| `OnThemeChange` | `TNotifyEvent` | Disparado após a aplicação do tema. |

---

## 💻 Exemplo de Uso via Código

```pascal
uses
  FluiTheme.Types, FluiTheme4D;

procedure TFormPrincipal.AlternarTemaClick(Sender: TObject);
begin
  // Alterna Modo Escuro/Claro em todo o sistema + Dark Title Bar nativa
  FluiTheme1.Scope := ftsGlobal;
  FluiTheme1.ThemeWindowTitleBar := True;
  FluiTheme1.ToggleDarkMode;
end;

procedure TFormPrincipal.SalvarPreferenciaTema;
var
  LJson: string;
begin
  FluiTheme1.ApplyPreset(ftpViolet);
  LJson := FluiTheme1.ExportToJSON;
  // Salve LJson em arquivo ou banco e restaure com FluiTheme1.ImportFromJSON(LJson)
end;
```

---

## 🖥️ Projeto Demo

O projeto demonstrativo em [`demo/`](demo/) é **100% autônomo** (zero dependências de outros repositórios) e demonstra todo o poder do `TFluiTheme`:

- **Painel lateral (`Configurações | Props`):** Alternância ao vivo entre `ftmLight`, `ftmDark` e `ftmCustom`, os 8 presets de cor, arredondamento, `ThemeWindowTitleBar` (DWM), `ThemeStandardControls`, 6 seletores de tokens customizados e editor interativo de **Exportação / Importação JSON**.
- **Dashboard `IFluiThemeAware` (GDI+ Anti-Aliased):** Cabeçalho temático com botões clicáveis, campos de formulário com anel de foco, switches interativos, badges semânticos, 3 cards de métricas (barra linear, etapas e anel circular), paleta visual de 8 tokens com códigos `#RRGGBB` ao vivo e contador de broadcasts `WM_FLUI_THEME_CHANGED`.

### Compilação via Linha de Comando (Delphi 10.3 Rio)

```bat
call "C:\Program Files (x86)\Embarcadero\Studio\20.0\bin\rsvars.bat"
brcc32 FluiTheme4D.rc
dcc32 -B -Q -N0build -LEbuild -LNbuild FluiTheme4D.dpk
brcc32 demo\DemoTheme.rc
dcc32 -B -Q -Usrc -Edemo\Win32\Debug -N0demo\Win32\Debug demo\DemoTheme.dpr
```

---

## 🛠️ Tecnologias e Requisitos

- **Embarcadero Delphi:** Compatível do Delphi XE ao Delphi 12 Athens (validado em Delphi 10.3 Rio `dcc32 -H+ -W+` com 0 erros, 0 warnings e 0 hints).
- **Framework:** VCL (Visual Component Library).
- **Bibliotecas Requeridas:** `rtl`, `vcl`, `vclimg`, `System.TypInfo`, `System.Rtti`, `System.JSON`, `Winapi.GDIPAPI`, `Winapi.GDIPOBJ` e carregamento dinâmico de `dwmapi.dll` (zero dependências externas).

---

## 📄 Licença

Este projeto é disponibilizado sob a licença **MIT**. Sinta-se livre para usar, estudar, modificar e distribuir em projetos pessoais e comerciais.
