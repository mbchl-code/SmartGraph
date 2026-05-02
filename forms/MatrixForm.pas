unit MatrixForm;

// Form that displays the adjacency matrix and the incidence matrix of the graph.

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms,
  Grids, StdCtrls, ComCtrls, GraphTypes, GraphList, ExtCtrls;

type
  TMatrixWindow = class(TForm)
    PageControl1 : TPageControl;   // tab control for switching between matrices
    TabAdj       : TTabSheet;      // adjacency matrix tab
    TabInc       : TTabSheet;      // incidence matrix tab
    GridAdj      : TStringGrid;    // grid displaying the adjacency matrix
    GridInc      : TStringGrid;    // grid displaying the incidence matrix
    BtnClose     : TButton;
    procedure BtnCloseClick(Sender: TObject);
    procedure FormCreate(Sender: TObject);
  private
    // Fill GridAdj with the adjacency matrix built from MainList
    { Rows and columns correspond to vertices; cell [i,j] shows the edge weight
      between vertex i and vertex j, or 0 if no edge exists. }
    procedure FillAdjacencyMatrix(MainList: PList);

    // Fill GridInc with the incidence matrix built from MainList
    { Rows correspond to vertices, columns to unique edges.  Cell value is 1
      for undirected incidence, -1 for the outgoing end of a directed edge,
      and 1 for the incoming end. }
    procedure FillIncidenceMatrix(MainList: PList);
  public
    // Populate both matrices and show the form modally
    procedure ShowMatrices(MainList: PList);
  end;

var
  MatrixWindow: TMatrixWindow;

implementation

{$R *.dfm}

procedure TMatrixWindow.FormCreate(Sender: TObject);
begin
  Caption  := 'Graph matrices';
  Width    := 700;
  Height   := 450;
  Position := poScreenCenter;
end;

procedure TMatrixWindow.BtnCloseClick(Sender: TObject);
begin
  Close;
end;

// Fill GridAdj with the adjacency matrix
{ Collects vertex names into an array, fills the grid with zeros, then
  iterates all sub-lists to place each edge weight at the correct cell.
  The column index for a neighbour is found by scanning the name array. }
procedure TMatrixWindow.FillAdjacencyMatrix(MainList: PList);
var
  Verts   : array of Integer; // vertex names in list order
  N       : Integer;
  i, j, k : Integer;
  CurList : PList;
  CurNode : PNode;
  Cur2    : PList;
begin
  N := GetVertexCount(MainList);
  SetLength(Verts, N);

  // collect vertex names
  CurList := MainList;
  i := 0;
  while CurList <> nil do
  begin
    Verts[i] := CurList^.Vertex^.Name;
    Inc(i);
    CurList := CurList^.Next;
  end;

  GridAdj.ColCount        := N + 1;
  GridAdj.RowCount        := N + 1;
  GridAdj.FixedCols       := 1;
  GridAdj.FixedRows       := 1;
  GridAdj.DefaultColWidth  := 40;
  GridAdj.DefaultRowHeight := 22;

  // write row/column headers
  GridAdj.Cells[0, 0] := '';
  for i := 0 to N - 1 do
  begin
    GridAdj.Cells[i + 1, 0] := IntToStr(Verts[i]);
    GridAdj.Cells[0, i + 1] := IntToStr(Verts[i]);
  end;

  // initialise all cells to zero
  for i := 0 to N - 1 do
    for j := 0 to N - 1 do
      GridAdj.Cells[j + 1, i + 1] := '0';

  // fill in edge weights
  CurList := MainList;
  i := 0;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      // find the column index of the neighbour vertex
      k    := 0;
      Cur2 := MainList;
      while (Cur2 <> nil) and (Cur2^.Vertex^.Name <> CurNode^.Vertex^.Name) do
      begin
        Inc(k);
        Cur2 := Cur2^.Next;
      end;
      if Cur2 <> nil then
        GridAdj.Cells[k + 1, i + 1] := IntToStr(CurNode^.Edge^.Weight);
      CurNode := CurNode^.Next;
    end;
    Inc(i);
    CurList := CurList^.Next;
  end;
end;

// Fill GridInc with the incidence matrix
{ Collects vertex names and unique edge endpoints into arrays, initialises
  the grid to zeros, then assigns +1 / -1 / 1 according to incidence type.
  Shows "No edges" if the graph has no edges. }
procedure TMatrixWindow.FillIncidenceMatrix(MainList: PList);
var
  Verts   : array of Integer;  // vertex names
  NVerts  : Integer;
  EdgeV1  : array of Integer;  // first endpoint of each unique edge
  EdgeV2  : array of Integer;  // second endpoint of each unique edge
  EdgeDir : array of Boolean;  // directed flag for each unique edge
  NEdges  : Integer;
  CurList : PList;
  CurNode : PNode;
  i, j    : Integer;
begin
  NVerts := GetVertexCount(MainList);
  NEdges := GetEdgeCount(MainList);
  SetLength(Verts,   NVerts);
  SetLength(EdgeV1,  NEdges);
  SetLength(EdgeV2,  NEdges);
  SetLength(EdgeDir, NEdges);

  // collect vertex names
  CurList := MainList;
  i := 0;
  while CurList <> nil do
  begin
    Verts[i] := CurList^.Vertex^.Name;
    Inc(i);
    CurList := CurList^.Next;
  end;

  // collect unique edges
  j := 0;
  CurList := MainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      if CurNode^.Edge^.Directed or
         (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
      begin
        EdgeV1[j]  := CurList^.Vertex^.Name;
        EdgeV2[j]  := CurNode^.Vertex^.Name;
        EdgeDir[j] := CurNode^.Edge^.Directed;
        Inc(j);
      end;
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;

  if NEdges = 0 then
  begin
    GridInc.ColCount := 2;
    GridInc.RowCount := 2;
    GridInc.Cells[1, 0] := 'No edges';
  end
  else
  begin
    GridInc.ColCount        := NEdges + 1;
    GridInc.RowCount        := NVerts + 1;
    GridInc.FixedCols       := 1;
    GridInc.FixedRows       := 1;
    GridInc.DefaultColWidth  := 40;
    GridInc.DefaultRowHeight := 22;

    // write headers
    GridInc.Cells[0, 0] := '';
    for i := 0 to NVerts - 1 do
      GridInc.Cells[0, i + 1] := IntToStr(Verts[i]);
    for j := 0 to NEdges - 1 do
      GridInc.Cells[j + 1, 0] := 'e' + IntToStr(j + 1);

    // initialise all cells to zero
    for i := 0 to NVerts - 1 do
      for j := 0 to NEdges - 1 do
        GridInc.Cells[j + 1, i + 1] := '0';

    // fill incidence values
    for j := 0 to NEdges - 1 do
    begin
      for i := 0 to NVerts - 1 do
      begin
        if Verts[i] = EdgeV1[j] then
        begin
          if EdgeDir[j] then
            GridInc.Cells[j + 1, i + 1] := '-1' // outgoing end of directed edge
          else
            GridInc.Cells[j + 1, i + 1] := '1';
        end
        else if Verts[i] = EdgeV2[j] then
          GridInc.Cells[j + 1, i + 1] := '1'; // incoming end / undirected
      end;
    end;
  end;
end;

// Populate both matrices and show the form modally
procedure TMatrixWindow.ShowMatrices(MainList: PList);
begin
  FillAdjacencyMatrix(MainList);
  FillIncidenceMatrix(MainList);
  ShowModal;
end;

end.
