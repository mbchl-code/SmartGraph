{$CODEPAGE UTF8}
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
  Splash    : TSplashForm;
  Start     : TStartForm;
  CmdFile   : string;
  BigIcon   : HICON;
  SmallIcon : HICON;

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  TStyleManager.TrySetStyle('Windows11 Impressive Light');
  Application.Title := 'SmartGraph';

  { Файл из командной строки (открытие двойным кликом) }
  CmdFile := '';
  if ParamCount > 0 then
  begin
    CmdFile := ChangeFileExt(ParamStr(1), '');
    if not FileExists(CmdFile + '.vert') then
      CmdFile := '';
  end;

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

  if CmdFile <> '' then
  begin
    { Открыть файл напрямую, минуя стартовый экран }
    SMainForm.Show;
    SMainForm.LoadFromPath(CmdFile);
  end else
  begin
    { Стартовый экран }
    Start := TStartForm.Create(nil);
    try
      if Start.ShowModal = mrOk then
      begin
        SMainForm.Show;
        if Start.Action = saOpen then
          SMainForm.LoadFromPath(Start.SelectedPath)
        else if Start.Action = saTemplate then
          SMainForm.LoadTemplate(Start.SelectedPath);
      end else
        Application.Terminate;
    finally
      FreeAndNil(Start);
    end;
  end;

  { Устанавливаем иконку после того как все окна созданы и показаны.
    LoadImage с явными размерами обходит проблему сброса иконки VCL-стилем. }
  BigIcon   := LoadImage(HInstance, 'MAINICON', IMAGE_ICON,
                  GetSystemMetrics(SM_CXICON),   GetSystemMetrics(SM_CYICON),
                  LR_SHARED);
  SmallIcon := LoadImage(HInstance, 'MAINICON', IMAGE_ICON,
                  GetSystemMetrics(SM_CXSMICON), GetSystemMetrics(SM_CYSMICON),
                  LR_SHARED);
  if BigIcon <> 0 then
    SendMessage(SMainForm.Handle, $0080 {WM_SETICON}, 1 {ICON_BIG},   BigIcon);
  if SmallIcon <> 0 then
    SendMessage(SMainForm.Handle, $0080 {WM_SETICON}, 0 {ICON_SMALL}, SmallIcon);

  Application.Run;
end.
