unit GraphFile;

// Graph persistence: typed binary files (.vert / .edge), BMP export,
// About.txt reading, and Excel OLE import/export.

interface

uses
  GraphTypes, GraphList, Graphics, SysUtils, Classes, Dialogs, ComObj;

// Save the adjacency list to a pair of typed binary files
{ Writes every vertex record to BaseName.vert and every unique edge record
  to BaseName.edge.  Uses the IsUsed flag to avoid writing undirected edges
  twice. }
procedure SaveListToFile(MainList: PList; const BaseName: string);

// Load an adjacency list from a pair of typed binary files
{ Clears the current list, reads all vertex records from BaseName.vert,
  then reads all edge records from BaseName.edge and rebuilds the graph. }
procedure CreateFromFile(var MainList: PList; const BaseName: string);

// Save the current graph bitmap to a BMP file
procedure SaveGraphAsBmp(Buffer: TBitmap; const FileName: string);

// Read the contents of About.txt and return it as a string
{ Returns an error message string if the file does not exist. }
function ReadAboutFile(const FileName: string): string;

// Export the graph to an Excel workbook via OLE Automation
{ Creates two worksheets: Vertices and Edges.  Returns True on success.
  Shows an error message if Excel is not installed or an error occurs. }
function ExportToExcel(MainList: PList; const FileName: string): Boolean;

// Import a graph from an Excel workbook via OLE Automation
{ Reads the Vertices and Edges worksheets and rebuilds the adjacency list.
  Returns True on success.  Shows an error message on failure. }
function ImportFromExcel(var MainList: PList; const FileName: string): Boolean;

implementation

// Clear the IsUsed flag on every edge in the list
{ Used before saving to reset the deduplication state. }
procedure ResetIsUsed(MainList: PList);
var
  CurList : PList;
  CurNode : PNode;
begin
  CurList := MainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      CurNode^.Edge^.IsUsed := False;
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
end;

// Save the adjacency list to a pair of typed binary files
{ Iterates the list; writes each vertex, then writes each edge that has not
  been written yet (IsUsed = False).  For undirected edges also marks the
  reverse half-edge as used to prevent duplicate writes. }
procedure SaveListToFile(MainList: PList; const BaseName: string);
var
  FVert    : File of TVertex;
  FEdge    : File of TEdge;
  CurList  : PList;
  CurNode  : PNode;
  BackList : PList;
  BackNode : PNode;
  EdgeRec  : TEdge;
begin
  ResetIsUsed(MainList);
  AssignFile(FVert, BaseName + '.vert');
  AssignFile(FEdge, BaseName + '.edge');
  Rewrite(FVert);
  Rewrite(FEdge);
  try
    CurList := MainList;
    while CurList <> nil do
    begin
      Write(FVert, CurList^.Vertex^); // write vertex record
      CurNode := CurList^.Head;
      while CurNode <> nil do
      begin
        if not CurNode^.Edge^.IsUsed then
        begin
          EdgeRec := CurNode^.Edge^;
          Write(FEdge, EdgeRec);
          CurNode^.Edge^.IsUsed := True;
          if not CurNode^.Edge^.Directed then // mark reverse half-edge
          begin
            BackList := FindVertexInList(MainList, CurNode^.Vertex^.Name);
            if BackList <> nil then
            begin
              BackNode := BackList^.Head;
              while (BackNode <> nil) and
                    (BackNode^.Vertex^.Name <> CurList^.Vertex^.Name) do
                BackNode := BackNode^.Next;
              if BackNode <> nil then
                BackNode^.Edge^.IsUsed := True;
            end;
          end;
        end;
        CurNode := CurNode^.Next;
      end;
      CurList := CurList^.Next;
    end;
  finally
    CloseFile(FVert);
    CloseFile(FEdge);
  end;
end;

// Load an adjacency list from a pair of typed binary files
{ Clears MainList, reads vertices from .vert (resetting runtime flags),
  then reads edges from .edge and rebuilds the adjacency list. }
procedure CreateFromFile(var MainList: PList; const BaseName: string);
var
  FVert   : File of TVertex;
  FEdge   : File of TEdge;
  VertRec : TVertex;
  EdgeRec : TEdge;
begin
  ClearList(MainList);
  AssignFile(FVert, BaseName + '.vert');
  Reset(FVert);
  try
    while not Eof(FVert) do
    begin
      Read(FVert, VertRec);
      VertRec.Visited  := False; // reset runtime state after load
      VertRec.Selected := False;
      AddVertex(MainList, VertRec);
    end;
  finally
    CloseFile(FVert);
  end;
  AssignFile(FEdge, BaseName + '.edge');
  Reset(FEdge);
  try
    while not Eof(FEdge) do
    begin
      Read(FEdge, EdgeRec);
      EdgeRec.IsUsed      := False;
      EdgeRec.Highlighted := False;
      AddEdge(EdgeRec.Vert1, EdgeRec.Vert2, EdgeRec, MainList, EdgeRec.Directed);
    end;
  finally
    CloseFile(FEdge);
  end;
end;

// Save the current graph bitmap to a BMP file
procedure SaveGraphAsBmp(Buffer: TBitmap; const FileName: string);
begin
  Buffer.SaveToFile(FileName);
end;

// Read the contents of About.txt and return it as a string
{ Returns a localised error string if the file is missing. }
function ReadAboutFile(const FileName: string): string;
var
  SL: TStringList;
begin
  Result := '';
  if not FileExists(FileName) then
    Result := 'File About.txt not found.'
  else
  begin
    SL := TStringList.Create;
    try
      SL.LoadFromFile(FileName);
      Result := SL.Text;
    finally
      SL.Free;
    end;
  end;
end;

// Export the graph to an Excel workbook via OLE Automation
{ Creates worksheets Vertices and Edges, fills them from the adjacency list,
  saves the workbook to FileName, then quits Excel.  If Excel is unavailable
  the outer except block reports the error; inner exceptions from the export
  itself are caught separately so Excel.Quit is always attempted. }
function ExportToExcel(MainList: PList; const FileName: string): Boolean;
var
  XL       : Variant;
  WB       : Variant;
  WSV      : Variant;
  WSE      : Variant;
  CurList  : PList;
  CurNode  : PNode;
  Row      : Integer;
begin
  Result := False;
  try
    XL := CreateOleObject('Excel.Application');
    try
      XL.Visible := False;
      WB := XL.Workbooks.Add;

      // write vertex sheet
      WSV := WB.Worksheets.Add;
      WSV.Name := 'Vertices';
      WSV.Cells[1,1] := 'Name';        WSV.Cells[1,2] := 'X';
      WSV.Cells[1,3] := 'Y';           WSV.Cells[1,4] := 'BackColor';
      WSV.Cells[1,5] := 'BorderColor'; WSV.Cells[1,6] := 'TextColor';
      WSV.Cells[1,7] := 'Size';        WSV.Cells[1,8] := 'BorderSize';
      Row := 2;
      CurList := MainList;
      while CurList <> nil do
      begin
        with CurList^.Vertex^ do
        begin
          WSV.Cells[Row,1] := Name;  WSV.Cells[Row,2] := X;
          WSV.Cells[Row,3] := Y;     WSV.Cells[Row,4] := ColorToString(BackColor);
          WSV.Cells[Row,5] := ColorToString(BorderColor);
          WSV.Cells[Row,6] := ColorToString(TextColor);
          WSV.Cells[Row,7] := Size;  WSV.Cells[Row,8] := BorderSize;
        end;
        Inc(Row);
        CurList := CurList^.Next;
      end;

      // write edge sheet (unique edges only)
      WSE := WB.Worksheets.Add;
      WSE.Name := 'Edges';
      WSE.Cells[1,1] := 'Vert1';     WSE.Cells[1,2] := 'Vert2';
      WSE.Cells[1,3] := 'Weight';    WSE.Cells[1,4] := 'BackColor';
      WSE.Cells[1,5] := 'TextColor'; WSE.Cells[1,6] := 'Directed';
      Row := 2;
      CurList := MainList;
      while CurList <> nil do
      begin
        CurNode := CurList^.Head;
        while CurNode <> nil do
        begin
          if CurNode^.Edge^.Directed or
             (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
          begin
            with CurNode^.Edge^ do
            begin
              WSE.Cells[Row,1] := Vert1;
              WSE.Cells[Row,2] := Vert2;
              WSE.Cells[Row,3] := Weight;
              WSE.Cells[Row,4] := ColorToString(BackColor);
              WSE.Cells[Row,5] := ColorToString(TextColor);
              WSE.Cells[Row,6] := BoolToStr(Directed, True);
            end;
            Inc(Row);
          end;
          CurNode := CurNode^.Next;
        end;
        CurList := CurList^.Next;
      end;

      WB.SaveAs(FileName);
      WB.Close(False);
      XL.Quit;
      Result := True;
    except
      on E: Exception do
      begin
        ShowMessage('Export error: ' + E.Message);
        try XL.Quit; except end;
      end;
    end;
  except
    ShowMessage('Microsoft Excel is not installed. Export unavailable.');
  end;
end;

// Import a graph from an Excel workbook via OLE Automation
{ Opens the workbook, reads the Vertices sheet row by row, then the Edges
  sheet, rebuilding the adjacency list.  If Excel is unavailable or the file
  is missing the procedure reports the error and returns False. }
function ImportFromExcel(var MainList: PList; const FileName: string): Boolean;
var
  XL      : Variant;
  WB      : Variant;
  WSV     : Variant;
  WSE     : Variant;
  Row     : Integer;
  LastRow : Integer;
  V       : TVertex;
  E       : TEdge;
begin
  Result := False;
  if not FileExists(FileName) then
    ShowMessage('File not found: ' + FileName)
  else
  begin
    try
      XL := CreateOleObject('Excel.Application');
      try
        XL.Visible := False;
        WB := XL.Workbooks.Open(FileName);
        ClearList(MainList);

        // read vertices
        WSV     := WB.Worksheets['Vertices'];
        LastRow := WSV.UsedRange.Rows.Count;
        for Row := 2 to LastRow do
        begin
          V.Name        := WSV.Cells[Row,1];
          V.X           := WSV.Cells[Row,2];
          V.Y           := WSV.Cells[Row,3];
          V.BackColor   := StringToColor(WSV.Cells[Row,4]);
          V.BorderColor := StringToColor(WSV.Cells[Row,5]);
          V.TextColor   := StringToColor(WSV.Cells[Row,6]);
          V.Size        := WSV.Cells[Row,7];
          V.BorderSize  := WSV.Cells[Row,8];
          V.Visited     := False;
          V.Selected    := False;
          AddVertex(MainList, V);
        end;

        // read edges
        WSE     := WB.Worksheets['Edges'];
        LastRow := WSE.UsedRange.Rows.Count;
        for Row := 2 to LastRow do
        begin
          E.Vert1       := WSE.Cells[Row,1];
          E.Vert2       := WSE.Cells[Row,2];
          E.Weight      := WSE.Cells[Row,3];
          E.BackColor   := StringToColor(WSE.Cells[Row,4]);
          E.TextColor   := StringToColor(WSE.Cells[Row,5]);
          E.Directed    := StrToBoolDef(WSE.Cells[Row,6], False);
          E.Highlighted := False;
          E.IsUsed      := False;
          AddEdge(E.Vert1, E.Vert2, E, MainList, E.Directed);
        end;

        WB.Close(False);
        XL.Quit;
        Result := True;
      except
        on E2: Exception do
        begin
          ShowMessage('Import error: ' + E2.Message);
          try XL.Quit; except end;
        end;
      end;
    except
      ShowMessage('Microsoft Excel is not installed. Import unavailable.');
    end;
  end;
end;

end.
