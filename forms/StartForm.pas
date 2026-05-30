unit StartForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.ExtCtrls, Vcl.StdCtrls,
  Vcl.Dialogs, IniFiles, GraphTypes;

type
  TStartAction = (saNew, saTemplate, saOpen);

  TStartForm = class(TForm)
    PnlSide      : TPanel;
    PnlSep       : TPanel;
    PnlHome      : TPanel;
      LblHomeTitle : TLabel;
      LblNoRecent  : TLabel;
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

  private
    FActiveSection : Integer; // 0=Home, 1=Create, 2=Open
    FHoverSection  : Integer; // -1 = none
    FHoverCard     : Integer; // -1 = none
    FPbSide        : TPaintBox; // рисуем сайдбар здесь (TPanel.Canvas закрыт)

    FTemplatePaths : array[0..3] of string;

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

{$R *.dfm}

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

  TMPL_NAMES : array[0..3] of string =
    (#1055#1091#1089#1090#1086#1081' '#1075#1088#1072#1092,
     #1044#1077#1088#1077#1074#1086,
     #1058#1088#1072#1085#1089#1087#1086#1088#1090#1085#1072#1103' '#1089#1077#1090#1100,
     #1055#1086#1083#1085#1099#1081' K4');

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

procedure EnsureTemplatesExist;
var
  Dir: string;
begin
  Dir := ExtractFilePath(Application.ExeName) + 'Templates\';
  if not DirectoryExists(Dir) then
  begin
    CreateDir(Dir);
    MakeTreeTemplate(Dir);
    MakeNetworkTemplate(Dir);
    MakeCompleteTemplate(Dir);
  end;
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

  // Кнопка закрытия
  LblClose.Caption := #215; // символ ×

  // Недавние файлы
  Recent := GetRecentFiles;
  try
    LoadRecentToListBox(LbRecent);
    LoadRecentToListBox(LbRecentOpen);
    LblNoRecent.Visible := (Recent.Count = 0);
  finally
    Recent.Free;
  end;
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
  C  : TCanvas;
  i  : Integer;
  Y  : Integer;
  TW : Integer;
begin
  C := FPbSide.Canvas;
  C.Brush.Style := bsSolid;

  // Фон
  C.Brush.Color := SIDE_BG;
  C.Pen.Style   := psClear;
  C.FillRect(Rect(0, 0, FPbSide.Width, FPbSide.Height));

  // Иконка приложения
  if Application.Icon.Handle <> 0 then
    DrawIconEx(C.Handle, (FPbSide.Width - 56) div 2, 22,
      Application.Icon.Handle, 56, 56, 0, 0, DI_NORMAL);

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

  // Иконка файла (просто синий квадратик)
  C.Brush.Color := RGB(30, 120, 215);
  C.Pen.Style   := psClear;
  C.FillRect(Rect(ItemRect.Left + 4, ItemRect.Top + 8, ItemRect.Left + 36, ItemRect.Top + 48));
  C.Brush.Style := bsClear;
  C.Pen.Style   := psSolid;
  C.Pen.Color   := RGB(13, 71, 161);
  C.Pen.Width   := 1;
  C.Rectangle(ItemRect.Left + 4, ItemRect.Top + 8, ItemRect.Left + 36, ItemRect.Top + 48);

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
begin
  Result := Rect(
    CARD_PAD + Idx * (CARD_W + CARD_GAP),
    CARD_TOP,
    CARD_PAD + Idx * (CARD_W + CARD_GAP) + CARD_W,
    CARD_TOP + CARD_H
  );
end;

function TStartForm.CardAt(X, Y: Integer): Integer;
var
  i : Integer;
  R : TRect;
begin
  Result := -1;
  for i := 0 to 3 do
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
  i : Integer;
  R : TRect;
begin
  PbTemplates.Canvas.Brush.Color := clWhite;
  PbTemplates.Canvas.FillRect(Rect(0, 0,
    PbTemplates.Width, PbTemplates.Height));

  for i := 0 to 3 do
  begin
    R := CardRect(i);
    DrawCard(PbTemplates.Canvas, i, R, i = FHoverCard);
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

end.
