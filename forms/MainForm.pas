unit MainForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, Menus, ExtCtrls, StdCtrls, ComCtrls, Spin, Grids, Math,
  System.UITypes,
  GraphTypes, GraphList, GraphAlgorithms, GraphDraw, GraphFile,
  MatrixForm, AboutForm, ColorPalette;

const
  MAX_UNDO = 20;

type
  TEditMode = (emAddVertex, emAddEdge, emDelVertex, emDelEdge, emMove, emSelect);

  TGraphSnapshot = record
    Verts : array of TVertex;
    Edges : array of TEdge;
  end;

  TMainForm = class(TForm)
    { ---- Menu ---- }
    MainMenu1    : TMainMenu;
    MnuFile      : TMenuItem;
    MnuNew       : TMenuItem;
    MnuOpen      : TMenuItem;
    MnuSave      : TMenuItem;
    MnuSaveBmp   : TMenuItem;
    MnuSep1      : TMenuItem;
    MnuExportXLS : TMenuItem;
    MnuImportXLS : TMenuItem;
    MnuSep2      : TMenuItem;
    MnuExit      : TMenuItem;
    MnuGraph     : TMenuItem;
    MnuMatrix    : TMenuItem;
    MnuClear     : TMenuItem;
    MnuAlgo      : TMenuItem;
    MnuDijkstra  : TMenuItem;
    MnuDFS       : TMenuItem;
    MnuBFS       : TMenuItem;
    MnuEdit          : TMenuItem;
    MnuUndo          : TMenuItem;
    MnuRedo          : TMenuItem;
    MnuEditSep1      : TMenuItem;
    MnuSelectAll     : TMenuItem;
    MnuDeleteSelected: TMenuItem;
    MnuInsert        : TMenuItem;
    MnuInsChain      : TMenuItem;
    MnuInsCycle      : TMenuItem;
    MnuInsComplete   : TMenuItem;
    MnuInsStar       : TMenuItem;
    MnuAnalysis      : TMenuItem;
    MnuStats         : TMenuItem;
    MnuConnectivity  : TMenuItem;
    MnuCycles        : TMenuItem;
    MnuMST           : TMenuItem;
    MnuView          : TMenuItem;
    MnuGrid          : TMenuItem;
    MnuViewSep1      : TMenuItem;
    MnuFitGraph      : TMenuItem;
    MnuResetZoom     : TMenuItem;
    MnuViewSep2      : TMenuItem;
    MnuThemeClassic  : TMenuItem;
    MnuThemeDark     : TMenuItem;
    MnuThemeBlue     : TMenuItem;
    MnuThemeGreen    : TMenuItem;
    MnuViewSep3      : TMenuItem;
    MnuBgColor       : TMenuItem;
    MnuHelp          : TMenuItem;
    MnuAbout         : TMenuItem;

    { ---- Dialogs ---- }
    DlgOpen     : TOpenDialog;
    DlgSave     : TSaveDialog;
    DlgOpenXLS  : TOpenDialog;
    DlgSaveXLS  : TSaveDialog;
    DlgSaveBmp  : TSaveDialog;
    DlgBgColor  : TColorDialog;

    { ---- Timer ---- }
    Timer1      : TTimer;

    { ---- Status bar ---- }
    StatusBar1  : TStatusBar;

    { ---- Left panel ---- }
    PanelLeft   : TPanel;
    LblMode     : TLabel;
    BtnAddVert  : TButton;
    BtnAddEdge  : TButton;
    BtnDelVert  : TButton;
    BtnDelEdge  : TButton;
    BtnMove     : TButton;
    BtnSelect   : TButton;
    GrpVertex   : TGroupBox;
    LblVSize    : TLabel;
    SpnVSize    : TSpinEdit;
    LblVBack    : TLabel;
    CbxVBack    : TColorPalette;
    LblVBorder  : TLabel;
    CbxVBorder  : TColorPalette;
    LblVText    : TLabel;
    CbxVText    : TColorPalette;
    LblVLabel   : TLabel;
    EdtVLabel   : TEdit;
    GrpEdge     : TGroupBox;
    LblEWeight  : TLabel;
    SpnEWeight  : TSpinEdit;
    LblEColor   : TLabel;
    CbxEColor   : TColorPalette;
    ChkDirected : TCheckBox;
    LblEDir     : TLabel;
    BtnFlipDir  : TButton;

    { ---- Right panel ---- }
    PanelRight  : TPanel;
    LblAlgo     : TLabel;
    CbxAlgo     : TComboBox;
    LblFrom     : TLabel;
    CbxFrom     : TComboBox;
    LblTo       : TLabel;
    CbxTo       : TComboBox;
    BtnRun      : TButton;
    BtnSortAsc  : TButton;
    BtnSortDesc : TButton;
    MemoResults : TMemo;

    { ---- Bottom panel — Dijkstra steps ---- }
    PanelStep   : TPanel;
    LblStep     : TLabel;
    BtnPrev     : TButton;
    BtnNext     : TButton;
    BtnPlay     : TButton;
    MemoStep    : TMemo;
    GridDist    : TStringGrid;

    { ---- Canvas ---- }
    PaintBox1   : TPaintBox;

    { ---- Collapse grips ---- }
    PanelGripL  : TPanel;
    BtnToggleL  : TButton;
    PanelGripR  : TPanel;
    BtnToggleR  : TButton;
    PanelGripB  : TPanel;
    BtnToggleB  : TButton;

    { ---- Event handlers ---- }
    procedure FormCreate(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormClose(Sender: TObject; var Action: TCloseAction);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure FormMouseWheel(Sender: TObject; Shift: TShiftState;
      WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);

    procedure PaintBox1Paint(Sender: TObject);
    procedure PaintBox1MouseDown(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);
    procedure PaintBox1MouseMove(Sender: TObject; Shift: TShiftState;
      X, Y: Integer);
    procedure PaintBox1MouseUp(Sender: TObject; Button: TMouseButton;
      Shift: TShiftState; X, Y: Integer);

    procedure MnuNewClick(Sender: TObject);
    procedure MnuOpenClick(Sender: TObject);
    procedure MnuSaveClick(Sender: TObject);
    procedure MnuSaveBmpClick(Sender: TObject);
    procedure MnuExportXLSClick(Sender: TObject);
    procedure MnuImportXLSClick(Sender: TObject);
    procedure MnuExitClick(Sender: TObject);
    procedure MnuMatrixClick(Sender: TObject);
    procedure MnuClearClick(Sender: TObject);
    procedure MnuDijkstraClick(Sender: TObject);
    procedure MnuDFSClick(Sender: TObject);
    procedure MnuBFSClick(Sender: TObject);
    procedure MnuAboutClick(Sender: TObject);

    procedure MnuGridClick(Sender: TObject);
    procedure MnuUndoClick(Sender: TObject);
    procedure MnuRedoClick(Sender: TObject);
    procedure MnuSelectAllClick(Sender: TObject);
    procedure MnuDeleteSelectedClick(Sender: TObject);
    procedure MnuInsChainClick(Sender: TObject);
    procedure MnuInsCycleClick(Sender: TObject);
    procedure MnuInsCompleteClick(Sender: TObject);
    procedure MnuInsStarClick(Sender: TObject);
    procedure MnuStatsClick(Sender: TObject);
    procedure MnuConnectivityClick(Sender: TObject);
    procedure MnuCyclesClick(Sender: TObject);
    procedure MnuMSTClick(Sender: TObject);
    procedure MnuFitGraphClick(Sender: TObject);
    procedure MnuResetZoomClick(Sender: TObject);
    procedure MnuThemeClassicClick(Sender: TObject);
    procedure MnuThemeDarkClick(Sender: TObject);
    procedure MnuThemeBlueClick(Sender: TObject);
    procedure MnuThemeGreenClick(Sender: TObject);
    procedure MnuBgColorClick(Sender: TObject);

    procedure BtnAddVertClick(Sender: TObject);
    procedure BtnAddEdgeClick(Sender: TObject);
    procedure BtnDelVertClick(Sender: TObject);
    procedure BtnDelEdgeClick(Sender: TObject);
    procedure BtnMoveClick(Sender: TObject);
    procedure BtnSelectClick(Sender: TObject);

    { ---- Change properties of the selected vertex ---- }
    procedure SpnVSizeChange(Sender: TObject);
    procedure CbxVBackChange(Sender: TObject);
    procedure CbxVBorderChange(Sender: TObject);
    procedure CbxVTextChange(Sender: TObject);
    procedure EdtVLabelChange(Sender: TObject);

    { ---- Change properties of the selected edge ---- }
    procedure SpnEWeightChange(Sender: TObject);
    procedure CbxEColorChange(Sender: TObject);
    procedure ChkDirectedClick(Sender: TObject);
    procedure BtnFlipDirClick(Sender: TObject);

    procedure BtnRunClick(Sender: TObject);
    procedure BtnSortAscClick(Sender: TObject);
    procedure BtnSortDescClick(Sender: TObject);

    procedure BtnToggleLClick(Sender: TObject);
    procedure BtnToggleRClick(Sender: TObject);
    procedure BtnToggleBClick(Sender: TObject);

    procedure BtnPrevClick(Sender: TObject);
    procedure BtnNextClick(Sender: TObject);
    procedure BtnPlayClick(Sender: TObject);
    procedure Timer1Timer(Sender: TObject);

  private
    FMainList     : PList;
    FBuffer       : TBitmap;
    FMode         : TEditMode;
    FNextName     : Integer;
    FSelVert      : PVertex;   { First vertex when adding an edge }
    FMovVert      : PVertex;   { Vertex currently being dragged }
    FWays         : TWayArr;
    FSteps        : TDijkstraSteps;
    FStepIdx      : Integer;
    FCurrentFile  : string;
    FModified     : Boolean;
    FSelEdgeV1    : Integer;   { First vertex of the selected edge (0 = none) }
    FSelEdgeV2    : Integer;   { Second vertex of the selected edge }
    FActiveBtn    : TButton;   { Currently active mode button }

    FZoom         : Double;    { Canvas zoom factor (1.0 = 100%) }
    FOffsetX      : Integer;   { Canvas horizontal offset in screen pixels }
    FOffsetY      : Integer;   { Canvas vertical offset in screen pixels }
    FPanning      : Boolean;   { True while the canvas is being panned }
    FShowGrid     : Boolean;   { Whether the grid is visible }
    FPanStartX    : Integer;
    FPanStartY    : Integer;
    FPanSaveOX    : Integer;
    FPanSaveOY    : Integer;

    FUndoStack        : array of TGraphSnapshot;
    FRedoStack        : array of TGraphSnapshot;
    FBgColor          : TColor;
    FGestureZoomDist  : Int64;    { previous finger distance for pinch-zoom }
    FPanGestureX      : Integer;  { previous gesture centroid X (screen) }
    FPanGestureY      : Integer;  { previous gesture centroid Y (screen) }

    procedure AdjustSidePanelHeights;
    procedure Redraw;
    procedure DrawBuffer;
    function  GetSelectedEdge: PEdge;
    procedure SetActiveButton(Btn: TButton);
    procedure SetStatus(const Msg: string);
    procedure ZoomAt(SX, SY: Integer; Factor: Double);
    procedure UpdateZoomStatus;
    procedure RefreshCbx;
    procedure ShowWays;
    procedure ShowStep(Idx: Integer);
    procedure SetMode(M: TEditMode);
    procedure ClearSel;
    function  AskSave: Boolean;
    procedure SaveSnapshot;
    procedure RestoreSnapshot(const Snap: TGraphSnapshot);
    procedure SelectAll;
    procedure DeleteSelected;
    procedure InsertTopology(TopoType, N: Integer);
    procedure ApplyTheme(Idx: Integer);
    procedure FitGraph;
    procedure CenterGraph;
    procedure ShowStats;
    procedure CheckConnectivity;
    procedure DetectCycles;
    procedure FindMST;
    procedure WMGesture(var Msg: TMessage); message $0119;  { WM_GESTURE }
    procedure AppMessage(var Msg: TMsg; var Handled: Boolean);
  public
    procedure LoadFromPath(const BaseName: string);
    procedure LoadTemplate(const BaseName: string);
  end;

var
  SMainForm: TMainForm;

implementation

uses StartForm;

{$R *.dfm}

{ Windows touch gesture API — not exposed by Delphi's standard units }
type
  TGestureInfo = record
    cbSize       : UINT;       { must be set to SizeOf(TGestureInfo) }
    dwFlags      : DWORD;
    dwID         : DWORD;
    hwndTarget   : HWND;
    ptsLocationX : SmallInt;   { gesture centroid, screen coordinates }
    ptsLocationY : SmallInt;
    dwInstanceID : DWORD;
    dwSequenceID : DWORD;
    ullArguments : UInt64;     { GID_ZOOM: distance between fingers }
    cbExtraArgs  : UINT;
  end;

function GetGestureInfo(hGesture: THandle; pGI: Pointer): BOOL; stdcall;
  external 'user32.dll' name 'GetGestureInfo';
function CloseGestureInfoHandle(hGesture: THandle): BOOL; stdcall;
  external 'user32.dll' name 'CloseGestureInfoHandle';

const
  DEF_SIZE    = 22;
  DEF_BORDER  = 2;
  DEF_WEIGHT  = 1;
  EDGE_TOL    = 8;

{ ===== Initialisation ===== }

procedure TMainForm.FormCreate(Sender: TObject);
begin
  HeadCreate(FMainList);
  FBuffer      := TBitmap.Create;
  FNextName    := 1;
  FSelVert     := nil;
  FMovVert     := nil;
  FWays        := nil;
  FSteps       := nil;
  FStepIdx     := -1;
  FCurrentFile := '';
  FModified    := False;
  FSelEdgeV1   := 0;
  FSelEdgeV2   := 0;
  FZoom        := 1.0;
  FOffsetX     := 0;
  FOffsetY     := 0;
  FPanning     := False;
  FBgColor     := clWhite;
  FUndoStack   := nil;
  FRedoStack   := nil;

  // send canvas behind panels so they overlay it
  { PaintBox1 uses alClient alignment — its size is independent of
    side-panel visibility; no offset correction needed. }
  PaintBox1.SendToBack;

  DlgOpen.Filter    := 'SmartGraph|*.vert|Все файлы|*.*';
  DlgSave.Filter    := 'SmartGraph|*.vert|Все файлы|*.*';
  DlgOpenXLS.Filter := 'Excel|*.xlsx;*.xls|Все файлы|*.*';
  DlgSaveXLS.Filter := 'Excel|*.xlsx|Все файлы|*.*';
  DlgSaveBmp.Filter := 'BMP|*.bmp|Все файлы|*.*';

  CbxAlgo.Items.Add('Дейкстра');
  CbxAlgo.Items.Add('DFS (в глубину)');
  CbxAlgo.Items.Add('BFS (в ширину)');
  CbxAlgo.ItemIndex := 0;

  PanelStep.Visible    := True;
  BtnToggleB.Caption   := #9660 + ' ' + #1064#1072#1075#1080' '#1072#1083#1075#1086#1088#1080#1090#1084#1072;
  Timer1.Enabled       := False;
  Timer1.Interval   := 1000;

  { GrpEdge is overlaid on GrpVertex — pin its position in case the .dfm resource is stale }
  GrpEdge.Top  := GrpVertex.Top;
  GrpEdge.Left := GrpVertex.Left;

  Application.OnMessage := AppMessage;
  SetMode(emAddVertex);
  Caption := 'SmartGraph';
  AdjustSidePanelHeights;

end;

procedure TMainForm.FormShow(Sender: TObject);
var
  IconPath: string;
begin
  IconPath := ExtractFilePath(Application.ExeName) + 'SmartGraph_Icon1.ico';
  if FileExists(IconPath) then
  begin
    Application.Icon.LoadFromFile(IconPath);
    SendMessage(Handle, WM_SETICON, ICON_BIG,   Application.Icon.Handle);
    SendMessage(Handle, WM_SETICON, ICON_SMALL, Application.Icon.Handle);
  end;
end;

procedure TMainForm.AdjustSidePanelHeights;
var H: Integer;
begin
  H := ClientHeight - StatusBar1.Height;
  PanelLeft.Height  := H;
  PanelGripL.Height := H;
  PanelRight.Height := H;
  PanelGripR.Height := H;
end;

procedure TMainForm.FormResize(Sender: TObject);
begin
  AdjustSidePanelHeights;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
  Application.OnMessage := nil;
  ClearList(FMainList);
  FreeWays(FWays);
  FBuffer.Free;
end;

procedure TMainForm.FormClose(Sender: TObject; var Action: TCloseAction);
begin
  if not AskSave then
    Action := caNone;
end;

{ ===== Helper routines ===== }

procedure TMainForm.SetActiveButton(Btn: TButton);
var
  i : Integer;
  B : TButton;
begin
  { Clear highlight from all mode buttons }
  for i := 0 to PanelLeft.ControlCount - 1 do
    if PanelLeft.Controls[i] is TButton then
    begin
      B := TButton(PanelLeft.Controls[i]);
      B.Font.Style := [];
      B.Font.Color := clWindowText;
    end;
  { Highlight the active button }
  if Btn <> nil then
  begin
    Btn.Font.Style := [fsBold];
    Btn.Font.Color := clHighlight;
  end;
  FActiveBtn := Btn;
end;

procedure TMainForm.SetStatus(const Msg: string);
begin
  StatusBar1.Panels[0].Text := Msg;
end;

procedure TMainForm.UpdateZoomStatus;
begin
  StatusBar1.Panels[1].Text := IntToStr(Round(FZoom * 100)) + '%';
end;

// blit the off-screen buffer onto the PaintBox, clipping away panel regions
{ TPaintBox is a TGraphicControl: it draws on the parent form's DC.
  An unclipped Canvas.Draw overwrites pixels beneath TPanel siblings,
  after which DrawParentBackground copies the grid into the panel background.
  ExcludeClipRect removes visible panel areas from the DC before blitting the buffer. }
procedure TMainForm.DrawBuffer;
var
  DC        : HDC;
  SaveState : Integer;
begin
  DC        := PaintBox1.Canvas.Handle;
  SaveState := SaveDC(DC);
  try
    if PanelLeft.Visible  then
      ExcludeClipRect(DC,
        PanelLeft.Left,  PanelLeft.Top,
        PanelLeft.Left  + PanelLeft.Width,  PanelLeft.Top  + PanelLeft.Height);
    if PanelGripL.Visible then
      ExcludeClipRect(DC,
        PanelGripL.Left, PanelGripL.Top,
        PanelGripL.Left + PanelGripL.Width, PanelGripL.Top + PanelGripL.Height);
    if PanelRight.Visible then
      ExcludeClipRect(DC,
        PanelRight.Left, PanelRight.Top,
        PanelRight.Left + PanelRight.Width, PanelRight.Top + PanelRight.Height);
    if PanelGripR.Visible then
      ExcludeClipRect(DC,
        PanelGripR.Left, PanelGripR.Top,
        PanelGripR.Left + PanelGripR.Width, PanelGripR.Top + PanelGripR.Height);
    if PanelStep.Visible then
      ExcludeClipRect(DC,
        PanelStep.Left, PanelStep.Top,
        PanelStep.Left + PanelStep.Width, PanelStep.Top + PanelStep.Height);
    if PanelGripB.Visible then
      ExcludeClipRect(DC,
        PanelGripB.Left, PanelGripB.Top,
        PanelGripB.Left + PanelGripB.Width, PanelGripB.Top + PanelGripB.Height);
    PaintBox1.Canvas.Draw(0, 0, FBuffer);
  finally
    RestoreDC(DC, SaveState);
  end;
end;

procedure TMainForm.Redraw;
begin
  DrawGraph(FBuffer, FMainList, PaintBox1.Width, PaintBox1.Height,
            FZoom, FOffsetX, FOffsetY, FShowGrid, FBgColor);
  DrawBuffer;
end;

procedure TMainForm.RefreshCbx;
var
  Cur  : PList;
  Item : string;
begin
  CbxFrom.Items.Clear;
  CbxTo.Items.Clear;
  Cur := FMainList;
  while Cur <> nil do
  begin
    Item := IntToStr(Cur^.Vertex^.Name);
    if Cur^.Vertex^.Title <> '' then
      Item := Item + ' (' + string(Cur^.Vertex^.Title) + ')';
    CbxFrom.Items.AddObject(Item, TObject(Cur^.Vertex^.Name));
    CbxTo.Items.AddObject(Item, TObject(Cur^.Vertex^.Name));
    Cur := Cur^.Next;
  end;
  if CbxFrom.Items.Count > 0 then CbxFrom.ItemIndex := 0;
  if CbxTo.Items.Count   > 1 then CbxTo.ItemIndex   := 1;
end;

procedure TMainForm.ClearSel;
var
  Cur: PList;
begin
  Cur := FMainList;
  while Cur <> nil do
  begin
    Cur^.Vertex^.Selected := False;
    Cur := Cur^.Next;
  end;
  ResetHighlighted(FMainList);
  FSelVert := nil;
end;

function TMainForm.AskSave: Boolean;
var
  Res: Integer;
begin
  Result := True;
  if FModified then
  begin
    Res := MessageDlg('Сохранить изменения?', mtConfirmation,
      [mbYes, mbNo, mbCancel], 0);
    if Res = mrCancel then
      Result := False
    else if Res = mrYes then
      MnuSaveClick(nil);
  end;
end;

procedure TMainForm.SetMode(M: TEditMode);
const
  Names: array[TEditMode] of string = (
    'Добавить вершину', 'Добавить ребро',
    'Удалить вершину',  'Удалить ребро',
    'Переместить',      'Выделить'
  );
  Hints: array[TEditMode] of string = (
    'Кликните на холст, чтобы добавить вершину',
    'Выберите первую вершину ребра',
    'Кликните на вершину, чтобы удалить её',
    'Кликните на ребро, чтобы удалить его',
    'Перетащите вершину на новое место',
    'Кликните на вершину или ребро для редактирования свойств'
  );
  ModeBtn: array[TEditMode] of Integer = (0, 1, 2, 3, 4, 5);
var
  Btns: array[0..5] of TButton;
begin
  FMode       := M;
  FSelVert    := nil;
  FSelEdgeV1  := 0;
  FSelEdgeV2  := 0;
  ClearSel;
  LblEDir.Caption    := #8212;
  BtnFlipDir.Enabled := False;
  LblMode.Caption    := Names[M];

  // highlight the active mode button
  Btns[0] := BtnAddVert;  Btns[1] := BtnAddEdge;
  Btns[2] := BtnDelVert;  Btns[3] := BtnDelEdge;
  Btns[4] := BtnMove;     Btns[5] := BtnSelect;
  SetActiveButton(Btns[ModeBtn[M]]);

  // show/hide property panels based on mode
  case M of
    emAddVertex:
    begin
      GrpVertex.Visible := True;
      GrpVertex.Enabled := True;
      GrpEdge.Visible   := False;
    end;
    emAddEdge:
    begin
      GrpVertex.Visible := False;
      GrpEdge.Visible   := True;
      GrpEdge.Enabled   := True;
    end;
    emDelVertex, emDelEdge, emMove:
    begin
      GrpVertex.Visible := False;
      GrpEdge.Visible   := False;
    end;
    emSelect:
    begin
      GrpVertex.Visible := True;
      GrpVertex.Enabled := False;
      GrpEdge.Visible   := False;
      GrpEdge.Enabled   := False;
    end;
  end;

  SetStatus(Hints[M]);
  Redraw;
end;

{ ===== Canvas ===== }

procedure TMainForm.PaintBox1Paint(Sender: TObject);
begin
  { If PaintBox was resized, rebuild the buffer at the new dimensions }
  if (FBuffer.Width <> PaintBox1.Width) or
     (FBuffer.Height <> PaintBox1.Height) then
    DrawGraph(FBuffer, FMainList, PaintBox1.Width, PaintBox1.Height,
              FZoom, FOffsetX, FOffsetY, FShowGrid, FBgColor);
  { FBuffer already holds the graph in screen coordinates — blit 1:1 }
  DrawBuffer;
end;

procedure TMainForm.PaintBox1MouseDown(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
var
  V             : PVertex;
  V1Name, V2Name: Integer;
  Vert          : TVertex;
  Edge          : TEdge;
  E             : PEdge;
  WX, WY        : Integer;   { World coordinates of the click }
begin
  // middle button starts panning
  if Button = mbMiddle then
  begin
    FPanning   := True;
    FPanStartX := X;
    FPanStartY := Y;
    FPanSaveOX := FOffsetX;
    FPanSaveOY := FOffsetY;
    PaintBox1.Cursor := crSizeAll;
  end
  else if Button = mbLeft then
  begin

  // convert screen coordinates to world coordinates
  WX := Round((X - FOffsetX) / FZoom);
  WY := Round((Y - FOffsetY) / FZoom);

  case FMode of

    emAddVertex:
    begin
      if FindVertexAt(FMainList, WX, WY) = nil then
      begin
      SaveSnapshot;
      FillChar(Vert, SizeOf(Vert), 0);
      Vert.Name        := FNextName;
      Vert.X           := WX;
      Vert.Y           := WY;
      Vert.BackColor   := CbxVBack.Selected;
      Vert.BorderColor := CbxVBorder.Selected;
      Vert.TextColor   := CbxVText.Selected;
      Vert.Size        := SpnVSize.Value;
      Vert.BorderSize  := DEF_BORDER;
      AddVertex(FMainList, Vert);
      Inc(FNextName);
      FModified := True;
      RefreshCbx;
      Redraw;
      end;
    end;

    emAddEdge:
    begin
      V := FindVertexAt(FMainList, WX, WY);
      if V <> nil then
      begin
      if FSelVert = nil then
      begin
        FSelVert           := V;
        FSelVert^.Selected := True;
        SetStatus('Вершина ' + IntToStr(V^.Name) + ' выбрана — теперь выберите вторую');
        Redraw;
      end
      else if V^.Name <> FSelVert^.Name then
      begin
        if not ConnectedVertex(FSelVert^.Name, V^.Name, FMainList) then
        begin
          SaveSnapshot;
          FillChar(Edge, SizeOf(Edge), 0);
          Edge.Vert1     := FSelVert^.Name;
          Edge.Vert2     := V^.Name;
          Edge.Weight    := SpnEWeight.Value;
          Edge.BackColor := CbxEColor.Selected;
          Edge.TextColor := clBlack;
          Edge.Directed  := ChkDirected.Checked;
          AddEdge(FSelVert^.Name, V^.Name, Edge, FMainList, Edge.Directed);
          FModified := True;
        end;
        FSelVert^.Selected := False;
        FSelVert := nil;
        Redraw;
      end
      else
      begin
        FSelVert^.Selected := False;
        FSelVert := nil;
        Redraw;
      end;
      end;
    end;

    emDelVertex:
    begin
      V := FindVertexAt(FMainList, WX, WY);
      if V <> nil then
        if MessageDlg('Удалить вершину ' + IntToStr(V^.Name) + '?',
          mtConfirmation, [mbYes, mbNo], 0) = mrYes then
        begin
          SaveSnapshot;
          DeleteVertex(V^.Name, FMainList);
          FModified := True;
          RefreshCbx;
          Redraw;
        end;
    end;

    emDelEdge:
    begin
      if FindEdgeAt(FMainList, WX, WY, EDGE_TOL, V1Name, V2Name) then
        if MessageDlg('Удалить ребро (' + IntToStr(V1Name) + ',' +
          IntToStr(V2Name) + ')?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
        begin
          SaveSnapshot;
          DeleteEdge(V1Name, V2Name, FMainList);
          FModified := True;
          Redraw;
        end;
    end;

    emMove:
      FMovVert := FindVertexAt(FMainList, WX, WY);

    emSelect:
    begin
      V := FindVertexAt(FMainList, WX, WY);
      ClearSel;
      FSelEdgeV1 := 0;
      FSelEdgeV2 := 0;
      if V <> nil then
      begin
        V^.Selected := True;
        SpnVSize.Value       := V^.Size;
        CbxVBack.Selected    := V^.BackColor;
        CbxVBorder.Selected  := V^.BorderColor;
        CbxVText.Selected    := V^.TextColor;
        EdtVLabel.Text       := string(V^.Title);
        GrpVertex.Visible    := True;
        GrpVertex.Enabled    := True;
        GrpEdge.Visible      := False;
        GrpEdge.Enabled      := False;
        SetStatus('Вершина ' + IntToStr(V^.Name) + ' — изменяйте свойства на панели');
      end
      else if FindEdgeAt(FMainList, WX, WY, EDGE_TOL, FSelEdgeV1, FSelEdgeV2) then
      begin
        E := GetSelectedEdge;
        if E <> nil then
        begin
          E^.Highlighted      := True;
          SpnEWeight.Value    := E^.Weight;
          CbxEColor.Selected  := E^.BackColor;
          // guard against spurious ChkDirectedClick when assigning Checked programmatically
          if ChkDirected.Checked <> E^.Directed then
            ChkDirected.Checked := E^.Directed;
          if E^.Directed then
          begin
            LblEDir.Caption    := IntToStr(FSelEdgeV1) + ' ' + #8594 + ' ' + IntToStr(FSelEdgeV2);
            BtnFlipDir.Enabled := True;
          end
          else
          begin
            LblEDir.Caption    := IntToStr(FSelEdgeV1) + ' ' + #8212 + ' ' + IntToStr(FSelEdgeV2);
            BtnFlipDir.Enabled := False;
          end;
          GrpVertex.Visible := False;
          GrpVertex.Enabled := False;
          GrpEdge.Visible   := True;
          GrpEdge.Enabled   := True;
          SetStatus('Ребро ' + IntToStr(FSelEdgeV1) + #8594 + IntToStr(FSelEdgeV2) + ' — изменяйте свойства на панели');
        end;
      end
      else
      begin
        LblEDir.Caption    := #8212;
        BtnFlipDir.Enabled := False;
        EdtVLabel.Text     := '';
        GrpVertex.Visible  := True;
        GrpVertex.Enabled  := False;
        GrpEdge.Visible    := False;
        GrpEdge.Enabled    := False;
        SetStatus('Кликните на вершину или ребро для редактирования свойств');
      end;
      Redraw;
    end;

  end;
  end;
end;

procedure TMainForm.PaintBox1MouseMove(Sender: TObject; Shift: TShiftState;
  X, Y: Integer);
begin
  if FPanning then
  begin
    FOffsetX := FPanSaveOX + (X - FPanStartX);
    FOffsetY := FPanSaveOY + (Y - FPanStartY);
    // direct draw during panning to avoid flicker
    DrawGraph(FBuffer, FMainList, PaintBox1.Width, PaintBox1.Height,
              FZoom, FOffsetX, FOffsetY, FShowGrid, FBgColor);
    DrawBuffer;
  end
  else if (FMode = emMove) and (ssLeft in Shift) and (FMovVert <> nil) then
  begin
    FMovVert^.X := Round((X - FOffsetX) / FZoom);
    FMovVert^.Y := Round((Y - FOffsetY) / FZoom);
    FModified   := True;
    Redraw;
  end;
end;

procedure TMainForm.PaintBox1MouseUp(Sender: TObject; Button: TMouseButton;
  Shift: TShiftState; X, Y: Integer);
begin
  if FPanning and (Button = mbMiddle) then
  begin
    FPanning := False;
    PaintBox1.Cursor := crDefault;
  end
  else if FMode = emMove then
    FMovVert := nil;
end;

{ ===== Menu — File ===== }

procedure TMainForm.MnuNewClick(Sender: TObject);
begin
  if AskSave then
  begin
    ClearList(FMainList);
    FreeWays(FWays);
    FSteps       := nil;
    FNextName    := 1;
    FCurrentFile := '';
    FModified    := False;
    FStepIdx     := -1;
    PanelStep.Visible := False;
    MemoResults.Clear;
    RefreshCbx;
    Redraw;
  end;
end;

procedure TMainForm.MnuOpenClick(Sender: TObject);
var
  Base: string;
begin
  if AskSave then
  begin
    if DlgOpen.Execute then
    begin
      Base := ChangeFileExt(DlgOpen.FileName, '');
      try
        CreateFromFile(FMainList, Base);
        FCurrentFile := Base;
        FModified    := False;
        FNextName    := GetVertexCount(FMainList) + 1;
        AddRecentFile(FCurrentFile);
        RefreshCbx;
        Redraw;
      except
        on E: Exception do
          ShowMessage('Ошибка открытия: ' + E.Message);
      end;
    end;
  end;
end;

procedure TMainForm.LoadFromPath(const BaseName: string);
begin
  ClearList(FMainList);
  FreeWays(FWays);
  FSteps    := nil;
  FStepIdx  := -1;
  PanelStep.Visible := False;
  MemoResults.Clear;
  try
    CreateFromFile(FMainList, BaseName);
    FCurrentFile := BaseName;
    FModified    := False;
    FNextName    := GetVertexCount(FMainList) + 1;
    RefreshCbx;
    CenterGraph;
  except
    on E: Exception do
      ShowMessage('Ошибка открытия: ' + E.Message);
  end;
end;

procedure TMainForm.LoadTemplate(const BaseName: string);
begin
  ClearList(FMainList);
  FreeWays(FWays);
  FSteps    := nil;
  FStepIdx  := -1;
  PanelStep.Visible := False;
  MemoResults.Clear;
  try
    CreateFromFile(FMainList, BaseName);
    FCurrentFile := '';   // шаблон не имеет пути сохранения
    FModified    := False;
    FNextName    := GetVertexCount(FMainList) + 1;
    RefreshCbx;
    CenterGraph;
  except
    on E: Exception do
      ShowMessage('Ошибка загрузки шаблона: ' + E.Message);
  end;
end;

procedure TMainForm.MnuSaveClick(Sender: TObject);
var
  Base: string;
begin
  Base := FCurrentFile;
  if (Base = '') and DlgSave.Execute then
    Base := ChangeFileExt(DlgSave.FileName, '');
  if Base <> '' then
  begin
    try
      SaveListToFile(FMainList, Base);
      FCurrentFile := Base;
      FModified    := False;
      SetStatus('Сохранено: ' + ExtractFileName(Base));
    except
      on E: Exception do
        ShowMessage('Ошибка сохранения: ' + E.Message);
    end;
  end;
end;

procedure TMainForm.MnuSaveBmpClick(Sender: TObject);
begin
  if DlgSaveBmp.Execute then
    SaveGraphAsBmp(FBuffer, DlgSaveBmp.FileName);
end;

procedure TMainForm.MnuExportXLSClick(Sender: TObject);
begin
  if DlgSaveXLS.Execute then
    ExportToExcel(FMainList, DlgSaveXLS.FileName);
end;

procedure TMainForm.MnuImportXLSClick(Sender: TObject);
begin
  if AskSave then
  begin
    if DlgOpenXLS.Execute then
    begin
      if ImportFromExcel(FMainList, DlgOpenXLS.FileName) then
      begin
        FCurrentFile := '';
        FModified    := False;
        FNextName    := GetVertexCount(FMainList) + 1;
        RefreshCbx;
        Redraw;
      end;
    end;
  end;
end;

procedure TMainForm.MnuExitClick(Sender: TObject);
begin
  Close;
end;

{ ===== Menu — Graph ===== }

procedure TMainForm.MnuMatrixClick(Sender: TObject);
begin
  if not Assigned(MatrixWindow) then
    MatrixWindow := TMatrixWindow.Create(Self);
  MatrixWindow.ShowMatrices(FMainList);
end;

procedure TMainForm.MnuClearClick(Sender: TObject);
begin
  if MessageDlg('Очистить граф?', mtConfirmation, [mbYes, mbNo], 0) = mrYes then
  begin
    SaveSnapshot;
    ClearList(FMainList);
    FNextName := 1;
    FModified := True;
    RefreshCbx;
    Redraw;
  end;
end;

{ ===== Menu — Algorithms ===== }

procedure TMainForm.MnuDijkstraClick(Sender: TObject);
begin
  CbxAlgo.ItemIndex := 0;
  PanelRight.Visible := True;
end;

procedure TMainForm.MnuDFSClick(Sender: TObject);
begin
  CbxAlgo.ItemIndex := 1;
  PanelRight.Visible := True;
end;

procedure TMainForm.MnuBFSClick(Sender: TObject);
begin
  CbxAlgo.ItemIndex := 2;
  PanelRight.Visible := True;
end;

procedure TMainForm.MnuAboutClick(Sender: TObject);
begin
  if not Assigned(AboutWindow) then
    AboutWindow := TAboutWindow.Create(Self);
  AboutWindow.LoadAbout(ExtractFilePath(Application.ExeName) + 'About.txt');
end;

procedure TMainForm.MnuGridClick(Sender: TObject);
begin
  FShowGrid      := not FShowGrid;
  MnuGrid.Checked := FShowGrid;
  Redraw;
end;

{ ===== Mode buttons ===== }

procedure TMainForm.BtnAddVertClick(Sender: TObject); begin SetMode(emAddVertex); end;
procedure TMainForm.BtnAddEdgeClick(Sender: TObject); begin SetMode(emAddEdge);   end;
procedure TMainForm.BtnDelVertClick(Sender: TObject); begin SetMode(emDelVertex); end;
procedure TMainForm.BtnDelEdgeClick(Sender: TObject); begin SetMode(emDelEdge);   end;
procedure TMainForm.BtnMoveClick(Sender: TObject);    begin SetMode(emMove);      end;
procedure TMainForm.BtnSelectClick(Sender: TObject);  begin SetMode(emSelect);    end;

{ ===== Change properties of the selected vertex ===== }

procedure TMainForm.SpnVSizeChange(Sender: TObject);
var
  Cur: PList;
begin
  if FMode = emSelect then
  begin
    Cur := FMainList;
    while (Cur <> nil) and (not Cur^.Vertex^.Selected) do
      Cur := Cur^.Next;
    if Cur <> nil then
    begin
      Cur^.Vertex^.Size := SpnVSize.Value;
      FModified := True;
      Redraw;
    end;
  end;
end;

procedure TMainForm.CbxVBackChange(Sender: TObject);
var
  Cur: PList;
begin
  if FMode = emSelect then
  begin
    Cur := FMainList;
    while (Cur <> nil) and (not Cur^.Vertex^.Selected) do
      Cur := Cur^.Next;
    if Cur <> nil then
    begin
      Cur^.Vertex^.BackColor := CbxVBack.Selected;
      FModified := True;
      Redraw;
    end;
  end;
end;

procedure TMainForm.CbxVBorderChange(Sender: TObject);
var
  Cur: PList;
begin
  if FMode = emSelect then
  begin
    Cur := FMainList;
    while (Cur <> nil) and (not Cur^.Vertex^.Selected) do
      Cur := Cur^.Next;
    if Cur <> nil then
    begin
      Cur^.Vertex^.BorderColor := CbxVBorder.Selected;
      FModified := True;
      Redraw;
    end;
  end;
end;

procedure TMainForm.CbxVTextChange(Sender: TObject);
var
  Cur: PList;
begin
  if FMode = emSelect then
  begin
    Cur := FMainList;
    while (Cur <> nil) and (not Cur^.Vertex^.Selected) do
      Cur := Cur^.Next;
    if Cur <> nil then
    begin
      Cur^.Vertex^.TextColor := CbxVText.Selected;
      FModified := True;
      Redraw;
    end;
  end;
end;

procedure TMainForm.EdtVLabelChange(Sender: TObject);
var
  Cur: PList;
begin
  if FMode = emSelect then
  begin
    Cur := FMainList;
    while (Cur <> nil) and (not Cur^.Vertex^.Selected) do
      Cur := Cur^.Next;
    if Cur <> nil then
    begin
      Cur^.Vertex^.Title := ShortString(EdtVLabel.Text);
      FModified := True;
      RefreshCbx;
      Redraw;
    end;
  end;
end;

{ ===== Zoom and panning ===== }

procedure TMainForm.ZoomAt(SX, SY: Integer; Factor: Double);
var
  NewZoom : Double;
  WX, WY  : Double;
begin
  NewZoom := FZoom * Factor;
  if NewZoom < 0.1 then NewZoom := 0.1;
  if NewZoom > 8.0 then NewZoom := 8.0;
  // keep world point under (SX, SY) fixed on screen
  WX       := (SX - FOffsetX) / FZoom;
  WY       := (SY - FOffsetY) / FZoom;
  FZoom    := NewZoom;
  FOffsetX := Round(SX - WX * FZoom);
  FOffsetY := Round(SY - WY * FZoom);
  UpdateZoomStatus;
  Redraw;
end;

procedure TMainForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
var
  CX, CY: Integer;
begin
  if ssCtrl in Shift then
  begin
  CX := PaintBox1.Width  div 2;
  CY := PaintBox1.Height div 2;
  case Key of
    VK_OEM_PLUS,  VK_ADD:      ZoomAt(CX, CY, 1.25);  { Ctrl++ / Ctrl+numpad+ }
    VK_OEM_MINUS, VK_SUBTRACT: ZoomAt(CX, CY, 0.8);   { Ctrl+-  / Ctrl+numpad- }
    Ord('0'), VK_NUMPAD0: MnuResetZoomClick(nil);  { Ctrl+0 / Ctrl+numpad0 }
  end;
  end;
end;

procedure TMainForm.FormMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var
  ClientPos : TPoint;
  Step      : Integer;
begin
  ClientPos := PaintBox1.ScreenToClient(MousePos);
  if PtInRect(PaintBox1.ClientRect, ClientPos) then
  begin
    if ssCtrl in Shift then
    begin
      { Ctrl + wheel = zoom around cursor }
      if WheelDelta > 0 then
        ZoomAt(ClientPos.X, ClientPos.Y, 1.2)
      else
        ZoomAt(ClientPos.X, ClientPos.Y, 1 / 1.2);
    end
    else
    begin
      { Plain wheel / two-finger touchpad scroll = pan }
      Step     := Round(WheelDelta / 120.0 * 60);
      FOffsetY := FOffsetY + Step;
      DrawGraph(FBuffer, FMainList, PaintBox1.Width, PaintBox1.Height,
                FZoom, FOffsetX, FOffsetY, FShowGrid, FBgColor);
      DrawBuffer;
    end;
    Handled := True;
  end;
end;

{ ===== Change properties of the selected edge ===== }

function TMainForm.GetSelectedEdge: PEdge;
var
  ListNode : PList;
  SubNode  : PNode;
begin
  Result := nil;
  if (FSelEdgeV1 <> 0) or (FSelEdgeV2 <> 0) then
  begin
    ListNode := FindVertexInList(FMainList, FSelEdgeV1);
    if ListNode <> nil then
    begin
      SubNode := ListNode^.Head;
      while (SubNode <> nil) and (Result = nil) do
      begin
        if SubNode^.Vertex^.Name = FSelEdgeV2 then
          Result := SubNode^.Edge;
        SubNode := SubNode^.Next;
      end;
    end;
  end;
end;

procedure TMainForm.SpnEWeightChange(Sender: TObject);
var
  E: PEdge;
begin
  if FMode = emSelect then
  begin
    E := GetSelectedEdge;
    if E <> nil then
    begin
      SetEdgeProperties(FSelEdgeV1, FSelEdgeV2, FMainList,
        E^.BackColor, E^.TextColor, SpnEWeight.Value);
      FModified := True;
      Redraw;
    end;
  end;
end;

procedure TMainForm.CbxEColorChange(Sender: TObject);
var
  E: PEdge;
begin
  if FMode = emSelect then
  begin
    E := GetSelectedEdge;
    if E <> nil then
    begin
      SetEdgeProperties(FSelEdgeV1, FSelEdgeV2, FMainList,
        CbxEColor.Selected, E^.TextColor, E^.Weight);
      FModified := True;
      Redraw;
    end;
  end;
end;

procedure TMainForm.ChkDirectedClick(Sender: TObject);
var
  E        : PEdge;
  EdgeCopy : TEdge;
  V1, V2   : Integer;
begin
  if (FMode = emSelect) and not ((FSelEdgeV1 = 0) and (FSelEdgeV2 = 0)) then
  begin
  E := GetSelectedEdge;
  // guard against spurious trigger when programmatically setting ChkDirected.Checked
  if (E <> nil) and (E^.Directed <> ChkDirected.Checked) then
  begin

  SaveSnapshot;
  EdgeCopy := E^;  // save properties before deletion
  V1 := FSelEdgeV1;
  V2 := FSelEdgeV2;

  // remove edge from both sub-lists
  DeleteEdge(V1, V2, FMainList);

  // re-add with the updated directed flag
  EdgeCopy.Directed := ChkDirected.Checked;
  EdgeCopy.Vert1    := V1;
  EdgeCopy.Vert2    := V2;
  AddEdge(V1, V2, EdgeCopy, FMainList, EdgeCopy.Directed);

  // re-highlight the recreated edge
  E := GetSelectedEdge;
  if E <> nil then
    E^.Highlighted := True;

  // update direction label and button state
  if ChkDirected.Checked then
  begin
    LblEDir.Caption    := IntToStr(V1) + ' → ' + IntToStr(V2);
    BtnFlipDir.Enabled := True;
  end
  else
  begin
    LblEDir.Caption    := IntToStr(V1) + ' — ' + IntToStr(V2);
    BtnFlipDir.Enabled := False;
  end;

  FModified := True;
  Redraw;
  end;
  end;
end;

procedure TMainForm.BtnFlipDirClick(Sender: TObject);
var
  E        : PEdge;
  EdgeCopy : TEdge;
  V1, V2   : Integer;
begin
  if (FMode = emSelect) and not ((FSelEdgeV1 = 0) and (FSelEdgeV2 = 0)) then
  begin
  E := GetSelectedEdge;
  if (E <> nil) and E^.Directed then
  begin

  SaveSnapshot;
  EdgeCopy := E^;
  V1 := FSelEdgeV1;
  V2 := FSelEdgeV2;

  // remove edge V1->V2
  DeleteEdge(V1, V2, FMainList);

  // add reverse edge V2->V1
  EdgeCopy.Directed := True;
  EdgeCopy.Vert1    := V2;
  EdgeCopy.Vert2    := V1;
  AddEdge(V2, V1, EdgeCopy, FMainList, True);

  // update selected edge tracking
  FSelEdgeV1 := V2;
  FSelEdgeV2 := V1;

  // re-highlight the flipped edge
  E := GetSelectedEdge;
  if E <> nil then
    E^.Highlighted := True;

  LblEDir.Caption := IntToStr(V2) + ' → ' + IntToStr(V1);

  FModified := True;
  Redraw;
  end;
  end;
end;

{ ===== Collapsing / expanding panels ===== }

procedure TMainForm.BtnToggleLClick(Sender: TObject);
begin
  // panels overlay the canvas — PaintBox1 size and FOffsetX are unaffected
  PanelLeft.Visible  := not PanelLeft.Visible;
  PanelGripL.Visible := True;  { grip is always visible }
  if PanelLeft.Visible then
  begin
    // grip sits at the right edge of the panel
    PanelGripL.Left    := PanelLeft.Left + PanelLeft.Width;
    BtnToggleL.Caption := #9668;   { ◄ collapse }
  end
  else
  begin
    // panel is hidden — move grip to the form's left edge
    PanelGripL.Left    := 0;
    BtnToggleL.Caption := #9658;  { ► expand }
  end;
end;

procedure TMainForm.BtnToggleRClick(Sender: TObject);
begin
  PanelRight.Visible := not PanelRight.Visible;
  PanelGripR.Visible := True;
  if PanelRight.Visible then
  begin
    // grip sits at the left edge of the right panel
    PanelGripR.Left    := PanelRight.Left - PanelGripR.Width;
    BtnToggleR.Caption := #9658;   { ► collapse }
  end
  else
  begin
    // panel is hidden — move grip to the form's right edge
    PanelGripR.Left    := ClientWidth - PanelGripR.Width;
    BtnToggleR.Caption := #9668;  { ◄ expand }
  end;
end;

procedure TMainForm.BtnToggleBClick(Sender: TObject);
begin
  PanelStep.Visible := not PanelStep.Visible;
  if PanelStep.Visible then
    BtnToggleB.Caption := #9660 + ' ' + #1064#1072#1075#1080' '#1072#1083#1075#1086#1088#1080#1090#1084#1072
  else
    BtnToggleB.Caption := #9650 + ' ' + #1064#1072#1075#1080' '#1072#1083#1075#1086#1088#1080#1090#1084#1072;
  Redraw;
end;

{ ===== Run algorithm ===== }

procedure TMainForm.BtnRunClick(Sender: TObject);
var
  StartN, FinN: Integer;
begin
  if (CbxFrom.ItemIndex < 0) or (CbxTo.ItemIndex < 0) then
    ShowMessage('Выберите начальную и конечную вершины.')
  else
  begin
  StartN := Integer(CbxFrom.Items.Objects[CbxFrom.ItemIndex]);
  FinN   := Integer(CbxTo.Items.Objects[CbxTo.ItemIndex]);
  if StartN = FinN then
    ShowMessage('Начальная и конечная вершины совпадают.')
  else
  begin

  FreeWays(FWays);
  FSteps   := nil;
  FStepIdx := -1;
  ClearSel;

  case CbxAlgo.ItemIndex of
    0:
    begin
      Dijkstra(StartN, FinN, FMainList, FWays, FSteps);
      PanelStep.Visible := True;
      BtnToggleB.Caption := #9660' '#1064#1072#1075#1080' '#1072#1083#1075#1086#1088#1080#1090#1084#1072;
      FStepIdx := 0;
      ShowStep(0);
    end;
    1:
    begin
      DFS(StartN, FinN, FMainList, FWays);
      PanelStep.Visible := False;
      BtnToggleB.Caption := #9650' '#1064#1072#1075#1080' '#1072#1083#1075#1086#1088#1080#1090#1084#1072;
    end;
    2:
    begin
      BFS(StartN, FinN, FMainList, FWays);
      PanelStep.Visible := False;
      BtnToggleB.Caption := #9650' '#1064#1072#1075#1080' '#1072#1083#1075#1086#1088#1080#1090#1084#1072;
    end;
  end;

  ShowWays;
  Redraw;
  end;
  end;
end;

procedure TMainForm.ShowWays;
var
  i   : Integer;
  Str : string;
begin
  MemoResults.Clear;
  if Length(FWays) = 0 then
    MemoResults.Lines.Add('Путей не найдено.')
  else
  begin
    MemoResults.Lines.Add('Найдено путей: ' + IntToStr(Length(FWays)));
    MemoResults.Lines.Add('');
    for i := 0 to High(FWays) do
    begin
      Str := IntToStr(i + 1) + '. ' + WayFromStack(FWays[i].Path);
      Str := Str + '  [вес: ' + IntToStr(FWays[i].Len) + ']';
      MemoResults.Lines.Add(Str);
    end;
  end;
end;

{ ===== Sorting ===== }

procedure TMainForm.BtnSortAscClick(Sender: TObject);
var
  N: Integer;
begin
  N := Length(FWays);
  if N >= 2 then
  begin
    QuickSortWaysByLength(FWays, 0, N - 1);
    ShowWays;
    HighlightPath(FMainList, FWays[0].Path);
    Redraw;
  end;
end;

procedure TMainForm.BtnSortDescClick(Sender: TObject);
var
  N, i : Integer;
  Tmp  : TWay;
begin
  N := Length(FWays);
  if N >= 2 then
  begin
    QuickSortWaysByLength(FWays, 0, N - 1);
    for i := 0 to (N div 2) - 1 do
    begin
      Tmp             := FWays[i];
      FWays[i]        := FWays[N - 1 - i];
      FWays[N - 1 - i] := Tmp;
    end;
    ShowWays;
    HighlightPath(FMainList, FWays[0].Path);
    Redraw;
  end;
end;

{ ===== Step-by-step visualisation ===== }

procedure TMainForm.ShowStep(Idx: Integer);
var
  Step : TDijkstraStep;
  N, i : Integer;
begin
  if (Idx >= 0) and (Idx < Length(FSteps)) then
  begin
  Step := FSteps[Idx];

  LblStep.Caption := 'Шаг ' + IntToStr(Idx + 1) +
    ' из ' + IntToStr(Length(FSteps));
  MemoStep.Text := Step.Description;

  N := Length(Step.VertexNames);
  GridDist.ColCount := N + 1;
  GridDist.RowCount := 2;
  GridDist.FixedCols := 1;
  GridDist.FixedRows := 1;
  GridDist.Cells[0, 0] := 'Верш.';
  GridDist.Cells[0, 1] := 'Dist';
  for i := 0 to N - 1 do
  begin
    GridDist.Cells[i + 1, 0] := IntToStr(Step.VertexNames[i]);
    if Step.Distances[i] = -1 then
      GridDist.Cells[i + 1, 1] := '∞'
    else
      GridDist.Cells[i + 1, 1] := IntToStr(Step.Distances[i]);
  end;

  HighlightStep(FMainList, Step);
  Redraw;
  end;
end;

procedure TMainForm.BtnPrevClick(Sender: TObject);
begin
  if FStepIdx > 0 then
  begin
    Dec(FStepIdx);
    ShowStep(FStepIdx);
  end;
end;

procedure TMainForm.BtnNextClick(Sender: TObject);
begin
  if FStepIdx < Length(FSteps) - 1 then
  begin
    Inc(FStepIdx);
    ShowStep(FStepIdx);
  end;
end;

procedure TMainForm.BtnPlayClick(Sender: TObject);
begin
  if Length(FSteps) > 0 then
  begin
    FStepIdx       := 0;
    Timer1.Enabled := True;
  end;
end;

procedure TMainForm.Timer1Timer(Sender: TObject);
begin
  if FStepIdx < Length(FSteps) - 1 then
  begin
    Inc(FStepIdx);
    ShowStep(FStepIdx);
  end
  else
    Timer1.Enabled := False;
end;

{ ===== Undo / Redo ===== }

procedure TMainForm.SaveSnapshot;
var
  Snap    : TGraphSnapshot;
  VCount  : Integer;
  ECount  : Integer;
  CurList : PList;
  CurNode : PNode;
  i, k    : Integer;
begin
  // collect vertices
  VCount := GetVertexCount(FMainList);
  SetLength(Snap.Verts, VCount);
  i := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    Snap.Verts[i] := CurList^.Vertex^;
    Inc(i);
    CurList := CurList^.Next;
  end;
  // collect unique edges
  ECount := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      if CurNode^.Edge^.Directed or
         (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
        Inc(ECount);
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
  SetLength(Snap.Edges, ECount);
  i := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      if CurNode^.Edge^.Directed or
         (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
      begin
        Snap.Edges[i] := CurNode^.Edge^;
        Inc(i);
      end;
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
  // push snapshot at position 0, shifting existing entries (proper assignment for managed types)
  if Length(FUndoStack) >= MAX_UNDO then
    SetLength(FUndoStack, MAX_UNDO)
  else
    SetLength(FUndoStack, Length(FUndoStack) + 1);
  for k := High(FUndoStack) downto 1 do
    FUndoStack[k] := FUndoStack[k - 1];
  FUndoStack[0] := Snap;
  FRedoStack := nil;
end;

procedure TMainForm.RestoreSnapshot(const Snap: TGraphSnapshot);
var
  i     : Integer;
  V     : TVertex;
  E     : TEdge;
  MaxN  : Integer;
begin
  ClearList(FMainList);
  MaxN := 0;
  for i := 0 to High(Snap.Verts) do
  begin
    V := Snap.Verts[i];
    AddVertex(FMainList, V);
    if V.Name > MaxN then MaxN := V.Name;
  end;
  for i := 0 to High(Snap.Edges) do
  begin
    E := Snap.Edges[i];
    AddEdge(E.Vert1, E.Vert2, E, FMainList, E.Directed);
  end;
  FNextName := MaxN + 1;
  FModified := True;
  RefreshCbx;
  Redraw;
end;

procedure TMainForm.MnuUndoClick(Sender: TObject);
var
  Target  : TGraphSnapshot;
  Current : TGraphSnapshot;
  i       : Integer;
  CurList : PList;
  CurNode : PNode;
  VCount  : Integer;
  ECount  : Integer;
begin
  if Length(FUndoStack) = 0 then Exit;
  // capture current state without modifying stacks
  VCount := GetVertexCount(FMainList);
  SetLength(Current.Verts, VCount);
  i := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    Current.Verts[i] := CurList^.Vertex^;
    Inc(i);
    CurList := CurList^.Next;
  end;
  ECount := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      if CurNode^.Edge^.Directed or (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
        Inc(ECount);
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
  SetLength(Current.Edges, ECount);
  i := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      if CurNode^.Edge^.Directed or (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
      begin
        Current.Edges[i] := CurNode^.Edge^;
        Inc(i);
      end;
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
  // push current to redo
  SetLength(FRedoStack, Length(FRedoStack) + 1);
  for i := High(FRedoStack) downto 1 do
    FRedoStack[i] := FRedoStack[i - 1];
  FRedoStack[0] := Current;
  // pop target from undo
  Target := FUndoStack[0];
  for i := 0 to Length(FUndoStack) - 2 do
    FUndoStack[i] := FUndoStack[i + 1];
  SetLength(FUndoStack, Length(FUndoStack) - 1);
  RestoreSnapshot(Target);
end;

procedure TMainForm.MnuRedoClick(Sender: TObject);
var
  Target  : TGraphSnapshot;
  Current : TGraphSnapshot;
  i       : Integer;
  CurList : PList;
  CurNode : PNode;
  VCount  : Integer;
  ECount  : Integer;
begin
  if Length(FRedoStack) = 0 then Exit;
  // capture current state without modifying stacks
  VCount := GetVertexCount(FMainList);
  SetLength(Current.Verts, VCount);
  i := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    Current.Verts[i] := CurList^.Vertex^;
    Inc(i);
    CurList := CurList^.Next;
  end;
  ECount := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      if CurNode^.Edge^.Directed or (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
        Inc(ECount);
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
  SetLength(Current.Edges, ECount);
  i := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      if CurNode^.Edge^.Directed or (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
      begin
        Current.Edges[i] := CurNode^.Edge^;
        Inc(i);
      end;
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
  // push current to undo (without clearing redo)
  if Length(FUndoStack) >= MAX_UNDO then
    SetLength(FUndoStack, MAX_UNDO)
  else
    SetLength(FUndoStack, Length(FUndoStack) + 1);
  for i := High(FUndoStack) downto 1 do
    FUndoStack[i] := FUndoStack[i - 1];
  FUndoStack[0] := Current;
  // pop target from redo
  Target := FRedoStack[0];
  for i := 0 to Length(FRedoStack) - 2 do
    FRedoStack[i] := FRedoStack[i + 1];
  SetLength(FRedoStack, Length(FRedoStack) - 1);
  RestoreSnapshot(Target);
end;

{ ===== Select all / delete selected ===== }

procedure TMainForm.SelectAll;
var
  Cur: PList;
begin
  Cur := FMainList;
  while Cur <> nil do
  begin
    Cur^.Vertex^.Selected := True;
    Cur := Cur^.Next;
  end;
  SetMode(emSelect);
  Redraw;
end;

procedure TMainForm.DeleteSelected;
var
  Names : array of Integer;
  Count : Integer;
  Cur   : PList;
  i     : Integer;
begin
  Count := 0;
  Cur := FMainList;
  while Cur <> nil do
  begin
    if Cur^.Vertex^.Selected then Inc(Count);
    Cur := Cur^.Next;
  end;
  if Count = 0 then Exit;
  SaveSnapshot;
  SetLength(Names, Count);
  i := 0;
  Cur := FMainList;
  while Cur <> nil do
  begin
    if Cur^.Vertex^.Selected then
    begin
      Names[i] := Cur^.Vertex^.Name;
      Inc(i);
    end;
    Cur := Cur^.Next;
  end;
  for i := 0 to Count - 1 do
    DeleteVertex(Names[i], FMainList);
  FModified := True;
  RefreshCbx;
  Redraw;
end;

procedure TMainForm.MnuSelectAllClick(Sender: TObject);
begin
  SelectAll;
end;

procedure TMainForm.MnuDeleteSelectedClick(Sender: TObject);
begin
  DeleteSelected;
end;

{ ===== Insert topology ===== }

procedure TMainForm.InsertTopology(TopoType, N: Integer);
var
  CX, CY    : Integer;
  VisLeft   : Integer;
  VisRight  : Integer;
  VisBottom : Integer;
  SX, SY    : Integer;
  R         : Integer;
  Angle     : Double;
  i, j      : Integer;
  FirstName : Integer;
  V         : TVertex;
  E         : TEdge;
begin
  SaveSnapshot;
  { Bounds of visible canvas (side panels overlay PaintBox1; bottom panels are below it) }
  VisLeft   := 0;
  VisRight  := PaintBox1.Width;
  VisBottom := PaintBox1.Height;
  if PanelLeft.Visible  then VisLeft  := Max(VisLeft,  PanelLeft.Left  + PanelLeft.Width);
  if PanelGripL.Visible then VisLeft  := Max(VisLeft,  PanelGripL.Left + PanelGripL.Width);
  if PanelRight.Visible then VisRight := Min(VisRight, PanelRight.Left);
  if PanelGripR.Visible then VisRight := Min(VisRight, PanelGripR.Left);
  SX := (VisLeft + VisRight) div 2;
  SY := VisBottom div 2;
  CX := Round((SX - FOffsetX) / FZoom);
  CY := Round((SY - FOffsetY) / FZoom);
  R  := 150;
  FirstName := FNextName;
  FillChar(V, SizeOf(V), 0);
  V.BackColor   := clWhite;
  V.BorderColor := clBlack;
  V.TextColor   := clBlack;
  V.Size        := DEF_SIZE;
  V.BorderSize  := DEF_BORDER;
  FillChar(E, SizeOf(E), 0);
  E.Weight    := 1;
  E.BackColor := clBlack;
  E.TextColor := clBlack;
  E.Directed  := False;
  case TopoType of
    0: // chain
    begin
      for i := 0 to N - 1 do
      begin
        V.Name := FNextName;
        V.X    := CX - ((N - 1) * 80) div 2 + i * 80;
        V.Y    := CY;
        AddVertex(FMainList, V);
        Inc(FNextName);
      end;
      for i := 0 to N - 2 do
      begin
        E.Vert1 := FirstName + i;
        E.Vert2 := FirstName + i + 1;
        AddEdge(E.Vert1, E.Vert2, E, FMainList, False);
      end;
    end;
    1: // cycle
    begin
      for i := 0 to N - 1 do
      begin
        Angle  := 2 * Pi * i / N - Pi / 2;
        V.Name := FNextName;
        V.X    := CX + Round(R * Cos(Angle));
        V.Y    := CY + Round(R * Sin(Angle));
        AddVertex(FMainList, V);
        Inc(FNextName);
      end;
      for i := 0 to N - 1 do
      begin
        E.Vert1 := FirstName + i;
        E.Vert2 := FirstName + (i + 1) mod N;
        AddEdge(E.Vert1, E.Vert2, E, FMainList, False);
      end;
    end;
    2: // complete K_n
    begin
      for i := 0 to N - 1 do
      begin
        Angle  := 2 * Pi * i / N - Pi / 2;
        V.Name := FNextName;
        V.X    := CX + Round(R * Cos(Angle));
        V.Y    := CY + Round(R * Sin(Angle));
        AddVertex(FMainList, V);
        Inc(FNextName);
      end;
      for i := 0 to N - 2 do
        for j := i + 1 to N - 1 do
        begin
          E.Vert1 := FirstName + i;
          E.Vert2 := FirstName + j;
          AddEdge(E.Vert1, E.Vert2, E, FMainList, False);
        end;
    end;
    3: // star
    begin
      V.Name := FNextName;
      V.X    := CX;
      V.Y    := CY;
      AddVertex(FMainList, V);
      Inc(FNextName);
      for i := 0 to N - 1 do
      begin
        Angle  := 2 * Pi * i / N - Pi / 2;
        V.Name := FNextName;
        V.X    := CX + Round(R * Cos(Angle));
        V.Y    := CY + Round(R * Sin(Angle));
        AddVertex(FMainList, V);
        E.Vert1 := FirstName;
        E.Vert2 := FNextName;
        AddEdge(E.Vert1, E.Vert2, E, FMainList, False);
        Inc(FNextName);
      end;
    end;
  end;
  FModified := True;
  RefreshCbx;
  Redraw;
end;

procedure TMainForm.MnuInsChainClick(Sender: TObject);
var
  S : string;
  N : Integer;
begin
  S := InputBox(#1062#1077#1087#1086#1095#1082#1072,
    #1050#1086#1083#1080#1095#1077#1089#1090#1074#1086' '#1074#1077#1088#1096#1080#1085' (2..15):', '4');
  if S = '' then Exit;
  N := StrToIntDef(S, 0);
  if (N < 2) or (N > 15) then
  begin
    ShowMessage(#1047#1085#1072#1095#1077#1085#1080#1077' '#1076#1086#1083#1078#1085#1086' '#1073#1099#1090#1100' '#1086#1090' 2 '#1076#1086' 15.');
    Exit;
  end;
  InsertTopology(0, N);
end;

procedure TMainForm.MnuInsCycleClick(Sender: TObject);
var
  S : string;
  N : Integer;
begin
  S := InputBox(#1062#1080#1082#1083,
    #1050#1086#1083#1080#1095#1077#1089#1090#1074#1086' '#1074#1077#1088#1096#1080#1085' (2..15):', '5');
  if S = '' then Exit;
  N := StrToIntDef(S, 0);
  if (N < 2) or (N > 15) then
  begin
    ShowMessage(#1047#1085#1072#1095#1077#1085#1080#1077' '#1076#1086#1083#1078#1085#1086' '#1073#1099#1090#1100' '#1086#1090' 2 '#1076#1086' 15.');
    Exit;
  end;
  InsertTopology(1, N);
end;

procedure TMainForm.MnuInsCompleteClick(Sender: TObject);
var
  S : string;
  N : Integer;
begin
  S := InputBox('K_n',
    #1050#1086#1083#1080#1095#1077#1089#1090#1074#1086' '#1074#1077#1088#1096#1080#1085' (2..10):', '4');
  if S = '' then Exit;
  N := StrToIntDef(S, 0);
  if (N < 2) or (N > 10) then
  begin
    ShowMessage(#1047#1085#1072#1095#1077#1085#1080#1077' '#1076#1086#1083#1078#1085#1086' '#1073#1099#1090#1100' '#1086#1090' 2 '#1076#1086' 10.');
    Exit;
  end;
  InsertTopology(2, N);
end;

procedure TMainForm.MnuInsStarClick(Sender: TObject);
var
  S : string;
  N : Integer;
begin
  S := InputBox(#1047#1074#1077#1079#1076#1072,
    #1050#1086#1083#1080#1095#1077#1089#1090#1074#1086' '#1083#1080#1089#1090#1100#1077#1074' (2..15):', '5');
  if S = '' then Exit;
  N := StrToIntDef(S, 0);
  if (N < 2) or (N > 15) then
  begin
    ShowMessage(#1047#1085#1072#1095#1077#1085#1080#1077' '#1076#1086#1083#1078#1085#1086' '#1073#1099#1090#1100' '#1086#1090' 2 '#1076#1086' 15.');
    Exit;
  end;
  InsertTopology(3, N);
end;

{ ===== Analysis ===== }

procedure TMainForm.ShowStats;
var
  VCount, ECount : Integer;
  CurList        : PList;
  CurNode        : PNode;
  DirCount       : Integer;
  TotalDeg       : Integer;
  Density        : Double;
  Msg            : string;
begin
  VCount := GetVertexCount(FMainList);
  if VCount = 0 then
  begin
    ShowMessage(#1043#1088#1072#1092' '#1087#1091#1089#1090'.');
    Exit;
  end;
  ECount   := 0;
  DirCount := 0;
  TotalDeg := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      if CurNode^.Edge^.Directed or
         (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
      begin
        Inc(ECount);
        if CurNode^.Edge^.Directed then Inc(DirCount);
      end;
      Inc(TotalDeg);
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
  if VCount > 1 then
    Density := ECount / (VCount * (VCount - 1) / 2)
  else
    Density := 0;
  Msg :=
    #1042#1077#1088#1096#1080#1085': '       + IntToStr(VCount) + #13#10 +
    #1056#1077#1073#1077#1088': '            + IntToStr(ECount) + #13#10 +
    #1054#1088#1080#1077#1085#1090': '       + IntToStr(DirCount) + #13#10 +
    #1055#1083#1086#1090#1085#1086#1089#1090#1100': ' + FormatFloat('0.00', Density) + #13#10 +
    #1057#1088#1077#1076#1085#1103#1103' '#1089#1090#1077#1087#1077#1085#1100': ';
  if VCount > 0 then
    Msg := Msg + FormatFloat('0.00', TotalDeg / VCount)
  else
    Msg := Msg + '0';
  ShowMessage(Msg);
end;

procedure TMainForm.CheckConnectivity;
var
  VCount   : Integer;
  Names    : array of Integer;
  Stack    : array of Integer;
  Top      : Integer;
  i, j     : Integer;
  CurList  : PList;
  CurNode  : PNode;
  StartIdx : Integer;
  Found    : Boolean;
  CompCount: Integer;
  Visited  : array of Boolean;
begin
  VCount := GetVertexCount(FMainList);
  if VCount = 0 then
  begin
    ShowMessage(#1043#1088#1072#1092' '#1087#1091#1089#1090'.');
    Exit;
  end;
  SetLength(Names,   VCount);
  SetLength(Visited, VCount);
  i := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    Names[i]   := CurList^.Vertex^.Name;
    Visited[i] := False;
    Inc(i);
    CurList := CurList^.Next;
  end;
  CompCount := 0;
  SetLength(Stack, VCount + 1);
  // count components via iterative DFS
  for StartIdx := 0 to VCount - 1 do
  begin
    if Visited[StartIdx] then Continue;
    Inc(CompCount);
    Top      := 0;
    Stack[0] := StartIdx;
    Top      := 1;
    while Top > 0 do
    begin
      Dec(Top);
      i := Stack[Top];
      if Visited[i] then Continue;
      Visited[i] := True;
      CurList := FindVertexInList(FMainList, Names[i]);
      if CurList <> nil then
      begin
        CurNode := CurList^.Head;
        while CurNode <> nil do
        begin
          Found := False;
          for j := 0 to VCount - 1 do
            if Names[j] = CurNode^.Vertex^.Name then
            begin
              if not Visited[j] then
              begin
                Stack[Top] := j;
                Inc(Top);
              end;
              Found := True;
              Break;
            end;
          if not Found then ; // edge to unknown vertex — ignore
          CurNode := CurNode^.Next;
        end;
      end;
    end;
  end;
  if CompCount = 1 then
    ShowMessage(#1043#1088#1072#1092' '#1089#1074#1103#1079#1085#1099#1081'.')
  else
    ShowMessage(#1043#1088#1072#1092' '#1085#1077#1089#1074#1103#1079#1085#1099#1081' (' +
      IntToStr(CompCount) + ' '#1082#1086#1084#1087#1086#1085#1077#1085#1090 + ').');
end;

procedure TMainForm.DetectCycles;
type
  TColor3 = (clW, clG, clB);
var
  VCount   : Integer;
  Names    : array of Integer;
  Color3   : array of TColor3;
  Parent   : array of Integer;
  HasCycle : Boolean;
  i        : Integer;
  CurList2 : PList;

  procedure DFSVisit(Idx: Integer);
  var
    CurNode : PNode;
    CurList : PList;
    j       : Integer;
  begin
    Color3[Idx] := clG;
    CurList := FindVertexInList(FMainList, Names[Idx]);
    if CurList <> nil then
    begin
      CurNode := CurList^.Head;
      while CurNode <> nil do
      begin
        for j := 0 to VCount - 1 do
          if Names[j] = CurNode^.Vertex^.Name then
          begin
            if Color3[j] = clG then
              HasCycle := True
            else if Color3[j] = clW then
            begin
              Parent[j] := Idx;
              DFSVisit(j);
            end;
            Break;
          end;
        CurNode := CurNode^.Next;
      end;
    end;
    Color3[Idx] := clB;
  end;

begin
  VCount := GetVertexCount(FMainList);
  if VCount = 0 then
  begin
    ShowMessage(#1043#1088#1072#1092' '#1087#1091#1089#1090'.');
    Exit;
  end;
  SetLength(Names,  VCount);
  SetLength(Color3, VCount);
  SetLength(Parent, VCount);
  HasCycle := False;
  i := 0;
  CurList2 := FMainList;
  while CurList2 <> nil do
  begin
    Names[i]  := CurList2^.Vertex^.Name;
    Color3[i] := clW;
    Parent[i] := -1;
    Inc(i);
    CurList2 := CurList2^.Next;
  end;
  for i := 0 to VCount - 1 do
    if Color3[i] = clW then
      DFSVisit(i);
  if HasCycle then
    ShowMessage(#1043#1088#1072#1092' '#1089#1086#1076#1077#1088#1078#1080#1090' '#1094#1080#1082#1083'.')
  else
    ShowMessage(#1043#1088#1072#1092' '#1085#1077' '#1089#1086#1076#1077#1088#1078#1080#1090' '#1094#1080#1082#1083#1086#1074'.');
end;

procedure TMainForm.FindMST;
type
  TEdgeRec = record
    V1, V2, W : Integer;
  end;
var
  Edges    : array of TEdgeRec;
  ECount   : Integer;
  CurList  : PList;
  CurNode  : PNode;
  VCount   : Integer;
  Names    : array of Integer;
  Parent   : array of Integer;
  i, j     : Integer;
  Tmp      : TEdgeRec;
  TotalW   : Integer;
  MSTCount : Integer;
  V1Idx,V2Idx : Integer;

  function Find(x: Integer): Integer;
  begin
    while Parent[x] <> x do
    begin
      Parent[x] := Parent[Parent[x]];
      x := Parent[x];
    end;
    Result := x;
  end;

  procedure Union(a, b: Integer);
  begin
    Parent[Find(a)] := Find(b);
  end;

begin
  VCount := GetVertexCount(FMainList);
  if VCount = 0 then
  begin
    ShowMessage(#1043#1088#1072#1092' '#1087#1091#1089#1090'.');
    Exit;
  end;
  // collect edges
  ECount := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      if (not CurNode^.Edge^.Directed) and
         (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
        Inc(ECount);
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
  if ECount = 0 then
  begin
    ShowMessage(#1053#1077#1090' '#1085#1077#1086#1088#1080#1077#1085#1090#1080#1088#1086#1074#1072#1085#1085#1099#1093' '#1088#1077#1073#1077#1088'.');
    Exit;
  end;
  SetLength(Edges, ECount);
  i := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      if (not CurNode^.Edge^.Directed) and
         (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
      begin
        Edges[i].V1 := CurList^.Vertex^.Name;
        Edges[i].V2 := CurNode^.Vertex^.Name;
        Edges[i].W  := CurNode^.Edge^.Weight;
        Inc(i);
      end;
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
  // insertion sort by weight
  for i := 1 to ECount - 1 do
  begin
    Tmp := Edges[i];
    j := i - 1;
    while (j >= 0) and (Edges[j].W > Tmp.W) do
    begin
      Edges[j + 1] := Edges[j];
      Dec(j);
    end;
    Edges[j + 1] := Tmp;
  end;
  // build name->index map
  SetLength(Names, VCount);
  SetLength(Parent, VCount);
  j := 0;
  CurList := FMainList;
  while CurList <> nil do
  begin
    Names[j]  := CurList^.Vertex^.Name;
    Parent[j] := j;
    Inc(j);
    CurList := CurList^.Next;
  end;
  // reset highlights
  ResetHighlighted(FMainList);
  // Kruskal
  TotalW   := 0;
  MSTCount := 0;
  for i := 0 to ECount - 1 do
  begin
    V1Idx := -1; V2Idx := -1;
    for j := 0 to VCount - 1 do
    begin
      if Names[j] = Edges[i].V1 then V1Idx := j;
      if Names[j] = Edges[i].V2 then V2Idx := j;
    end;
    if (V1Idx < 0) or (V2Idx < 0) then Continue;
    if Find(V1Idx) <> Find(V2Idx) then
    begin
      Union(V1Idx, V2Idx);
      Inc(TotalW, Edges[i].W);
      Inc(MSTCount);
      // highlight edge
      CurList := FindVertexInList(FMainList, Edges[i].V1);
      if CurList <> nil then
      begin
        CurNode := CurList^.Head;
        while CurNode <> nil do
        begin
          if CurNode^.Vertex^.Name = Edges[i].V2 then
          begin
            CurNode^.Edge^.Highlighted := True;
            Break;
          end;
          CurNode := CurNode^.Next;
        end;
      end;
    end;
  end;
  Redraw;
  if MSTCount = VCount - 1 then
    ShowMessage(#1052#1054#1044' '#1087#1086#1089#1090#1088#1086#1077#1085'. '#1057#1091#1084#1084#1072' '#1074#1077#1089#1086#1074': ' + IntToStr(TotalW))
  else
    ShowMessage(#1043#1088#1072#1092' '#1085#1077#1089#1074#1103#1079#1085#1099#1081' — '#1052#1054#1044' '#1085#1077' '#1089#1091#1097#1077#1089#1090#1074#1091#1077#1090'.');
end;

procedure TMainForm.MnuStatsClick(Sender: TObject);        begin ShowStats;          end;
procedure TMainForm.MnuConnectivityClick(Sender: TObject); begin CheckConnectivity;  end;
procedure TMainForm.MnuCyclesClick(Sender: TObject);       begin DetectCycles;       end;
procedure TMainForm.MnuMSTClick(Sender: TObject);          begin FindMST;            end;

{ ===== View — fit / reset / themes / bg colour ===== }

procedure TMainForm.FitGraph;
var
  CurList       : PList;
  MinX, MaxX    : Integer;
  MinY, MaxY    : Integer;
  GW, GH        : Integer;
  PW, PH        : Integer;
  ZX, ZY        : Double;
  Pad           : Integer;
begin
  if GetVertexCount(FMainList) = 0 then Exit;
  Pad := 40;
  MinX := MaxInt; MaxX := -MaxInt;
  MinY := MaxInt; MaxY := -MaxInt;
  CurList := FMainList;
  while CurList <> nil do
  begin
    if CurList^.Vertex^.X < MinX then MinX := CurList^.Vertex^.X;
    if CurList^.Vertex^.X > MaxX then MaxX := CurList^.Vertex^.X;
    if CurList^.Vertex^.Y < MinY then MinY := CurList^.Vertex^.Y;
    if CurList^.Vertex^.Y > MaxY then MaxY := CurList^.Vertex^.Y;
    CurList := CurList^.Next;
  end;
  GW := MaxX - MinX;
  GH := MaxY - MinY;
  PW := PaintBox1.Width  - 2 * Pad;
  PH := PaintBox1.Height - 2 * Pad;
  if (GW <= 0) or (GH <= 0) then
  begin
    FZoom    := 1.0;
    FOffsetX := PaintBox1.Width  div 2 - Round(((MinX + MaxX) div 2) * FZoom);
    FOffsetY := PaintBox1.Height div 2 - Round(((MinY + MaxY) div 2) * FZoom);
  end
  else
  begin
    ZX := PW / GW;
    ZY := PH / GH;
    FZoom    := Min(Min(ZX, ZY), 8.0);
    if FZoom < 0.1 then FZoom := 0.1;
    FOffsetX := Round(PaintBox1.Width  / 2 - ((MinX + MaxX) / 2) * FZoom);
    FOffsetY := Round(PaintBox1.Height / 2 - ((MinY + MaxY) / 2) * FZoom);
  end;
  UpdateZoomStatus;
  Redraw;
end;

procedure TMainForm.CenterGraph;
var
  CurList    : PList;
  MinX, MaxX : Integer;
  MinY, MaxY : Integer;
begin
  if GetVertexCount(FMainList) = 0 then Exit;
  MinX := MaxInt; MaxX := -MaxInt;
  MinY := MaxInt; MaxY := -MaxInt;
  CurList := FMainList;
  while CurList <> nil do
  begin
    if CurList^.Vertex^.X < MinX then MinX := CurList^.Vertex^.X;
    if CurList^.Vertex^.X > MaxX then MaxX := CurList^.Vertex^.X;
    if CurList^.Vertex^.Y < MinY then MinY := CurList^.Vertex^.Y;
    if CurList^.Vertex^.Y > MaxY then MaxY := CurList^.Vertex^.Y;
    CurList := CurList^.Next;
  end;
  FZoom    := 1.0;
  FOffsetX := PaintBox1.Width  div 2 - (MinX + MaxX) div 2;
  FOffsetY := PaintBox1.Height div 2 - (MinY + MaxY) div 2;
  UpdateZoomStatus;
  Redraw;
end;

procedure TMainForm.MnuFitGraphClick(Sender: TObject);
begin
  FitGraph;
end;

procedure TMainForm.MnuResetZoomClick(Sender: TObject);
begin
  FZoom    := 1.0;
  FOffsetX := 0;
  FOffsetY := 0;
  UpdateZoomStatus;
  Redraw;
end;

procedure TMainForm.ApplyTheme(Idx: Integer);
type
  TThemeEntry = record
    Bg, VFill, VBorder, Edge: TColor;
  end;
const
  Themes: array[0..3] of TThemeEntry = (
    (Bg: clWhite;            VFill: clWhite;         VBorder: clBlack;        Edge: clBlack),
    (Bg: $001E1E1E;          VFill: $00503C3C;        VBorder: $00C896C8;      Edge: $00C8C8B4),
    (Bg: $00FFF5F0;          VFill: $00D7781E;        VBorder: $009E4600;      Edge: $009E4600),
    (Bg: $00F0FFF0;          VFill: $00509632;        VBorder: $00326414;      Edge: $00326414)
  );
var
  CurList : PList;
  CurNode : PNode;
  T       : TThemeEntry;
begin
  T := Themes[Idx];
  FBgColor := T.Bg;
  CurList := FMainList;
  while CurList <> nil do
  begin
    CurList^.Vertex^.BackColor   := T.VFill;
    CurList^.Vertex^.BorderColor := T.VBorder;
    CurList^.Vertex^.TextColor   := T.VBorder;
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      CurNode^.Edge^.BackColor := T.Edge;
      CurNode^.Edge^.TextColor := T.Edge;
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
  FModified := True;
  Redraw;
end;

procedure TMainForm.MnuThemeClassicClick(Sender: TObject); begin ApplyTheme(0); end;
procedure TMainForm.MnuThemeDarkClick(Sender: TObject);    begin ApplyTheme(1); end;
procedure TMainForm.MnuThemeBlueClick(Sender: TObject);    begin ApplyTheme(2); end;
procedure TMainForm.MnuThemeGreenClick(Sender: TObject);   begin ApplyTheme(3); end;

procedure TMainForm.MnuBgColorClick(Sender: TObject);
begin
  DlgBgColor.Color := FBgColor;
  if DlgBgColor.Execute then
  begin
    FBgColor  := DlgBgColor.Color;
    FModified := True;
    Redraw;
  end;
end;

{ ===== Touchpad gestures ===== }

procedure TMainForm.WMGesture(var Msg: TMessage);
const
  GID_ZOOM  = 3;
  GID_PAN   = 4;
  GF_BEGIN  = $0001;
  GF_END    = $0004;
var
  GI     : TGestureInfo;
  Factor : Double;
  P      : TPoint;
  DX, DY : Integer;
begin
  FillChar(GI, SizeOf(GI), 0);
  GI.cbSize := SizeOf(GI);
  if GetGestureInfo(Msg.LParam, @GI) then
    case GI.dwID of
      GID_ZOOM:
      begin
        if (GI.dwFlags and GF_BEGIN) <> 0 then
          FGestureZoomDist := GI.ullArguments
        else if (FGestureZoomDist > 0) and (GI.ullArguments > 0) then
        begin
          Factor := Double(GI.ullArguments) / Double(FGestureZoomDist);
          FGestureZoomDist := GI.ullArguments;
          if (Factor > 0.05) and (Factor < 20.0) then
          begin
            P := PaintBox1.ScreenToClient(
                   Point(GI.ptsLocationX, GI.ptsLocationY));
            ZoomAt(P.X, P.Y, Factor);
          end;
        end;
        if (GI.dwFlags and GF_END) <> 0 then
          FGestureZoomDist := 0;
      end;
      GID_PAN:
      begin
        if (GI.dwFlags and GF_BEGIN) <> 0 then
        begin
          FPanGestureX := GI.ptsLocationX;
          FPanGestureY := GI.ptsLocationY;
        end
        else
        begin
          DX := GI.ptsLocationX - FPanGestureX;
          DY := GI.ptsLocationY - FPanGestureY;
          FPanGestureX := GI.ptsLocationX;
          FPanGestureY := GI.ptsLocationY;
          if (DX <> 0) or (DY <> 0) then
          begin
            FOffsetX := FOffsetX + DX;
            FOffsetY := FOffsetY + DY;
            DrawGraph(FBuffer, FMainList, PaintBox1.Width, PaintBox1.Height,
                      FZoom, FOffsetX, FOffsetY, FShowGrid, FBgColor);
            DrawBuffer;
          end;
        end;
      end;
    end;
  CloseGestureInfoHandle(Msg.LParam);
  Msg.Result := 0;
end;

procedure TMainForm.AppMessage(var Msg: TMsg; var Handled: Boolean);
var
  Delta    : SmallInt;
  ClientPos: TPoint;
begin
  { Intercept WM_MOUSEHWHEEL at application level — VCL does not forward it
    to the form the way it does for WM_MOUSEWHEEL. }
  if Msg.message <> $020E then Exit;
  Delta     := SmallInt(Msg.wParam shr 16);
  ClientPos := PaintBox1.ScreenToClient(Msg.pt);
  if PtInRect(PaintBox1.ClientRect, ClientPos) then
  begin
    FOffsetX := FOffsetX - Round(Delta / 120.0 * 60);
    DrawGraph(FBuffer, FMainList, PaintBox1.Width, PaintBox1.Height,
              FZoom, FOffsetX, FOffsetY, FShowGrid, FBgColor);
    DrawBuffer;
    Handled := True;
  end;
end;

end.
