unit StartForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.ExtCtrls, Vcl.StdCtrls,
  Vcl.Dialogs, IniFiles, GraphTypes, Vcl.Imaging.pngimage;

type
  TStartAction = (saNew, saTemplate, saOpen);

  TStartForm = class(TForm)
    PnlSide      : TPanel;
    PnlSep       : TPanel;
    PnlHome      : TPanel;
      LblNewGraph  : TLabel;
      PbNewGraph   : TPaintBox;
      LblHomeTitle : TLabel;
      LblNoRecent  : TLabel;
      BtnAbout     : TButton;
      LbRecent     : TListBox;
    PnlCreate    : TPanel;
      LblCreateTitle : TLabel;
      PbTemplates    : TPaintBox;
    PnlOpen      : TPanel;
      LblOpenTitle  : TLabel;
      BtnBrowse     : TButton;
      LblOpenSub    : TLabel;
      LbRecentOpen  : TListBox;
    LblClose     : TLabel;
    DlgOpen      : TOpenDialog;

    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure PnlSidePaint(Sender: TObject);
    procedure PnlSideMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure PnlSideMouseLeave(Sender: TObject);
    procedure PnlSideClick(Sender: TObject);
    procedure LbRecentDrawItem(Control: TWinControl; Index: Integer;
      ItemRect: TRect; State: TOwnerDrawState);
    procedure LbRecentDblClick(Sender: TObject);
    procedure LbRecentOpenDblClick(Sender: TObject);
    procedure PbTemplatesPaint(Sender: TObject);
    procedure PbTemplatesMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure PbTemplatesMouseLeave(Sender: TObject);
    procedure PbTemplatesClick(Sender: TObject);
    procedure BtnBrowseClick(Sender: TObject);
    procedure LblCloseClick(Sender: TObject);
    procedure BtnAboutClick(Sender: TObject);
    procedure PbNewGraphPaint(Sender: TObject);
    procedure PbNewGraphClick(Sender: TObject);
    procedure PbNewGraphMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure PbNewGraphMouseLeave(Sender: TObject);

  private
    FActiveSection : Integer; // 0=Home, 1=Create, 2=Open
    FHoverSection  : Integer; // -1 = none
    FHoverCard     : Integer; // -1 = none
    FHoverNew      : Boolean;
    FPbSide        : TPaintBox; // рисуем сайдбар здесь (TPanel.Canvas закрыт)

    FTemplatePaths : array[0..11] of string;
    FLogoPng       : TPngImage;
    FFilePng       : TPngImage;

    procedure SwitchSection(Idx: Integer);
    procedure LoadRecentToListBox(LB: TListBox);
    procedure DrawCard(ACanvas: TCanvas; Idx: Integer; const R: TRect; Hover: Boolean);
    function  CardRect(Idx: Integer): TRect;
    function  CardAt(X, Y: Integer): Integer;
    procedure OpenFilePath(const BaseName: string);

  public
    Action       : TStartAction;
    SelectedPath : string;
  end;

{ Управление недавними файлами (используется и в MainForm) }
procedure AddRecentFile(const BaseName: string);

{ Создание файлов шаблонов при первом запуске }
procedure EnsureTemplatesExist;

implementation

uses AboutForm;

{$R *.dfm}

function PngFitRect(AX, AY, AW, AH, PW, PH: Integer): TRect;
var
  DW, DH: Integer;
begin
  if PW * AH > PH * AW then
  begin
    DW := AW;
    DH := MulDiv(PH, AW, PW);
  end else
  begin
    DH := AH;
    DW := MulDiv(PW, AH, PH);
  end;
  Result.Left   := AX + (AW - DW) div 2;
  Result.Top    := AY + (AH - DH) div 2;
  Result.Right  := Result.Left + DW;
  Result.Bottom := Result.Top  + DH;
end;

{ ===== Константы ===== }
const
  // Сайдбар
  SIDE_BG     = TColor($003A2319); // RGB(25, 35, 58)
  SIDE_ACTIVE = TColor($0078462D); // RGB(45, 70, 120)
  SIDE_HOVER  = TColor($005A3423); // RGB(35, 52, 90)
  SIDE_SEP    = TColor($00553728); // RGB(40, 55, 85)
  SIDE_ACCENT = TColor($00D7781E); // RGB(30, 120, 215)

  // Позиции пунктов навигации в сайдбаре
  NAV_COUNT = 3;
  NAV_Y0    = 162;
  NAV_H     = 46;

  // Карточки шаблонов
  CARD_W    = 140;
  CARD_H    = 130;
  CARD_GAP  = 16;
  CARD_PAD  = 16; // горизонтальный отступ от края PbTemplates
  CARD_TOP  = 16; // вертикальный отступ

  TMPL_COUNT = 12;

  TMPL_NAMES : array[0..TMPL_COUNT - 1] of string =
    (#1055#1091#1089#1090#1086#1081' '#1075#1088#1072#1092,
     #1044#1077#1088#1077#1074#1086,
     #1058#1088#1072#1085#1089#1087#1086#1088#1090#1085#1072#1103' '#1089#1077#1090#1100,
     #1055#1086#1083#1085#1099#1081' K4',
     #1062#1080#1082#1083' C5',
     #1051#1080#1085#1077#1081#1085#1099#1081,
     #1044#1080#1075#1088#1072#1092,
     #1057#1077#1090#1082#1072' 3'#215'3',
     #1047#1074#1077#1079#1076#1072' K1,5',
     #1050#1086#1083#1077#1089#1086' W5',
     #1044#1074#1091#1076#1086#1083#1100#1085#1099#1081,
     #1051#1077#1089#1090#1085#1080#1094#1072);

{ ===== Вспомогательные: недавние файлы ===== }

function IniPath: string;
begin
  Result := ExtractFilePath(Application.ExeName) + 'SmartGraph.ini';
end;

procedure AddRecentFile(const BaseName: string);
var
  Ini  : TIniFile;
  List : TStringList;
  i    : Integer;
begin
  List := TStringList.Create;
  Ini  := TIniFile.Create(IniPath);
  try
    for i := 0 to Ini.ReadInteger('Recent', 'Count', 0) - 1 do
      List.Add(Ini.ReadString('Recent', 'File' + IntToStr(i), ''));
    i := List.IndexOf(BaseName);
    if i >= 0 then List.Delete(i);
    List.Insert(0, BaseName);
    while List.Count > 10 do List.Delete(List.Count - 1);
    Ini.WriteInteger('Recent', 'Count', List.Count);
    for i := 0 to List.Count - 1 do
      Ini.WriteString('Recent', 'File' + IntToStr(i), List[i]);
  finally
    Ini.Free;
    List.Free;
  end;
end;

function GetRecentFiles: TStringList;
var
  Ini : TIniFile;
  i   : Integer;
  P   : string;
begin
  Result := TStringList.Create;
  Ini    := TIniFile.Create(IniPath);
  try
    for i := 0 to Ini.ReadInteger('Recent', 'Count', 0) - 1 do
    begin
      P := Ini.ReadString('Recent', 'File' + IntToStr(i), '');
      if (P <> '') and FileExists(P + '.vert') then
        Result.Add(P);
    end;
  finally
    Ini.Free;
  end;
end;

function FileDateStr(const BaseName: string): string;
var
  FT   : TDateTime;
  Diff : Integer;
begin
  Result := '';
  if FileAge(BaseName + '.vert', FT) then
  begin
    Diff := Trunc(Date - FT);
    if Diff <= 0 then Result := #1057#1077#1075#1086#1076#1085#1103
    else if Diff = 1 then Result := #1042#1095#1077#1088#1072
    else Result := FormatDateTime('dd.mm.yyyy', FT);
  end;
end;

{ ===== Создание шаблонов ===== }

type
  TVertexFile = File of TVertex;
  TEdgeFile   = File of TEdge;

procedure WriteVert(var FV: TVertexFile; Name, X, Y: Integer);
var V: TVertex;
begin
  FillChar(V, SizeOf(V), 0);
  V.Name        := Name;
  V.X           := X;
  V.Y           := Y;
  V.BackColor   := clWhite;
  V.BorderColor := clBlack;
  V.TextColor   := clBlack;
  V.Size        := 22;
  V.BorderSize  := 2;
  Write(FV, V);
end;

procedure WriteEdge(var FE: TEdgeFile; V1, V2, W: Integer; Dir: Boolean = False);
var E: TEdge;
begin
  FillChar(E, SizeOf(E), 0);
  E.Vert1      := V1;
  E.Vert2      := V2;
  E.Weight     := W;
  E.BackColor  := clBlack;
  E.TextColor  := clBlack;
  E.Directed   := Dir;
  Write(FE, E);
end;

procedure MakeTreeTemplate(const Dir: string);
var FV: TVertexFile; FE: TEdgeFile;
begin
  AssignFile(FV, Dir + 'tree.vert'); Rewrite(FV);
  AssignFile(FE, Dir + 'tree.edge'); Rewrite(FE);
  try
    WriteVert(FV, 1, 250,  80);
    WriteVert(FV, 2, 140, 200);
    WriteVert(FV, 3, 360, 200);
    WriteVert(FV, 4,  80, 320);
    WriteVert(FV, 5, 200, 320);
    WriteVert(FV, 6, 360, 320);
    WriteEdge(FE, 1, 2, 5);
    WriteEdge(FE, 1, 3, 8);
    WriteEdge(FE, 2, 4, 3);
    WriteEdge(FE, 2, 5, 6);
    WriteEdge(FE, 3, 6, 4);
  finally
    CloseFile(FV); CloseFile(FE);
  end;
end;

procedure MakeNetworkTemplate(const Dir: string);
var FV: TVertexFile; FE: TEdgeFile;
begin
  AssignFile(FV, Dir + 'network.vert'); Rewrite(FV);
  AssignFile(FE, Dir + 'network.edge'); Rewrite(FE);
  try
    WriteVert(FV, 1, 200, 180);
    WriteVert(FV, 2,  80, 300);
    WriteVert(FV, 3, 320, 100);
    WriteVert(FV, 4,  80, 100);
    WriteVert(FV, 5, 400, 280);
    WriteEdge(FE, 1, 2, 4);
    WriteEdge(FE, 1, 3, 7);
    WriteEdge(FE, 2, 4, 3);
    WriteEdge(FE, 3, 5, 6);
    WriteEdge(FE, 1, 4, 9);
    WriteEdge(FE, 2, 3, 5);
    WriteEdge(FE, 3, 4, 2);
  finally
    CloseFile(FV); CloseFile(FE);
  end;
end;

procedure MakeCompleteTemplate(const Dir: string);
var FV: TVertexFile; FE: TEdgeFile;
begin
  AssignFile(FV, Dir + 'complete.vert'); Rewrite(FV);
  AssignFile(FE, Dir + 'complete.edge'); Rewrite(FE);
  try
    WriteVert(FV, 1, 200,  90);
    WriteVert(FV, 2,  90, 280);
    WriteVert(FV, 3, 310, 280);
    WriteVert(FV, 4, 200, 200);
    WriteEdge(FE, 1, 2, 6);
    WriteEdge(FE, 1, 3, 4);
    WriteEdge(FE, 1, 4, 2);
    WriteEdge(FE, 2, 3, 5);
    WriteEdge(FE, 2, 4, 3);
    WriteEdge(FE, 3, 4, 7);
  finally
    CloseFile(FV); CloseFile(FE);
  end;
end;

procedure MakeCycleTemplate(const Dir: string);
var FV: TVertexFile; FE: TEdgeFile;
begin
  AssignFile(FV, Dir + 'cycle.vert'); Rewrite(FV);
  AssignFile(FE, Dir + 'cycle.edge'); Rewrite(FE);
  try
    WriteVert(FV, 1, 250,  50);
    WriteVert(FV, 2, 393, 154);
    WriteVert(FV, 3, 338, 321);
    WriteVert(FV, 4, 162, 321);
    WriteVert(FV, 5, 107, 154);
    WriteEdge(FE, 1, 2, 5);
    WriteEdge(FE, 2, 3, 7);
    WriteEdge(FE, 3, 4, 4);
    WriteEdge(FE, 4, 5, 6);
    WriteEdge(FE, 5, 1, 3);
  finally
    CloseFile(FV); CloseFile(FE);
  end;
end;

procedure MakePathTemplate(const Dir: string);
var FV: TVertexFile; FE: TEdgeFile;
begin
  AssignFile(FV, Dir + 'path.vert'); Rewrite(FV);
  AssignFile(FE, Dir + 'path.edge'); Rewrite(FE);
  try
    WriteVert(FV, 1,  80, 200);
    WriteVert(FV, 2, 180, 200);
    WriteVert(FV, 3, 280, 200);
    WriteVert(FV, 4, 380, 200);
    WriteVert(FV, 5, 480, 200);
    WriteEdge(FE, 1, 2, 4);
    WriteEdge(FE, 2, 3, 7);
    WriteEdge(FE, 3, 4, 3);
    WriteEdge(FE, 4, 5, 5);
  finally
    CloseFile(FV); CloseFile(FE);
  end;
end;

procedure MakeDirectedTemplate(const Dir: string);
var FV: TVertexFile; FE: TEdgeFile;
begin
  AssignFile(FV, Dir + 'directed.vert'); Rewrite(FV);
  AssignFile(FE, Dir + 'directed.edge'); Rewrite(FE);
  try
    WriteVert(FV, 1, 100, 150);
    WriteVert(FV, 2, 300,  80);
    WriteVert(FV, 3, 460, 200);
    WriteVert(FV, 4, 300, 320);
    WriteVert(FV, 5, 100, 320);
    WriteEdge(FE, 1, 2, 5, True);
    WriteEdge(FE, 2, 3, 4, True);
    WriteEdge(FE, 3, 4, 6, True);
    WriteEdge(FE, 4, 5, 7, True);
    WriteEdge(FE, 5, 1, 3, True);
    WriteEdge(FE, 1, 3, 8, True);
    WriteEdge(FE, 2, 4, 2, True);
  finally
    CloseFile(FV); CloseFile(FE);
  end;
end;

procedure MakeGridTemplate(const Dir: string);
var FV: TVertexFile; FE: TEdgeFile;
begin
  AssignFile(FV, Dir + 'grid.vert'); Rewrite(FV);
  AssignFile(FE, Dir + 'grid.edge'); Rewrite(FE);
  try
    WriteVert(FV, 1, 130, 130);
    WriteVert(FV, 2, 280, 130);
    WriteVert(FV, 3, 430, 130);
    WriteVert(FV, 4, 130, 280);
    WriteVert(FV, 5, 280, 280);
    WriteVert(FV, 6, 430, 280);
    WriteVert(FV, 7, 130, 430);
    WriteVert(FV, 8, 280, 430);
    WriteVert(FV, 9, 430, 430);
    WriteEdge(FE, 1, 2, 3);  WriteEdge(FE, 2, 3, 5);
    WriteEdge(FE, 4, 5, 4);  WriteEdge(FE, 5, 6, 6);
    WriteEdge(FE, 7, 8, 2);  WriteEdge(FE, 8, 9, 7);
    WriteEdge(FE, 1, 4, 6);  WriteEdge(FE, 4, 7, 5);
    WriteEdge(FE, 2, 5, 4);  WriteEdge(FE, 5, 8, 7);
    WriteEdge(FE, 3, 6, 3);  WriteEdge(FE, 6, 9, 2);
  finally
    CloseFile(FV); CloseFile(FE);
  end;
end;

procedure MakeStarTemplate(const Dir: string);
var FV: TVertexFile; FE: TEdgeFile;
begin
  AssignFile(FV, Dir + 'star.vert'); Rewrite(FV);
  AssignFile(FE, Dir + 'star.edge'); Rewrite(FE);
  try
    WriteVert(FV, 1, 280, 230);
    WriteVert(FV, 2, 280,  80);
    WriteVert(FV, 3, 423, 184);
    WriteVert(FV, 4, 368, 351);
    WriteVert(FV, 5, 192, 351);
    WriteVert(FV, 6, 137, 184);
    WriteEdge(FE, 1, 2, 4);
    WriteEdge(FE, 1, 3, 7);
    WriteEdge(FE, 1, 4, 5);
    WriteEdge(FE, 1, 5, 6);
    WriteEdge(FE, 1, 6, 3);
  finally
    CloseFile(FV); CloseFile(FE);
  end;
end;

procedure MakeWheelTemplate(const Dir: string);
var FV: TVertexFile; FE: TEdgeFile;
begin
  AssignFile(FV, Dir + 'wheel.vert'); Rewrite(FV);
  AssignFile(FE, Dir + 'wheel.edge'); Rewrite(FE);
  try
    WriteVert(FV, 1, 280, 230);
    WriteVert(FV, 2, 280,  80);
    WriteVert(FV, 3, 423, 184);
    WriteVert(FV, 4, 368, 351);
    WriteVert(FV, 5, 192, 351);
    WriteVert(FV, 6, 137, 184);
    WriteEdge(FE, 2, 3, 5);
    WriteEdge(FE, 3, 4, 4);
    WriteEdge(FE, 4, 5, 7);
    WriteEdge(FE, 5, 6, 3);
    WriteEdge(FE, 6, 2, 6);
    WriteEdge(FE, 1, 2, 4);
    WriteEdge(FE, 1, 3, 6);
    WriteEdge(FE, 1, 4, 3);
    WriteEdge(FE, 1, 5, 5);
    WriteEdge(FE, 1, 6, 7);
  finally
    CloseFile(FV); CloseFile(FE);
  end;
end;

procedure MakeBipartiteTemplate(const Dir: string);
var FV: TVertexFile; FE: TEdgeFile;
begin
  AssignFile(FV, Dir + 'bipartite.vert'); Rewrite(FV);
  AssignFile(FE, Dir + 'bipartite.edge'); Rewrite(FE);
  try
    WriteVert(FV, 1, 130, 150);
    WriteVert(FV, 2, 130, 300);
    WriteVert(FV, 3, 370, 100);
    WriteVert(FV, 4, 370, 225);
    WriteVert(FV, 5, 370, 350);
    WriteEdge(FE, 1, 3, 4);
    WriteEdge(FE, 1, 4, 7);
    WriteEdge(FE, 1, 5, 3);
    WriteEdge(FE, 2, 3, 6);
    WriteEdge(FE, 2, 4, 5);
    WriteEdge(FE, 2, 5, 2);
  finally
    CloseFile(FV); CloseFile(FE);
  end;
end;

procedure MakeLadderTemplate(const Dir: string);
var FV: TVertexFile; FE: TEdgeFile;
begin
  AssignFile(FV, Dir + 'ladder.vert'); Rewrite(FV);
  AssignFile(FE, Dir + 'ladder.edge'); Rewrite(FE);
  try
    WriteVert(FV, 1, 100, 150);
    WriteVert(FV, 2, 220, 150);
    WriteVert(FV, 3, 340, 150);
    WriteVert(FV, 4, 460, 150);
    WriteVert(FV, 5, 100, 310);
    WriteVert(FV, 6, 220, 310);
    WriteVert(FV, 7, 340, 310);
    WriteVert(FV, 8, 460, 310);
    WriteEdge(FE, 1, 2, 3);  WriteEdge(FE, 2, 3, 5);  WriteEdge(FE, 3, 4, 4);
    WriteEdge(FE, 5, 6, 6);  WriteEdge(FE, 6, 7, 3);  WriteEdge(FE, 7, 8, 5);
    WriteEdge(FE, 1, 5, 7);  WriteEdge(FE, 2, 6, 4);
    WriteEdge(FE, 3, 7, 6);  WriteEdge(FE, 4, 8, 2);
  finally
    CloseFile(FV); CloseFile(FE);
  end;
end;

procedure EnsureTemplatesExist;
var
  Dir: string;
begin
  Dir := ExtractFilePath(Application.ExeName) + 'Templates\';
  if not DirectoryExists(Dir) then CreateDir(Dir);
  if not FileExists(Dir + 'tree.vert')     then MakeTreeTemplate(Dir);
  if not FileExists(Dir + 'network.vert')  then MakeNetworkTemplate(Dir);
  if not FileExists(Dir + 'complete.vert') then MakeCompleteTemplate(Dir);
  if not FileExists(Dir + 'cycle.vert')    then MakeCycleTemplate(Dir);
  if not FileExists(Dir + 'path.vert')     then MakePathTemplate(Dir);
  if not FileExists(Dir + 'directed.vert') then MakeDirectedTemplate(Dir);
  if not FileExists(Dir + 'grid.vert')      then MakeGridTemplate(Dir);
  if not FileExists(Dir + 'star.vert')      then MakeStarTemplate(Dir);
  if not FileExists(Dir + 'wheel.vert')     then MakeWheelTemplate(Dir);
  if not FileExists(Dir + 'bipartite.vert') then MakeBipartiteTemplate(Dir);
  if not FileExists(Dir + 'ladder.vert')    then MakeLadderTemplate(Dir);
end;

{ ===== TStartForm ===== }

procedure TStartForm.FormCreate(Sender: TObject);
var
  ExeDir : string;
  Recent : TStringList;
begin
  EnsureTemplatesExist;

  FActiveSection := 0;
  FHoverSection  := -1;
  FHoverCard     := -1;
  Action         := saNew;
  SelectedPath   := '';

  ExeDir := ExtractFilePath(Application.ExeName);
  FTemplatePaths[0] := '';
  FTemplatePaths[1] := ExeDir + 'Templates\tree';
  FTemplatePaths[2] := ExeDir + 'Templates\network';
  FTemplatePaths[3] := ExeDir + 'Templates\complete';
  FTemplatePaths[4] := ExeDir + 'Templates\cycle';
  FTemplatePaths[5] := ExeDir + 'Templates\path';
  FTemplatePaths[6] := ExeDir + 'Templates\directed';
  FTemplatePaths[7]  := ExeDir + 'Templates\grid';
  FTemplatePaths[8]  := ExeDir + 'Templates\star';
  FTemplatePaths[9]  := ExeDir + 'Templates\wheel';
  FTemplatePaths[10] := ExeDir + 'Templates\bipartite';
  FTemplatePaths[11] := ExeDir + 'Templates\ladder';

  // Двойная буферизация — устраняет мерцание при перерисовке
  PnlSide.DoubleBuffered   := True;
  PnlCreate.DoubleBuffered := True;

  // Сайдбар: TPanel.Canvas защищён, поэтому рисуем через TPaintBox поверх панели
  PnlSide.Color := SIDE_BG;
  PnlSep.Color  := SIDE_SEP;
  FPbSide := TPaintBox.Create(Self);
  FPbSide.Parent       := PnlSide;
  FPbSide.SetBounds(0, 0, PnlSide.Width, PnlSide.Height);
  FPbSide.Anchors      := [akLeft, akTop, akRight, akBottom];
  FPbSide.OnPaint      := PnlSidePaint;
  FPbSide.OnMouseMove  := PnlSideMouseMove;
  FPbSide.OnMouseLeave := PnlSideMouseLeave;
  FPbSide.OnClick      := PnlSideClick;

  // Кнопка закрытия — Caption и шрифт заданы в DFM (Segoe MDL2 Assets ChromeClose)

  // Недавние файлы
  Recent := GetRecentFiles;
  try
    LoadRecentToListBox(LbRecent);
    LoadRecentToListBox(LbRecentOpen);
    LblNoRecent.Visible := (Recent.Count = 0);
  finally
    Recent.Free;
  end;

  FLogoPng := TPngImage.Create;
  try
    FLogoPng.LoadFromFile(ExtractFilePath(Application.ExeName) + 'SmartGraph_Pict.png');
  except
    FreeAndNil(FLogoPng);
  end;

  FFilePng := TPngImage.Create;
  try
    FFilePng.LoadFromFile(ExtractFilePath(Application.ExeName) + 'SmartGraph_FilePict.png');
  except
    FreeAndNil(FFilePng);
  end;
end;

procedure TStartForm.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FLogoPng);
  FreeAndNil(FFilePng);
end;

procedure TStartForm.FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if Key = VK_ESCAPE then ModalResult := mrCancel;
end;

procedure TStartForm.LblCloseClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

{ ===== Переключение разделов ===== }

procedure TStartForm.SwitchSection(Idx: Integer);
begin
  FActiveSection := Idx;
  PnlHome.Visible   := (Idx = 0);
  PnlCreate.Visible := (Idx = 1);
  PnlOpen.Visible   := (Idx = 2);
  FPbSide.Invalidate;
end;

{ ===== Сайдбар: отрисовка ===== }

procedure TStartForm.PnlSidePaint(Sender: TObject);
const
  LABELS : array[0..NAV_COUNT - 1] of string =
    (#1043#1083#1072#1074#1085#1072#1103, #1057#1086#1079#1076#1072#1090#1100, #1054#1090#1082#1088#1099#1090#1100);
var
  Bmp : TBitmap;
  C   : TCanvas;
  i   : Integer;
  Y   : Integer;
  TW  : Integer;
begin
  Bmp := TBitmap.Create;
  try
  Bmp.SetSize(FPbSide.Width, FPbSide.Height);
  C := Bmp.Canvas;
  C.Brush.Style := bsSolid;

  // Фон
  C.Brush.Color := SIDE_BG;
  C.Pen.Style   := psClear;
  C.FillRect(Rect(0, 0, FPbSide.Width, FPbSide.Height));

  // Логотип
  if Assigned(FLogoPng) and (FLogoPng.Width > 0) then
    FLogoPng.Draw(C,
      PngFitRect((FPbSide.Width - 56) div 2, 22, 56, 56,
                 FLogoPng.Width, FLogoPng.Height));

  // Название
  C.Brush.Style := bsClear;
  C.Font.Name   := 'Segoe UI';
  C.Font.Size   := 14;
  C.Font.Style  := [fsBold];
  C.Font.Color  := clWhite;
  TW := C.TextWidth('SmartGraph');
  C.TextOut((FPbSide.Width - TW) div 2, 88, 'SmartGraph');

  // Разделитель
  C.Pen.Style := psSolid;
  C.Pen.Color := SIDE_SEP;
  C.Pen.Width := 1;
  C.MoveTo(16, 148);
  C.LineTo(FPbSide.Width - 16, 148);

  // Пункты навигации
  for i := 0 to NAV_COUNT - 1 do
  begin
    Y := NAV_Y0 + i * NAV_H;

    // Фон пункта
    if i = FActiveSection then
      C.Brush.Color := SIDE_ACTIVE
    else if i = FHoverSection then
      C.Brush.Color := SIDE_HOVER
    else
      C.Brush.Color := SIDE_BG;

    C.Pen.Style := psClear;
    C.FillRect(Rect(0, Y, FPbSide.Width, Y + NAV_H));

    // Полоска-индикатор активного пункта
    if i = FActiveSection then
    begin
      C.Brush.Color := SIDE_ACCENT;
      C.FillRect(Rect(0, Y, 4, Y + NAV_H));
    end;

    // Текст
    C.Brush.Style := bsClear;
    C.Font.Size   := 11;
    C.Font.Style  := [];
    C.Font.Color  := clWhite;
    C.TextOut(20, Y + (NAV_H - C.TextHeight('A')) div 2, LABELS[i]);
  end;

  C.Pen.Style := psSolid;
  FPbSide.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TStartForm.PnlSideMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  i, NewHover: Integer;
begin
  NewHover := -1;
  for i := 0 to NAV_COUNT - 1 do
    if (Y >= NAV_Y0 + i * NAV_H) and (Y < NAV_Y0 + (i + 1) * NAV_H) then
      NewHover := i;
  if NewHover <> FHoverSection then
  begin
    FHoverSection := NewHover;
    FPbSide.Invalidate;
  end;
end;

procedure TStartForm.PnlSideMouseLeave(Sender: TObject);
begin
  if FHoverSection <> -1 then
  begin
    FHoverSection := -1;
    FPbSide.Invalidate;
  end;
end;

procedure TStartForm.PnlSideClick(Sender: TObject);
begin
  if FHoverSection >= 0 then
    SwitchSection(FHoverSection);
end;

{ ===== Список недавних файлов ===== }

procedure TStartForm.LoadRecentToListBox(LB: TListBox);
var
  Recent : TStringList;
  i      : Integer;
begin
  Recent := GetRecentFiles;
  try
    LB.Items.Clear;
    for i := 0 to Recent.Count - 1 do
      LB.Items.Add(Recent[i]);
  finally
    Recent.Free;
  end;
end;

procedure TStartForm.LbRecentDrawItem(Control: TWinControl; Index: Integer;
  ItemRect: TRect; State: TOwnerDrawState);
var
  LB      : TListBox;
  C       : TCanvas;
  Path    : string;
  Name    : string;
  DateStr : string;
  TxtR    : TRect;
begin
  LB   := TListBox(Control);
  C    := LB.Canvas;
  Path := LB.Items[Index];
  Name := ExtractFileName(Path);

  // Фон
  if odSelected in State then
    C.Brush.Color := RGB(229, 241, 255)
  else
    C.Brush.Color := clWhite;
  C.FillRect(ItemRect);

  // Иконка файла
  if Assigned(FFilePng) and (FFilePng.Width > 0) then
    FFilePng.Draw(C,
      PngFitRect(ItemRect.Left + 4, ItemRect.Top + 8, 32, 40,
                 FFilePng.Width, FFilePng.Height));

  // Имя файла (жирный)
  TxtR := Rect(ItemRect.Left + 48, ItemRect.Top + 8, ItemRect.Right - 100, ItemRect.Top + 28);
  C.Font.Name  := 'Segoe UI';
  C.Font.Size  := 11;
  C.Font.Style := [fsBold];
  C.Font.Color := RGB(26, 26, 26);
  C.TextRect(TxtR, Name, [tfEndEllipsis, tfSingleLine, tfVerticalCenter]);

  // Путь серым
  TxtR := Rect(ItemRect.Left + 48, ItemRect.Top + 28, ItemRect.Right - 100, ItemRect.Top + 50);
  C.Font.Size  := 9;
  C.Font.Style := [];
  C.Font.Color := clGray;
  C.TextRect(TxtR, Path, [tfEndEllipsis, tfSingleLine, tfVerticalCenter]);

  // Дата справа
  DateStr := FileDateStr(Path);
  TxtR    := Rect(ItemRect.Right - 96, ItemRect.Top + 8, ItemRect.Right - 4, ItemRect.Top + 50);
  C.Font.Color := clGray;
  C.TextRect(TxtR, DateStr, [tfRight, tfSingleLine, tfVerticalCenter]);

  // Разделитель
  C.Pen.Color := RGB(240, 240, 240);
  C.Pen.Width := 1;
  C.MoveTo(ItemRect.Left, ItemRect.Bottom - 1);
  C.LineTo(ItemRect.Right, ItemRect.Bottom - 1);
end;

procedure TStartForm.OpenFilePath(const BaseName: string);
begin
  Action       := saOpen;
  SelectedPath := BaseName;
  ModalResult  := mrOk;
end;

procedure TStartForm.LbRecentDblClick(Sender: TObject);
begin
  if LbRecent.ItemIndex >= 0 then
    OpenFilePath(LbRecent.Items[LbRecent.ItemIndex]);
end;

procedure TStartForm.LbRecentOpenDblClick(Sender: TObject);
begin
  if LbRecentOpen.ItemIndex >= 0 then
    OpenFilePath(LbRecentOpen.Items[LbRecentOpen.ItemIndex]);
end;

procedure TStartForm.BtnBrowseClick(Sender: TObject);
begin
  if DlgOpen.Execute then
    OpenFilePath(ChangeFileExt(DlgOpen.FileName, ''));
end;

{ ===== Карточки шаблонов ===== }

function TStartForm.CardRect(Idx: Integer): TRect;
var
  Col, Row: Integer;
begin
  Col := Idx mod 4;
  Row := Idx div 4;
  Result := Rect(
    CARD_PAD + Col * (CARD_W + CARD_GAP),
    CARD_TOP + Row * (CARD_H + CARD_GAP),
    CARD_PAD + Col * (CARD_W + CARD_GAP) + CARD_W,
    CARD_TOP + Row * (CARD_H + CARD_GAP) + CARD_H
  );
end;

function TStartForm.CardAt(X, Y: Integer): Integer;
var
  i : Integer;
  R : TRect;
begin
  Result := -1;
  for i := 0 to TMPL_COUNT - 1 do
  begin
    R := CardRect(i);
    if (X >= R.Left) and (X <= R.Right) and
       (Y >= R.Top)  and (Y <= R.Bottom) then
    begin
      Result := i;
      Exit;
    end;
  end;
end;

procedure DrawMiniArrow(C: TCanvas; X1, Y1, X2, Y2, OX, OY: Integer);
const
  AL = 6;
var
  dx, dy, Len: Double;
begin
  C.MoveTo(OX + X1, OY + Y1);
  C.LineTo(OX + X2, OY + Y2);
  dx := X2 - X1; dy := Y2 - Y1;
  Len := Sqrt(dx * dx + dy * dy);
  if Len < 1 then Exit;
  dx := dx / Len; dy := dy / Len;
  C.MoveTo(OX + X2, OY + Y2);
  C.LineTo(Round(OX + X2 - AL * dx + AL * 0.5 * (-dy)),
           Round(OY + Y2 - AL * dy + AL * 0.5 * dx));
  C.MoveTo(OX + X2, OY + Y2);
  C.LineTo(Round(OX + X2 - AL * dx - AL * 0.5 * (-dy)),
           Round(OY + Y2 - AL * dy - AL * 0.5 * dx));
end;

procedure DrawMiniEdge(C: TCanvas; X1, Y1, X2, Y2, OX, OY: Integer);
begin
  C.Pen.Style := psSolid;
  C.MoveTo(OX + X1, OY + Y1);
  C.LineTo(OX + X2, OY + Y2);
end;

procedure DrawMiniNode(C: TCanvas; X, Y, R, OX, OY: Integer);
begin
  C.Ellipse(OX + X - R, OY + Y - R, OX + X + R, OY + Y + R);
end;

procedure TStartForm.DrawCard(ACanvas: TCanvas; Idx: Integer; const R: TRect; Hover: Boolean);
const
  NODE_R = 6;
var
  BorderColor, FillColor: TColor;
  PrevW                  : Integer;
  NX, NY                 : TRect; // text area below preview
  OX, OY                 : Integer; // preview origin
  NameTxt                : string;
begin
  // Фон карточки
  if Hover then
  begin
    FillColor   := TColor(RGB(232, 240, 254));
    BorderColor := SIDE_ACCENT;
  end else
  begin
    FillColor   := clWhite;
    BorderColor := TColor(RGB(218, 220, 224));
  end;

  ACanvas.Brush.Color := FillColor;
  ACanvas.Brush.Style := bsSolid;
  ACanvas.Pen.Color   := BorderColor;
  ACanvas.Pen.Width   := 1;
  ACanvas.Pen.Style   := psSolid;
  ACanvas.Rectangle(R.Left, R.Top, R.Right, R.Bottom);

  // Область превью: R + внутренний отступ 10px, высота 95px
  OX := R.Left + 10;
  OY := R.Top  + 10;
  // доступный размер превью: (CARD_W-20) × 85

  ACanvas.Pen.Color   := TColor(RGB(80, 80, 80));
  ACanvas.Pen.Width   := 1;
  ACanvas.Brush.Color := TColor(RGB(30, 120, 215));
  ACanvas.Brush.Style := bsSolid;

  PrevW := CARD_W - 20; // 120

  case Idx of
    0: // Пустой — просто пунктирный прямоугольник
    begin
      ACanvas.Pen.Style   := psDot;
      ACanvas.Pen.Color   := TColor(RGB(180, 190, 210));
      ACanvas.Brush.Style := bsClear;
      ACanvas.Rectangle(OX + 20, OY + 15, OX + PrevW - 20, OY + 65);
      ACanvas.Pen.Style := psSolid;
      ACanvas.Font.Size  := 18;
      ACanvas.Font.Color := TColor(RGB(180, 190, 210));
      ACanvas.Font.Style := [];
      ACanvas.Brush.Style := bsClear;
      ACanvas.TextOut(OX + PrevW div 2 - 6, OY + 28, '+');
    end;

    1: // Дерево
    begin
      // Рёбра
      ACanvas.Pen.Width := 1;
      DrawMiniEdge(ACanvas, 60,  5, 30, 36,   OX, OY);
      DrawMiniEdge(ACanvas, 60,  5, 90, 36,   OX, OY);
      DrawMiniEdge(ACanvas, 30, 36, 14, 68,   OX, OY);
      DrawMiniEdge(ACanvas, 30, 36, 46, 68,   OX, OY);
      DrawMiniEdge(ACanvas, 90, 36, 90, 68,   OX, OY);
      // Узлы
      DrawMiniNode(ACanvas, 60,  5, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 30, 36, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 90, 36, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 14, 68, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 46, 68, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 90, 68, NODE_R, OX, OY);
    end;

    2: // Транспортная сеть
    begin
      ACanvas.Pen.Width := 1;
      DrawMiniEdge(ACanvas, 60, 40, 20, 68,   OX, OY);
      DrawMiniEdge(ACanvas, 60, 40, 90, 16,   OX, OY);
      DrawMiniEdge(ACanvas, 20, 68, 16, 16,   OX, OY);
      DrawMiniEdge(ACanvas, 90, 16,106, 68,   OX, OY);
      DrawMiniEdge(ACanvas, 60, 40, 16, 16,   OX, OY);
      DrawMiniEdge(ACanvas, 20, 68, 90, 16,   OX, OY);
      DrawMiniEdge(ACanvas, 90, 16, 16, 16,   OX, OY);
      DrawMiniNode(ACanvas, 60, 40, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 20, 68, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 90, 16, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 16, 16, NODE_R, OX, OY);
      DrawMiniNode(ACanvas,106, 68, NODE_R, OX, OY);
    end;

    3: // Полный K4
    begin
      ACanvas.Pen.Width := 1;
      // Все 6 рёбер K4
      DrawMiniEdge(ACanvas, 60,  8, 16, 76,   OX, OY);
      DrawMiniEdge(ACanvas, 60,  8,104, 76,   OX, OY);
      DrawMiniEdge(ACanvas, 60,  8, 60, 50,   OX, OY);
      DrawMiniEdge(ACanvas, 16, 76,104, 76,   OX, OY);
      DrawMiniEdge(ACanvas, 16, 76, 60, 50,   OX, OY);
      DrawMiniEdge(ACanvas,104, 76, 60, 50,   OX, OY);
      DrawMiniNode(ACanvas, 60,  8, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 16, 76, NODE_R, OX, OY);
      DrawMiniNode(ACanvas,104, 76, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 60, 50, NODE_R, OX, OY);
    end;

    4: // Цикл C5
    begin
      ACanvas.Pen.Width := 1;
      DrawMiniEdge(ACanvas, 60,  8, 89, 29,   OX, OY);
      DrawMiniEdge(ACanvas, 89, 29, 78, 62,   OX, OY);
      DrawMiniEdge(ACanvas, 78, 62, 42, 62,   OX, OY);
      DrawMiniEdge(ACanvas, 42, 62, 32, 29,   OX, OY);
      DrawMiniEdge(ACanvas, 32, 29, 60,  8,   OX, OY);
      DrawMiniNode(ACanvas, 60,  8, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 89, 29, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 78, 62, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 42, 62, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 32, 29, NODE_R, OX, OY);
    end;

    5: // Линейный граф
    begin
      ACanvas.Pen.Width := 1;
      DrawMiniEdge(ACanvas,  12, 40,  36, 40,   OX, OY);
      DrawMiniEdge(ACanvas,  36, 40,  60, 40,   OX, OY);
      DrawMiniEdge(ACanvas,  60, 40,  84, 40,   OX, OY);
      DrawMiniEdge(ACanvas,  84, 40, 108, 40,   OX, OY);
      DrawMiniNode(ACanvas,  12, 40, NODE_R, OX, OY);
      DrawMiniNode(ACanvas,  36, 40, NODE_R, OX, OY);
      DrawMiniNode(ACanvas,  60, 40, NODE_R, OX, OY);
      DrawMiniNode(ACanvas,  84, 40, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 108, 40, NODE_R, OX, OY);
    end;

    6: // Диграф
    begin
      ACanvas.Pen.Width := 1;
      DrawMiniArrow(ACanvas,  60, 10, 100, 42,   OX, OY);
      DrawMiniArrow(ACanvas, 100, 42,  60, 74,   OX, OY);
      DrawMiniArrow(ACanvas,  60, 74,  20, 42,   OX, OY);
      DrawMiniArrow(ACanvas,  20, 42,  60, 10,   OX, OY);
      DrawMiniArrow(ACanvas, 100, 42,  20, 42,   OX, OY);
      DrawMiniNode(ACanvas,  60, 10, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 100, 42, NODE_R, OX, OY);
      DrawMiniNode(ACanvas,  60, 74, NODE_R, OX, OY);
      DrawMiniNode(ACanvas,  20, 42, NODE_R, OX, OY);
    end;

    7: // Сетка 3x3
    begin
      ACanvas.Pen.Width := 1;
      DrawMiniEdge(ACanvas, 15, 12, 50, 12,   OX, OY);
      DrawMiniEdge(ACanvas, 50, 12, 85, 12,   OX, OY);
      DrawMiniEdge(ACanvas, 15, 40, 50, 40,   OX, OY);
      DrawMiniEdge(ACanvas, 50, 40, 85, 40,   OX, OY);
      DrawMiniEdge(ACanvas, 15, 68, 50, 68,   OX, OY);
      DrawMiniEdge(ACanvas, 50, 68, 85, 68,   OX, OY);
      DrawMiniEdge(ACanvas, 15, 12, 15, 40,   OX, OY);
      DrawMiniEdge(ACanvas, 15, 40, 15, 68,   OX, OY);
      DrawMiniEdge(ACanvas, 50, 12, 50, 40,   OX, OY);
      DrawMiniEdge(ACanvas, 50, 40, 50, 68,   OX, OY);
      DrawMiniEdge(ACanvas, 85, 12, 85, 40,   OX, OY);
      DrawMiniEdge(ACanvas, 85, 40, 85, 68,   OX, OY);
      DrawMiniNode(ACanvas, 15, 12, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 50, 12, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 85, 12, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 15, 40, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 50, 40, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 85, 40, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 15, 68, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 50, 68, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 85, 68, NODE_R, OX, OY);
    end;

    8: // Звезда K1,5
    begin
      ACanvas.Pen.Width := 1;
      DrawMiniEdge(ACanvas, 60, 40, 60,  8,   OX, OY);
      DrawMiniEdge(ACanvas, 60, 40, 90, 30,   OX, OY);
      DrawMiniEdge(ACanvas, 60, 40, 79, 66,   OX, OY);
      DrawMiniEdge(ACanvas, 60, 40, 41, 66,   OX, OY);
      DrawMiniEdge(ACanvas, 60, 40, 30, 30,   OX, OY);
      DrawMiniNode(ACanvas, 60, 40, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 60,  8, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 90, 30, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 79, 66, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 41, 66, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 30, 30, NODE_R, OX, OY);
    end;

    9: // Колесо W5
    begin
      ACanvas.Pen.Width := 1;
      DrawMiniEdge(ACanvas, 60,  8, 90, 30,   OX, OY);
      DrawMiniEdge(ACanvas, 90, 30, 79, 66,   OX, OY);
      DrawMiniEdge(ACanvas, 79, 66, 41, 66,   OX, OY);
      DrawMiniEdge(ACanvas, 41, 66, 30, 30,   OX, OY);
      DrawMiniEdge(ACanvas, 30, 30, 60,  8,   OX, OY);
      DrawMiniEdge(ACanvas, 60, 40, 60,  8,   OX, OY);
      DrawMiniEdge(ACanvas, 60, 40, 90, 30,   OX, OY);
      DrawMiniEdge(ACanvas, 60, 40, 79, 66,   OX, OY);
      DrawMiniEdge(ACanvas, 60, 40, 41, 66,   OX, OY);
      DrawMiniEdge(ACanvas, 60, 40, 30, 30,   OX, OY);
      DrawMiniNode(ACanvas, 60, 40, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 60,  8, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 90, 30, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 79, 66, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 41, 66, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 30, 30, NODE_R, OX, OY);
    end;

    10: // Двудольный K2,3
    begin
      ACanvas.Pen.Width := 1;
      DrawMiniEdge(ACanvas, 25, 26, 95, 10,   OX, OY);
      DrawMiniEdge(ACanvas, 25, 26, 95, 40,   OX, OY);
      DrawMiniEdge(ACanvas, 25, 26, 95, 70,   OX, OY);
      DrawMiniEdge(ACanvas, 25, 60, 95, 10,   OX, OY);
      DrawMiniEdge(ACanvas, 25, 60, 95, 40,   OX, OY);
      DrawMiniEdge(ACanvas, 25, 60, 95, 70,   OX, OY);
      DrawMiniNode(ACanvas, 25, 26, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 25, 60, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 95, 10, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 95, 40, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 95, 70, NODE_R, OX, OY);
    end;

    11: // Лестница
    begin
      ACanvas.Pen.Width := 1;
      DrawMiniEdge(ACanvas, 12, 22, 42, 22,   OX, OY);
      DrawMiniEdge(ACanvas, 42, 22, 72, 22,   OX, OY);
      DrawMiniEdge(ACanvas, 72, 22,102, 22,   OX, OY);
      DrawMiniEdge(ACanvas, 12, 58, 42, 58,   OX, OY);
      DrawMiniEdge(ACanvas, 42, 58, 72, 58,   OX, OY);
      DrawMiniEdge(ACanvas, 72, 58,102, 58,   OX, OY);
      DrawMiniEdge(ACanvas, 12, 22, 12, 58,   OX, OY);
      DrawMiniEdge(ACanvas, 42, 22, 42, 58,   OX, OY);
      DrawMiniEdge(ACanvas, 72, 22, 72, 58,   OX, OY);
      DrawMiniEdge(ACanvas,102, 22,102, 58,   OX, OY);
      DrawMiniNode(ACanvas,  12, 22, NODE_R, OX, OY);
      DrawMiniNode(ACanvas,  42, 22, NODE_R, OX, OY);
      DrawMiniNode(ACanvas,  72, 22, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 102, 22, NODE_R, OX, OY);
      DrawMiniNode(ACanvas,  12, 58, NODE_R, OX, OY);
      DrawMiniNode(ACanvas,  42, 58, NODE_R, OX, OY);
      DrawMiniNode(ACanvas,  72, 58, NODE_R, OX, OY);
      DrawMiniNode(ACanvas, 102, 58, NODE_R, OX, OY);
    end;
  end;

  // Название карточки снизу
  NameTxt := TMPL_NAMES[Idx];
  NX := Rect(R.Left + 2, R.Bottom - 27, R.Right - 2, R.Bottom - 4);
  ACanvas.Font.Name  := 'Segoe UI';
  ACanvas.Font.Size  := 9;
  ACanvas.Font.Style := [];
  ACanvas.Font.Color := RGB(50, 60, 80);
  ACanvas.Brush.Style := bsClear;
  ACanvas.TextRect(NX, NameTxt,
    [tfCenter, tfSingleLine, tfVerticalCenter, tfEndEllipsis]);
end;

procedure TStartForm.PbTemplatesPaint(Sender: TObject);
var
  i   : Integer;
  R   : TRect;
  Bmp : TBitmap;
begin
  Bmp := TBitmap.Create;
  try
    Bmp.SetSize(PbTemplates.Width, PbTemplates.Height);
    Bmp.Canvas.Brush.Color := clWhite;
    Bmp.Canvas.FillRect(Rect(0, 0, Bmp.Width, Bmp.Height));
    for i := 0 to TMPL_COUNT - 1 do
    begin
      R := CardRect(i);
      DrawCard(Bmp.Canvas, i, R, i = FHoverCard);
    end;
    PbTemplates.Canvas.Draw(0, 0, Bmp);
  finally
    Bmp.Free;
  end;
end;

procedure TStartForm.PbTemplatesMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
var
  NewHover: Integer;
begin
  NewHover := CardAt(X, Y);
  if NewHover <> FHoverCard then
  begin
    FHoverCard := NewHover;
    PbTemplates.Invalidate;
  end;
end;

procedure TStartForm.PbTemplatesMouseLeave(Sender: TObject);
begin
  if FHoverCard <> -1 then
  begin
    FHoverCard := -1;
    PbTemplates.Invalidate;
  end;
end;

procedure TStartForm.PbTemplatesClick(Sender: TObject);
var
  Idx : Integer;
  Pt  : TPoint;
begin
  GetCursorPos(Pt);
  Pt  := PbTemplates.ScreenToClient(Pt);
  Idx := CardAt(Pt.X, Pt.Y);
  if Idx < 0 then Exit;

  if Idx = 0 then
  begin
    Action      := saNew;
    SelectedPath := '';
    ModalResult  := mrOk;
  end else
  begin
    Action       := saTemplate;
    SelectedPath := FTemplatePaths[Idx];
    ModalResult  := mrOk;
  end;
end;

procedure TStartForm.PbNewGraphPaint(Sender: TObject);
begin
  DrawCard(PbNewGraph.Canvas, 0,
           Rect(0, 0, PbNewGraph.Width, PbNewGraph.Height), FHoverNew);
end;

procedure TStartForm.PbNewGraphClick(Sender: TObject);
begin
  Action       := saNew;
  SelectedPath := '';
  ModalResult  := mrOk;
end;

procedure TStartForm.PbNewGraphMouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  if not FHoverNew then
  begin
    FHoverNew := True;
    PbNewGraph.Invalidate;
  end;
end;

procedure TStartForm.PbNewGraphMouseLeave(Sender: TObject);
begin
  if FHoverNew then
  begin
    FHoverNew := False;
    PbNewGraph.Invalidate;
  end;
end;

procedure TStartForm.BtnAboutClick(Sender: TObject);
begin
  AboutWindow := TAboutWindow.Create(Self);
  try
    AboutWindow.LoadAbout(ExtractFilePath(Application.ExeName) + 'About.txt');
  finally
    AboutWindow.Free;
  end;
end;

end.
