unit GraphList;

// Operations on the graph adjacency list: add/remove vertices and edges, search, reset flags.

interface

uses
  GraphTypes, Graphics;

// Initialise an empty adjacency list
{ Sets MainList to nil. Must be called before any other list operation. }
procedure HeadCreate(var MainList: PList);

// Find the main-list entry for a vertex by its integer name
{ Traverses the main list until an entry whose Vertex.Name equals VertName is
  found; returns that entry, or nil if no such vertex exists. }
function FindVertexInList(const MainList: PList; VertName: Integer): PList;

// Check whether an edge exists between two vertices
{ Looks up Vert1 in the main list, then scans its sub-list for Vert2.
  Returns True if the edge is found, False otherwise. }
function ConnectedVertex(Vert1, Vert2: Integer; const MainList: PList): Boolean;

// Append a new vertex to the main adjacency list
{ Allocates a TVertex copy and a TList node, then links the node to the
  tail of MainList. }
procedure AddVertex(var MainList: PList; const Vertex: TVertex);

// Add one directed half-edge entry to a vertex sub-list
{ Writes edge data into NewEdge, creates a TNode pointing to Destination,
  and appends it to the tail of Source's sub-list. }
procedure AddSemiVertex(Source: PList; Destination: PVertex;
  const SemiEdge: TEdge; NewEdge: PEdge; Directed: Boolean);

// Insert an edge between two vertices in the adjacency list
{ Locates both endpoints; if both exist, adds a forward half-edge F->S.
  For undirected edges a reverse half-edge S->F is also added. }
procedure AddEdge(FVertex, SVertex: Integer; const Edge: TEdge;
  var MainList: PList; Oriented: Boolean);

// Remove one neighbour entry from a vertex sub-list
{ Scans Source's sub-list for the node matching DestName, unlinks it,
  and frees both the edge record and the node record. }
procedure DeleteSemiVertex(Source: PList; DestName: Integer);

// Remove an edge between two vertices from the adjacency list
{ Calls DeleteSemiVertex for each endpoint, handling both directed and
  undirected edge records. }
procedure DeleteEdge(FVertex, SVertex: Integer; var MainList: PList);

// Remove a vertex and all its incident edges from the adjacency list
{ First purges every reference to VertName from all other sub-lists,
  then locates and frees the vertex's own main-list entry together with
  its sub-list and vertex record. }
procedure DeleteVertex(VertName: Integer; var MainList: PList);

// Free all memory used by the adjacency list
{ Iterates the main list; for each entry frees every sub-list node and its
  edge record, then the vertex record and the list node itself.
  Sets MainList to nil when done. }
procedure ClearList(var MainList: PList);

// Update visual properties of a vertex in the list
{ Finds the vertex by name and overwrites its colour and size fields. }
procedure SetVertProperties(VertName: Integer; MainList: PList;
  BackColor, BorderColor, TextColor: TColor; Size, BorderSize: Integer);

// Update visual properties of an edge in the list
{ Finds the edge in both endpoints' sub-lists and updates colour and weight.
  The reverse entry is updated to keep undirected edges consistent. }
procedure SetEdgeProperties(Vert1, Vert2: Integer; MainList: PList;
  BackColor, TextColor: TColor; Weight: Integer);

// Clear the Visited flag on every vertex in the list
{ Traverses the main list and sets Visited := False for each vertex record. }
procedure ResetVisited(MainList: PList);

// Clear the Highlighted flag on every edge in the list
{ Traverses all sub-lists and sets Highlighted := False for each edge record. }
procedure ResetHighlighted(MainList: PList);

// Return the number of vertices in the adjacency list
{ Counts main-list entries by traversal. }
function GetVertexCount(MainList: PList): Integer;

// Return the number of unique edges in the adjacency list
{ Counts directed edges once and undirected edges once (from the lower-name
  vertex only) to avoid double-counting. }
function GetEdgeCount(MainList: PList): Integer;

implementation

// Initialise an empty adjacency list
{ Sets MainList to nil, marking the list as empty. }
procedure HeadCreate(var MainList: PList);
begin
  MainList := nil;
end;

// Find the main-list entry for a vertex by its integer name
{ Linear scan; stops as soon as the matching entry is found. }
function FindVertexInList(const MainList: PList; VertName: Integer): PList;
var
  Cur: PList;
begin
  Result := nil;
  Cur := MainList;
  while (Cur <> nil) and (Result = nil) do
  begin
    if Cur^.Vertex^.Name = VertName then
      Result := Cur;
    Cur := Cur^.Next;
  end;
end;

// Check whether an edge exists between two vertices
{ Locates Vert1, then scans its sub-list for Vert2. }
function ConnectedVertex(Vert1, Vert2: Integer; const MainList: PList): Boolean;
var
  ListNode: PList;
  SubNode : PNode;
begin
  Result := False;
  ListNode := FindVertexInList(MainList, Vert1);
  if ListNode <> nil then
  begin
    SubNode := ListNode^.Head;
    while (SubNode <> nil) and (not Result) do
    begin
      if SubNode^.Vertex^.Name = Vert2 then
        Result := True;
      SubNode := SubNode^.Next;
    end;
  end;
end;

// Append a new vertex to the main adjacency list
{ Allocates vertex and list-node records, then walks to the tail to append. }
procedure AddVertex(var MainList: PList; const Vertex: TVertex);
var
  NewListNode : PList;
  NewVert     : PVertex;
  Cur         : PList;
begin
  New(NewVert);      // allocate vertex record
  NewVert^ := Vertex;

  New(NewListNode);  // allocate list entry
  NewListNode^.Vertex := NewVert;
  NewListNode^.Head   := nil;
  NewListNode^.Next   := nil;

  // append to the tail of the main list
  if MainList = nil then
    MainList := NewListNode
  else
  begin
    Cur := MainList;
    while Cur^.Next <> nil do
      Cur := Cur^.Next;
    Cur^.Next := NewListNode;
  end;
end;

// Add one directed half-edge entry to a vertex sub-list
{ Fills the pre-allocated edge record, creates a sub-list node, appends it. }
procedure AddSemiVertex(Source: PList; Destination: PVertex;
  const SemiEdge: TEdge; NewEdge: PEdge; Directed: Boolean);
var
  NewNode : PNode;
  Cur     : PNode;
begin
  NewEdge^ := SemiEdge;          // copy edge data into the allocated record
  NewEdge^.Directed := Directed;

  New(NewNode);                  // create sub-list node
  NewNode^.Vertex := Destination;
  NewNode^.Edge   := NewEdge;
  NewNode^.Next   := nil;

  // append to the tail of the sub-list
  if Source^.Head = nil then
    Source^.Head := NewNode
  else
  begin
    Cur := Source^.Head;
    while Cur^.Next <> nil do
      Cur := Cur^.Next;
    Cur^.Next := NewNode;
  end;
end;

// Insert an edge between two vertices in the adjacency list
{ Adds F->S half-edge; for undirected graphs also adds S->F half-edge. }
procedure AddEdge(FVertex, SVertex: Integer; const Edge: TEdge;
  var MainList: PList; Oriented: Boolean);
var
  ListF  : PList;
  ListS  : PList;
  EdgeFS : PEdge;
  EdgeSF : PEdge;
begin
  ListF := FindVertexInList(MainList, FVertex);
  ListS := FindVertexInList(MainList, SVertex);
  if (ListF <> nil) and (ListS <> nil) then
  begin
    New(EdgeFS); // forward edge F->S
    AddSemiVertex(ListF, ListS^.Vertex, Edge, EdgeFS, Oriented);

    if not Oriented then
    begin
      New(EdgeSF); // reverse edge S->F for undirected graphs
      AddSemiVertex(ListS, ListF^.Vertex, Edge, EdgeSF, Oriented);
    end;
  end;
end;

// Remove one neighbour entry from a vertex sub-list
{ Walks the sub-list to find DestName, then unlinks and frees the node. }
procedure DeleteSemiVertex(Source: PList; DestName: Integer);
var
  Cur  : PNode;
  Prev : PNode;
begin
  Cur  := Source^.Head;
  Prev := nil;
  while (Cur <> nil) and (Cur^.Vertex^.Name <> DestName) do
  begin
    Prev := Cur;
    Cur  := Cur^.Next;
  end;
  if Cur <> nil then
  begin
    Dispose(Cur^.Edge); // free edge record
    if Prev = nil then
      Source^.Head := Cur^.Next
    else
      Prev^.Next := Cur^.Next;
    Dispose(Cur);       // free sub-list node
  end;
end;

// Remove an edge between two vertices from the adjacency list
{ Removes the half-edge from each endpoint's sub-list. }
procedure DeleteEdge(FVertex, SVertex: Integer; var MainList: PList);
var
  ListF : PList;
  ListS : PList;
begin
  ListF := FindVertexInList(MainList, FVertex);
  ListS := FindVertexInList(MainList, SVertex);
  if ListF <> nil then
    DeleteSemiVertex(ListF, SVertex);
  if ListS <> nil then
    DeleteSemiVertex(ListS, FVertex);
end;

// Remove a vertex and all its incident edges from the adjacency list
{ Two-pass deletion: first removes all references to VertName from other
  sub-lists, then frees the vertex's own entry with its sub-list. }
procedure DeleteVertex(VertName: Integer; var MainList: PList);
var
  Cur      : PList;
  Prev     : PList;
  SubNode  : PNode;
  NextNode : PNode;
  ToDelete : PList;
begin
  // pass 1: remove all edges leading to VertName from other sub-lists
  Cur := MainList;
  while Cur <> nil do
  begin
    if Cur^.Vertex^.Name <> VertName then
      DeleteSemiVertex(Cur, VertName);
    Cur := Cur^.Next;
  end;

  // pass 2: find and free the vertex's own main-list entry
  Cur  := MainList;
  Prev := nil;
  while (Cur <> nil) and (Cur^.Vertex^.Name <> VertName) do
  begin
    Prev := Cur;
    Cur  := Cur^.Next;
  end;
  if Cur <> nil then
  begin
    ToDelete := Cur;

    // free the sub-list
    SubNode := Cur^.Head;
    while SubNode <> nil do
    begin
      NextNode := SubNode^.Next;
      Dispose(SubNode^.Edge);
      Dispose(SubNode);
      SubNode := NextNode;
    end;

    Dispose(Cur^.Vertex); // free vertex record

    // unlink from main list
    if Prev = nil then
      MainList := Cur^.Next
    else
      Prev^.Next := Cur^.Next;

    Dispose(ToDelete);
  end;
end;

// Free all memory used by the adjacency list
{ Frees every sub-list node, edge, vertex record, and main-list node. }
procedure ClearList(var MainList: PList);
var
  CurList  : PList;
  NextList : PList;
  CurNode  : PNode;
  NextNode : PNode;
begin
  CurList := MainList;
  while CurList <> nil do
  begin
    // free sub-list
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      NextNode := CurNode^.Next;
      Dispose(CurNode^.Edge);
      Dispose(CurNode);
      CurNode := NextNode;
    end;
    Dispose(CurList^.Vertex); // free vertex record
    NextList := CurList^.Next;
    Dispose(CurList);
    CurList := NextList;
  end;
  MainList := nil;
end;

// Update visual properties of a vertex in the list
{ Locates the vertex by name and writes new colour and size values. }
procedure SetVertProperties(VertName: Integer; MainList: PList;
  BackColor, BorderColor, TextColor: TColor; Size, BorderSize: Integer);
var
  ListNode: PList;
begin
  ListNode := FindVertexInList(MainList, VertName);
  if ListNode <> nil then
  begin
    ListNode^.Vertex^.BackColor   := BackColor;
    ListNode^.Vertex^.BorderColor := BorderColor;
    ListNode^.Vertex^.TextColor   := TextColor;
    ListNode^.Vertex^.Size        := Size;
    ListNode^.Vertex^.BorderSize  := BorderSize;
  end;
end;

// Update visual properties of an edge in the list
{ Updates the edge in Vert1's sub-list and also in Vert2's sub-list so that
  both half-edges of an undirected edge stay in sync. }
procedure SetEdgeProperties(Vert1, Vert2: Integer; MainList: PList;
  BackColor, TextColor: TColor; Weight: Integer);
var
  ListNode : PList;
  SubNode  : PNode;
begin
  // update forward half-edge in Vert1's sub-list
  ListNode := FindVertexInList(MainList, Vert1);
  if ListNode <> nil then
  begin
    SubNode := ListNode^.Head;
    while (SubNode <> nil) and (SubNode^.Vertex^.Name <> Vert2) do
      SubNode := SubNode^.Next;
    if SubNode <> nil then
    begin
      SubNode^.Edge^.BackColor := BackColor;
      SubNode^.Edge^.TextColor := TextColor;
      SubNode^.Edge^.Weight    := Weight;
    end;
  end;
  // update reverse half-edge in Vert2's sub-list (undirected graphs)
  ListNode := FindVertexInList(MainList, Vert2);
  if ListNode <> nil then
  begin
    SubNode := ListNode^.Head;
    while (SubNode <> nil) and (SubNode^.Vertex^.Name <> Vert1) do
      SubNode := SubNode^.Next;
    if SubNode <> nil then
    begin
      SubNode^.Edge^.BackColor := BackColor;
      SubNode^.Edge^.TextColor := TextColor;
      SubNode^.Edge^.Weight    := Weight;
    end;
  end;
end;

// Clear the Visited flag on every vertex in the list
{ Used before running a traversal algorithm to reset state. }
procedure ResetVisited(MainList: PList);
var
  Cur: PList;
begin
  Cur := MainList;
  while Cur <> nil do
  begin
    Cur^.Vertex^.Visited := False;
    Cur := Cur^.Next;
  end;
end;

// Clear the Highlighted flag on every edge in the list
{ Used before highlighting a new path or step to remove previous highlights. }
procedure ResetHighlighted(MainList: PList);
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
      CurNode^.Edge^.Highlighted := False;
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
end;

// Return the number of vertices in the adjacency list
{ Simple counter loop over the main list. }
function GetVertexCount(MainList: PList): Integer;
var
  Cur: PList;
begin
  Result := 0;
  Cur := MainList;
  while Cur <> nil do
  begin
    Inc(Result);
    Cur := Cur^.Next;
  end;
end;

// Return the number of unique edges in the adjacency list
{ Counts directed edges once and undirected edges only from the lower-name
  endpoint to avoid counting each undirected edge twice. }
function GetEdgeCount(MainList: PList): Integer;
var
  CurList : PList;
  CurNode : PNode;
begin
  Result := 0;
  CurList := MainList;
  while CurList <> nil do
  begin
    CurNode := CurList^.Head;
    while CurNode <> nil do
    begin
      if CurNode^.Edge^.Directed or
         (CurList^.Vertex^.Name < CurNode^.Vertex^.Name) then
        Inc(Result);
      CurNode := CurNode^.Next;
    end;
    CurList := CurList^.Next;
  end;
end;

end.
