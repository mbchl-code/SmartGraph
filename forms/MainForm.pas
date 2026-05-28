unit MainForm;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Dialogs, Menus, ExtCtrls, StdCtrls, ComCtrls, Spin, Grids,
  GraphTypes, GraphList, GraphAlgorithms, GraphDraw, GraphFile,
  MatrixForm, AboutForm;

type
  TEditMode = (emAddVertex, emAddEdge, emDelVertex, emDelEdge, emMove, emSelect);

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
    MnuView      : TMenuItem;
    MnuGrid      : TMenuItem;
    MnuHelp      : TMenuItem;
    MnuAbout     : TMenuItem;

    { ---- Dialogs ---- }
    DlgOpen     : TOpenDialog;
    DlgSave     : TSaveDialog;
    DlgOpenXLS  : TOpenDialog;
    DlgSaveXLS  : TSaveDialog;
    DlgSaveBmp  : TSaveDialog;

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
    CbxVBack    : TColorBox;
    LblVBorder  : TLabel;
    CbxVBorder  : TColorBox;
    LblVText    : TLabel;
    CbxVText    : TColorBox;
    LblVLabel   : TLabel;
    EdtVLabel   : TEdit;
    GrpEdge     : TGroupBox;
    LblEWeight  : TLabel;
    SpnEWeight  : TSpinEdit;
    LblEColor   : TLabel;
    CbxEColor   : TColorBox;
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
  public
    procedure LoadFromPath(const BaseName: string);
  end;

var
  SMainForm: TMainForm;

implementation

uses StartForm;

{$R *.dfm}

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

  PanelStep.Visible := False;
  Timer1.Enabled    := False;
  Timer1.Interval   := 1000;

  { GrpEdge is overlaid on GrpVertex — pin its position in case the .dfm resource is stale }
  GrpEdge.Top  := GrpVertex.Top;
  GrpEdge.Left := GrpVertex.Left;

  SetMode(emAddVertex);
  Caption := 'SmartGraph';
end;

procedure TMainForm.FormDestroy(Sender: TObject);
begin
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
            FZoom, FOffsetX, FOffsetY, FShowGrid);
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
              FZoom, FOffsetX, FOffsetY, FShowGrid);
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
              FZoom, FOffsetX, FOffsetY, FShowGrid);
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
    Redraw;
  except
    on E: Exception do
      ShowMessage('Ошибка открытия: ' + E.Message);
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
    Ord('0'), VK_NUMPAD0:                              { Ctrl+0  / Ctrl+numpad0 }
    begin
      FZoom    := 1.0;
      FOffsetX := 0;
      FOffsetY := 0;
      UpdateZoomStatus;
      Redraw;
    end;
  end;
  end;
end;

procedure TMainForm.FormMouseWheel(Sender: TObject; Shift: TShiftState;
  WheelDelta: Integer; MousePos: TPoint; var Handled: Boolean);
var
  ClientPos: TPoint;
begin
  ClientPos := PaintBox1.ScreenToClient(MousePos);
  if PtInRect(PaintBox1.ClientRect, ClientPos) then
  begin
    if WheelDelta > 0 then
      ZoomAt(ClientPos.X, ClientPos.Y, 1.2)
    else
      ZoomAt(ClientPos.X, ClientPos.Y, 1 / 1.2);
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

end.
