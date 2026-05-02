unit AboutForm;

// "About" dialog: reads and displays the contents of About.txt.

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  StdCtrls, ExtCtrls, GraphFile;

type
  TAboutWindow = class(TForm)
    MemoAbout : TMemo;
    BtnClose  : TButton;
    LblTitle  : TLabel;
    procedure BtnCloseClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  public
    procedure LoadAbout(const AboutFilePath: string);
  end;

var
  AboutWindow: TAboutWindow;

implementation

{$R *.dfm}

procedure TAboutWindow.FormCreate(Sender: TObject);
begin
  MemoAbout.Font.Size := 10;
end;

procedure TAboutWindow.BtnCloseClick(Sender: TObject);
begin
  Close;
end;

procedure TAboutWindow.LoadAbout(const AboutFilePath: string);
begin
  MemoAbout.Text := ReadAboutFile(AboutFilePath);
  ShowModal;
end;

end.
