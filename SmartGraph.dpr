program SmartGraph;

{
  SmartGraph.dpr
  Программное средство для решения задач на графах
  с использованием алгоритма Дейкстры.

  Автор: Бочило
  Среда разработки: Embarcadero Delphi
}

uses
  Forms,
  MainForm in 'forms\MainForm.pas' {MainForm},
  MatrixForm in 'forms\MatrixForm.pas' {MatrixWindow},
  AboutForm in 'forms\AboutForm.pas' {AboutWindow},
  GraphTypes in 'core\GraphTypes.pas',
  GraphList in 'core\GraphList.pas',
  GraphAlgorithms in 'core\GraphAlgorithms.pas',
  GraphDraw in 'core\GraphDraw.pas',
  GraphFile in 'core\GraphFile.pas',
  Vcl.Themes,
  Vcl.Styles;

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  TStyleManager.TrySetStyle('Windows11 Impressive Light');
  Application.Title := 'SmartGraph';
  Application.CreateForm(TMainForm, SMainForm);
  Application.CreateForm(TMatrixWindow, MatrixWindow);
  Application.CreateForm(TMainForm, SMainForm);
  Application.CreateForm(TMatrixWindow, MatrixWindow);
  Application.CreateForm(TAboutWindow, AboutWindow);
  Application.Run;
end.
