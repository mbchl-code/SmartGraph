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
  SplashForm in 'forms\SplashForm.pas' {SplashForm},
  StartForm in 'forms\StartForm.pas' {StartForm},
  MainForm in 'forms\MainForm.pas' {MainForm},
  MatrixForm in 'forms\MatrixForm.pas' {MatrixWindow},
  AboutForm in 'forms\AboutForm.pas' {AboutWindow},
  ColorPalette in 'forms\ColorPalette.pas',
  GraphTypes in 'core\GraphTypes.pas',
  GraphList in 'core\GraphList.pas',
  GraphAlgorithms in 'core\GraphAlgorithms.pas',
  GraphDraw in 'core\GraphDraw.pas',
  GraphFile in 'core\GraphFile.pas',
  Vcl.Themes,
  Vcl.Styles,
  Winapi.Windows,
  System.SysUtils,
  System.UITypes;

{$R *.res}

var
  Splash : TSplashForm;
  Start  : TStartForm;

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  TStyleManager.TrySetStyle('Windows11 Impressive Light');
  Application.Title := 'SmartGraph';

  { Заставка }
  Splash := TSplashForm.Create(nil);
  Splash.Show;
  Splash.Update;

  Splash.SetProgress(20, 'Инициализация приложения...');
  Application.CreateForm(TMainForm, SMainForm);

  Splash.SetProgress(70, 'Загрузка модулей...');
  Application.CreateForm(TMatrixWindow, MatrixWindow);

  Splash.SetProgress(90, 'Подготовка интерфейса...');
  Application.CreateForm(TAboutWindow, AboutWindow);

  Splash.SetProgress(100, 'Готово');
  Sleep(500);
  FreeAndNil(Splash);

  { Стартовый экран }
  Start := TStartForm.Create(nil);
  try
    if Start.ShowModal = mrOk then
    begin
      SMainForm.Show;
      if Start.Action in [saTemplate, saOpen] then
        SMainForm.LoadFromPath(Start.SelectedPath);
    end else
      Application.Terminate;
  finally
    FreeAndNil(Start);
  end;

  Application.Run;
end.
