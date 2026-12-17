program DemoTheme;

uses
  Vcl.Forms,
  UFormDemo in 'UFormDemo.pas' {FormDemo};

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'FluiTheme4D - Motor de Temas FLUI VCL';
  Application.CreateForm(TFormDemo, FormDemo);
  Application.Run;
end.
