unit GraphDraw;

// Graph rendering with double buffering, hit-testing, and path/step highlighting.

interface

uses
  Vcl.Graphics, GraphTypes, GraphList, Math, SysUtils, Windows, System.Types;

const
  ARROW_SIZE      = 10;          // Arrowhead leg length in world units
  ARROW_ANGLE_DEG = 25;          // Half-angle of the arrowhead in degrees
  HIGHLIGHT_COLOR = $000080FF;   // Orange colour used for selected/highlighted elements

// Render the full graph into Buffer with edges drawn below vertices
{ Clears the bitmap to white, optionally draws the coordinate grid,
  then draws every edge followed by every vertex using the current zoom
  and pan offsets. }
procedure DrawGraph(Buffer: Vcl.Graphics.TBitmap; MainList: PList;
  CanvasWidth, CanvasHeight: Integer; Zoom: Double; OffsetX, OffsetY: Integer;
  ShowGrid: Boolean = False; BgColor: TColor = clWhite);

// Draw a single vertex onto Canvas
{ Converts world coordinates to screen, draws the circle with its border,
  then centres the label (Title if set, otherwise Name) inside the circle. }
procedure DrawVertex(Canvas: TCanvas; V: PVertex; Selected: Boolean;
  Zoom: Double; OffsetX, OffsetY: Integer);

// Draw a single edge (line + optional arrowhead + weight label) onto Canvas
{ Offsets the line endpoints to the vertex borders, draws the line, adds a
  two-line arrowhead for directed edges, and places the weight label
  perpendicular to the edge midpoint. }
procedure DrawEdge(Canvas: TCanvas; V1, V2: PVertex; E: PEdge; Highlighted: Boolean;
  Zoom: Double; OffsetX, OffsetY: Integer);

// Return the vertex whose circle contains the world point (X, Y)
{ Scans the main list; returns the first vertex whose Euclidean distance
  from (X, Y) does not exceed its radius, or nil if none. }
function FindVertexAt(MainList: PList; X, Y: Integer): PVertex;

// Return whether the world point (X, Y) is within Tolerance pixels of an edge
{ Iterates all unique edges and tests distance from the point to the edge
  segment; on the first match fills V1Name / V2Name and returns True. }
function FindEdgeAt(MainList: PList; X, Y, Tolerance: Integer;
  out V1Name, V2Name: Integer): Boolean;

// Highlight all edges and vertices that form the given path
{ Resets all highlights first, then sets Highlighted on each edge and
  Selected on each vertex along the path. }
procedure HighlightPath(MainList: PList; Path: PStack);

// Apply the visual state for one Dijkstra step to the graph
{ Resets all highlights, selects the current vertex, and highlights the
  edge being relaxed (if any). }
procedure HighlightStep(MainList: PList; const Step: TDijkstraStep);

implementation

// Compute the perpendicular distance from point (Px, Py) to segment (X1,Y1)-(X2,Y2)
{ For a zero-length segment returns the point-to-point distance.
  Otherwise projects the point onto the segment, clamps t to [0,1],
  and returns the distance to the nearest point on the segment. }
function DistPointToSegment(Px, Py, X1, Y1, X2, Y2: Integer): Double;
var
  dx, dy, t: Double;
begin
  dx := X2 - X1;
  dy := Y2 - Y1;
  if (dx = 0) and (dy = 0) then
    Result := Sqrt(Sqr(Px - X1) + Sqr(Py - Y1)) // degenerate segment
  else
  begin
    t := ((Px - X1) * dx + (Py - Y1) * dy) / (dx * dx + dy * dy);
    if t < 0 then t := 0; // clamp to segment start
    if t > 1 then t := 1; // clamp to segment end
    Result := Sqrt(Sqr(Px - X1 - t * dx) + Sqr(Py - Y1 - t * dy));
  end;
end;

// Draw a single edge onto Canvas
{ World coordinates are converted to screen coordinates using Zoom and offsets.
  The line is trimmed by the vertex radii so it starts/ends at the circle
  borders.  For directed edges two arrowhead lines are added at the endpoint.
  The weight label is offset perpendicularly to avoid overlapping the line. }
procedure DrawEdge(Canvas: TCanvas; V1, V2: PVertex; E: PEdge; Highlighted: Boolean;
  Zoom: Double; OffsetX, OffsetY: Integer);
var
  X1, Y1, X2, Y2  : Integer;  // screen coordinates of vertex centres
  Angle            : Double;
  EndX, EndY       : Integer;
  StartX, StartY   : Integer;
  ArrowX1, ArrowY1 : Integer;
  ArrowX2, ArrowY2 : Integer;
  MidX, MidY       : Integer;
  Ang1, Ang2       : Double;
  WeightStr        : string;
  OldColor         : TColor;
  OldWidth         : Integer;
  ArrowSz          : Integer;  // scaled arrowhead size
  PenW             : Integer;  // scaled pen width
  R1, R2           : Integer;  // scaled vertex radii
begin
  // convert world coordinates to screen
  X1 := Round(V1^.X * Zoom) + OffsetX;
  Y1 := Round(V1^.Y * Zoom) + OffsetY;
  X2 := Round(V2^.X * Zoom) + OffsetX;
  Y2 := Round(V2^.Y * Zoom) + OffsetY;
  R1      := Max(1, Round(V1^.Size   * Zoom));
  R2      := Max(1, Round(V2^.Size   * Zoom));
  ArrowSz := Max(5, Round(ARROW_SIZE * Zoom));
  PenW    := Max(1, Round(2          * Zoom));

  Angle  := ArcTan2(Y2 - Y1, X2 - X1);
  StartX := X1 + Round(R1 * Cos(Angle)); // trim start to V1 border
  StartY := Y1 + Round(R1 * Sin(Angle));
  EndX   := X2 - Round(R2 * Cos(Angle)); // trim end to V2 border
  EndY   := Y2 - Round(R2 * Sin(Angle));

  OldColor := Canvas.Pen.Color;
  OldWidth := Canvas.Pen.Width;

  if Highlighted then
    Canvas.Pen.Color := HIGHLIGHT_COLOR
  else
    Canvas.Pen.Color := E^.BackColor;
  Canvas.Pen.Width := PenW;

  Canvas.MoveTo(StartX, StartY);
  Canvas.LineTo(EndX,   EndY);

  if E^.Directed then // draw arrowhead at the destination end
  begin
    Ang1    := Angle + DegToRad(180 + ARROW_ANGLE_DEG);
    Ang2    := Angle - DegToRad(ARROW_ANGLE_DEG);
    ArrowX1 := EndX + Round(ArrowSz * Cos(Ang1));
    ArrowY1 := EndY + Round(ArrowSz * Sin(Ang1));
    ArrowX2 := EndX + Round(ArrowSz * Cos(Ang2));
    ArrowY2 := EndY + Round(ArrowSz * Sin(Ang2));
    Canvas.MoveTo(EndX, EndY);  Canvas.LineTo(ArrowX1, ArrowY1);
    Canvas.MoveTo(EndX, EndY);  Canvas.LineTo(ArrowX2, ArrowY2);
  end;

  // draw weight label offset perpendicularly from the midpoint
  MidX      := (X1 + X2) div 2;
  MidY      := (Y1 + Y2) div 2;
  WeightStr := IntToStr(E^.Weight);
  Canvas.Brush.Style := bsClear;
  Canvas.Font.Color  := E^.TextColor;
  Canvas.Font.Size   := Max(6, Round(9 * Zoom));
  Canvas.Font.Style  := [];
  Canvas.TextOut(MidX - Canvas.TextWidth(WeightStr)  div 2
                   + Round(-Sin(Angle) * Max(10, Round(12 * Zoom))),
                 MidY - Canvas.TextHeight(WeightStr) div 2
                   + Round( Cos(Angle) * Max(10, Round(12 * Zoom))),
                 WeightStr);

  Canvas.Pen.Color := OldColor;
  Canvas.Pen.Width := OldWidth;
end;

// Draw a single vertex onto Canvas
{ Draws a filled circle; uses HIGHLIGHT_COLOR for the border when selected.
  Displays Title if set, otherwise the integer Name. }
procedure DrawVertex(Canvas: TCanvas; V: PVertex; Selected: Boolean;
  Zoom: Double; OffsetX, OffsetY: Integer);
var
  CX, CY, R : Integer;
  NameStr   : string;
  BorderW   : Integer;
begin
  // convert world coordinates to screen
  CX      := Round(V^.X          * Zoom) + OffsetX;
  CY      := Round(V^.Y          * Zoom) + OffsetY;
  R       := Max(1, Round(V^.Size       * Zoom));
  BorderW := Max(1, Round(V^.BorderSize * Zoom));

  Canvas.Pen.Width := BorderW;
  if Selected then
    Canvas.Pen.Color := HIGHLIGHT_COLOR
  else
    Canvas.Pen.Color := V^.BorderColor;

  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := V^.BackColor;
  Canvas.Ellipse(CX - R, CY - R, CX + R, CY + R);

  if V^.Title <> '' then
    NameStr := V^.Title   // user-defined label takes priority
  else
    NameStr := IntToStr(V^.Name);
  Canvas.Brush.Style := bsClear;
  Canvas.Font.Color  := V^.TextColor;
  Canvas.Font.Size   := Max(6, Round(10 * Zoom));
  Canvas.Font.Style  := [fsBold];
  Canvas.TextOut(CX - Canvas.TextWidth(NameStr)  div 2,
                 CY - Canvas.TextHeight(NameStr) div 2,
                 NameStr);
  Canvas.Pen.Width := 1;
end;

// Draw the coordinate grid onto the canvas
{ Computes a world-space grid step that produces at least MIN_PX pixels
  between lines, then draws vertical and vertical lines; axis lines use
  a slightly darker colour. }
procedure DrawGrid(C: TCanvas; CanvasWidth, CanvasHeight: Integer;
  Zoom: Double; OffsetX, OffsetY: Integer);
const
  BASE_STEP = 50; // base grid spacing in world units
  MIN_PX    = 18; // minimum on-screen spacing in pixels
var
  GridColor, AxisColor : TColor;
  Step                 : Integer;
  WX, WY               : Integer;
  SX, SY               : Integer;
  OldStyle             : TPenStyle;
  OldColor             : TColor;
  OldWidth             : Integer;
begin
  GridColor := $00CCCCCC; // light grey lines
  AxisColor := $00AAAAAA; // slightly darker axis lines

  Step := BASE_STEP;
  while Round(Step * Zoom) < MIN_PX do
    Step := Step * 2; // double step until lines are far enough apart

  OldStyle := C.Pen.Style;
  OldColor := C.Pen.Color;
  OldWidth := C.Pen.Width;
  C.Pen.Style := psSolid;
  C.Pen.Width := 1;

  // vertical lines
  WX := Floor((0 - OffsetX) / Zoom / Step) * Step;
  repeat
    SX := Round(WX * Zoom) + OffsetX;
    if (SX >= 0) and (SX <= CanvasWidth) then
    begin
      C.Pen.Color := IfThen(WX = 0, AxisColor, GridColor);
      C.MoveTo(SX, 0);
      C.LineTo(SX, CanvasHeight);
    end;
    Inc(WX, Step);
  until SX > CanvasWidth;

  // horizontal lines
  WY := Floor((0 - OffsetY) / Zoom / Step) * Step;
  repeat
    SY := Round(WY * Zoom) + OffsetY;
    if (SY >= 0) and (SY <= CanvasHeight) then
    begin
      C.Pen.Color := IfThen(WY = 0, AxisColor, GridColor);
      C.MoveTo(0, SY);
      C.LineTo(CanvasWidth, SY);
    end;
    Inc(WY, Step);
  until SY > CanvasHeight;

  C.Pen.Style := OldStyle;
  C.Pen.Color := OldColor;
  C.Pen.Width := OldWidth;
end;

// Render the full graph into Buffer
{ Resizes the bitmap, fills it white, draws the optional grid, then draws
  edges (before vertices so vertices appear on top). }
procedure DrawGraph(Buffer: Vcl.Graphics.TBitmap; MainList: PList;
  CanvasWidth, CanvasHeight: Integer; Zoom: Double; OffsetX, OffsetY: Integer;
  ShowGrid: Boolean = False; BgColor: TColor = clWhite);
var
  CurList : PList;
  CurNode : PNode;
  C       : TCanvas;
begin
  Buffer.Width  := CanvasWidth;
  Buffer.Height := CanvasHeight;
  C := Buffer.Canvas;

  C.Brush.Color := BgColor;
  C.Brush.Style := bsSolid;
  C.FillRect(Rect(0, 0, CanvasWidth, CanvasHeight));

  if ShowGrid then
    DrawGrid(C, CanvasWidth, CanvasHeight, Zoom, OffsetX, OffsetY);

  // draw edges first so vertices render on top
  CurList := MainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      if CurNode^.Edge^.Directed or
         (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
        DrawEdge(C, CurList^.Vertex, CurNode^.Vertex,
          CurNode^.Edge, CurNode^.Edge^.Highlighted, Zoom, OffsetX, OffsetY);
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;

  // draw vertices on top of edges
  CurList := MainList;
  while CurList <> nil do
  begin
    DrawVertex(C, CurList^.Vertex, CurList^.Vertex^.Selected, Zoom, OffsetX, OffsetY);
    CurList := CurList^.Next;
  end;
end;

// Return the vertex whose circle contains the world point (X, Y)
{ Uses Euclidean distance; returns the first match or nil. }
function FindVertexAt(MainList: PList; X, Y: Integer): PVertex;
var
  Cur : PList;
begin
  Result := nil;
  Cur := MainList;
  while (Cur <> nil) and (Result = nil) do
  begin
    if Sqrt(Sqr(X - Cur^.Vertex^.X) + Sqr(Y - Cur^.Vertex^.Y))
       <= Cur^.Vertex^.Size then
      Result := Cur^.Vertex;
    Cur := Cur^.Next;
  end;
end;

// Return whether the world point (X, Y) is within Tolerance pixels of an edge
{ Only tests each unique edge once (directed or lower-name-first for undirected).
  Fills V1Name and V2Name on the first edge found. }
function FindEdgeAt(MainList: PList; X, Y, Tolerance: Integer;
  out V1Name, V2Name: Integer): Boolean;
var
  CurList : PList;
  CurNode : PNode;
begin
  Result := False;
  CurList := MainList;
  while (CurList <> nil) and (not Result) do
  begin
    CurNode := CurList^.Head;
    while (CurNode <> nil) and (not Result) do
    begin
      if CurNode^.Edge^.Directed or
         (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
      begin
        if DistPointToSegment(X, Y,
             CurList^.Vertex^.X, CurList^.Vertex^.Y,
             CurNode^.Vertex^.X, CurNode^.Vertex^.Y) <= Tolerance then
        begin
          V1Name := CurList^.Vertex^.Name;
          V2Name := CurNode^.Vertex^.Name;
          Result := True;
        end;
      end;
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
end;

// Highlight all edges and vertices that form the given path
{ Resets all highlights, extracts vertex names from the stack, highlights
  each consecutive edge, then marks each vertex as selected. }
procedure HighlightPath(MainList: PList; Path: PStack);
var
  Nodes    : array of Integer;
  Count, i : Integer;
  Cur      : PStack;
  CurList  : PList;
  CurNode  : PNode;
begin
  ResetHighlighted(MainList);
  ResetVisited(MainList);
  if Path <> nil then
  begin
    Count := 0;
    Cur := Path;
    while Cur <> nil do
    begin
      Inc(Count);
      Cur := Cur^.Next;
    end;
    SetLength(Nodes, Count);
    Cur := Path;
    i := 0;
    while Cur <> nil do
    begin
      Nodes[i] := Cur^.Vertex^.Name;
      Inc(i);
      Cur := Cur^.Next;
    end;

    // highlight edges: stack bottom -> top (source -> destination)
    for i := Count - 1 downto 1 do
    begin
      CurList := FindVertexInList(MainList, Nodes[i]);
      if CurList <> nil then
      begin
        CurNode := CurList^.Head;
        while (CurNode <> nil) and (CurNode^.Vertex^.Name <> Nodes[i - 1]) do
          CurNode := CurNode^.Next;
        if CurNode <> nil then
          CurNode^.Edge^.Highlighted := True;
      end;
    end;

    // mark path vertices as selected
    for i := 0 to Count - 1 do
    begin
      CurList := FindVertexInList(MainList, Nodes[i]);
      if CurList <> nil then
        CurList^.Vertex^.Selected := True;
    end;
  end;
end;

// Apply the visual state for one Dijkstra step to the graph
{ Resets all highlights and vertex selections, then selects the current
  vertex and highlights the edge being relaxed if EdgeFrom/EdgeTo are valid. }
procedure HighlightStep(MainList: PList; const Step: TDijkstraStep);
var
  CurList : PList;
  CurNode : PNode;
begin
  ResetHighlighted(MainList);
  ResetVisited(MainList);
  // deselect all vertices
  CurList := MainList;
  while CurList <> nil do
  begin
    CurList^.Vertex^.Selected := False;
    CurList := CurList^.Next;
  end;

  if Step.CurrentVertex >= 0 then // select the vertex being processed
  begin
    CurList := FindVertexInList(MainList, Step.CurrentVertex);
    if CurList <> nil then
      CurList^.Vertex^.Selected := True;
  end;

  if (Step.EdgeFrom >= 0) and (Step.EdgeTo >= 0) then // highlight relaxed edge
  begin
    CurList := FindVertexInList(MainList, Step.EdgeFrom);
    if CurList <> nil then
    begin
      CurNode := CurList^.Head;
      while (CurNode <> nil) and (CurNode^.Vertex^.Name <> Step.EdgeTo) do
        CurNode := CurNode^.Next;
      if CurNode <> nil then
        CurNode^.Edge^.Highlighted := True;
    end;
  end;
end;

end.
