{$CODEPAGE UTF8}
unit GraphAlgorithms;

// Graph algorithms: DFS, BFS, Dijkstra, QuickSort on paths.
// Also contains stack and queue primitives used by the algorithms.

interface

uses
  GraphTypes, GraphList, SysUtils;

{ ===== Stack ===== }

// Push a vertex pointer onto the stack
procedure StackPush(var Stack: PStack; Vertex: PVertex);

// Pop the top vertex off the stack and return it
{ Returns nil if the stack is empty. }
function StackPop(var Stack: PStack): PVertex;

// Check whether a vertex with the given name is present in the stack
{ Linear scan from top to bottom; returns True on the first match. }
function NodeInStack(Stack: PStack; VertName: Integer): Boolean;

// Return an independent deep copy of the stack
{ Collects all vertex pointers into a temporary array, then pushes them
  onto a new stack in reverse order to preserve the original sequence. }
function CopyStack(Stack: PStack): PStack;

// Free all nodes of the stack and set the pointer to nil
procedure FreeStack(var Stack: PStack);

// Build a human-readable path string from a stack
{ The stack stores the path with the destination on top and the source at
  the bottom.  The string is assembled bottom-to-top so it reads
  source -> ... -> destination. }
function WayFromStack(Stack: PStack): string;

// Compute the total weight of the path stored in a stack
{ Walks consecutive vertex pairs (bottom-to-top) and sums the weights of
  the connecting edges by looking them up in MainList. }
function PathLength(Stack: PStack; MainList: PList): Integer;

{ ===== Queue ===== }

// Initialise an empty queue by setting Front and Rear to nil
procedure QueueInit(var Q: TQueueRec);

// Enqueue a vertex together with its accumulated path
{ Creates a new queue node and appends it to the rear. }
procedure QueuePush(var Q: TQueueRec; Vertex: PVertex; Path: PStack);

// Dequeue the front vertex and its path
{ Removes the front node, advances the Front pointer, and returns the
  stored vertex and path via out parameters.  Both are nil if the queue
  is empty. }
procedure QueuePop(var Q: TQueueRec; out Vertex: PVertex; out Path: PStack);

{ ===== Algorithms ===== }

// Find all simple paths from StartName to FinishName using depth-first search
{ Uses a shared stack to track the current path and backtracking.  Each time
  FinishName is reached, a copy of the current stack is saved into Ways.
  All paths are returned regardless of weight. }
procedure DFS(StartName, FinishName: Integer; MainList: PList; var Ways: TWayArr);

// Find all simple paths from StartName to FinishName using breadth-first search
{ Each queue element carries its own path copy so multiple paths can be
  explored simultaneously without global visited marks. }
procedure BFS(StartName, FinishName: Integer; MainList: PList; var Ways: TWayArr);

// Find all shortest paths from StartName to FinishName using Dijkstra's algorithm
{ Builds a priority queue of all vertices, relaxes edges in non-decreasing
  distance order, and records a step snapshot after every relaxation for
  the step-by-step visualisation.  Returns True if a path exists. }
function Dijkstra(StartName, FinishName: Integer; MainList: PList;
  var Ways: TWayArr; var Steps: TDijkstraSteps): Boolean;

{ ===== Sorting ===== }

// Sort the Ways array in ascending order of path length using quicksort
{ In-place Lomuto-style partition on the middle element. }
procedure QuickSortWaysByLength(var Ways: TWayArr; Left, Right: Integer);

// Free all path stacks inside Ways and set the array to nil
procedure FreeWays(var Ways: TWayArr);

implementation

{ ======================================================================= }
{                                S T A C K                                }
{ ======================================================================= }

// Push a vertex pointer onto the stack
procedure StackPush(var Stack: PStack; Vertex: PVertex);
var
  NewNode: PStack;
begin
  New(NewNode);
  NewNode^.Vertex := Vertex;
  NewNode^.Next   := Stack; // new node points to the old top
  Stack           := NewNode;
end;

// Pop the top vertex off the stack and return it
{ Frees the top node after extracting the vertex pointer. }
function StackPop(var Stack: PStack): PVertex;
var
  Top: PStack;
begin
  Result := nil;
  if Stack <> nil then
  begin
    Top    := Stack;
    Result := Top^.Vertex;
    Stack  := Top^.Next;
    Dispose(Top);
  end;
end;

// Check whether a vertex with the given name is present in the stack
function NodeInStack(Stack: PStack; VertName: Integer): Boolean;
var
  Cur: PStack;
begin
  Result := False;
  Cur := Stack;
  while (Cur <> nil) and (not Result) do
  begin
    if Cur^.Vertex^.Name = VertName then
      Result := True;
    Cur := Cur^.Next;
  end;
end;

// Return an independent deep copy of the stack
{ First counts elements and copies pointers to a temp array, then rebuilds
  the stack in reverse order so the copy has the same top-to-bottom order. }
function CopyStack(Stack: PStack): PStack;
var
  Temp     : array of PVertex;
  Count, i : Integer;
  Cur      : PStack;
  NewStack : PStack;
begin
  Count := 0;
  Cur := Stack;
  while Cur <> nil do // count elements
  begin
    Inc(Count);
    Cur := Cur^.Next;
  end;
  SetLength(Temp, Count);
  Cur := Stack;
  i := 0;
  while Cur <> nil do // collect pointers top-to-bottom
  begin
    Temp[i] := Cur^.Vertex;
    Inc(i);
    Cur := Cur^.Next;
  end;
  NewStack := nil;
  for i := Count - 1 downto 0 do // rebuild bottom-to-top to restore order
    StackPush(NewStack, Temp[i]);
  Result := NewStack;
end;

// Free all nodes of the stack and set the pointer to nil
procedure FreeStack(var Stack: PStack);
var
  Cur, Nxt: PStack;
begin
  Cur := Stack;
  while Cur <> nil do
  begin
    Nxt := Cur^.Next;
    Dispose(Cur);
    Cur := Nxt;
  end;
  Stack := nil;
end;

// Build a human-readable path string from a stack
{ Stack top = destination, bottom = source; result reads source -> ... -> dest. }
function WayFromStack(Stack: PStack): string;
var
  Temp    : array of Integer;
  Count, i: Integer;
  Cur     : PStack;
begin
  Result := '';
  Count := 0;
  Cur := Stack;
  while Cur <> nil do
  begin
    Inc(Count);
    Cur := Cur^.Next;
  end;
  if Count > 0 then
  begin
    SetLength(Temp, Count);
    Cur := Stack;
    i := 0;
    while Cur <> nil do
    begin
      Temp[i] := Cur^.Vertex^.Name;
      Inc(i);
      Cur := Cur^.Next;
    end;
    // read from bottom (source) to top (destination)
    Result := IntToStr(Temp[Count - 1]);
    for i := Count - 2 downto 0 do
      Result := Result + ' -> ' + IntToStr(Temp[i]);
  end;
end;

// Compute the total weight of the path stored in a stack
{ Extracts vertex names into an array, then for each consecutive pair
  looks up the connecting edge weight in the adjacency list. }
function PathLength(Stack: PStack; MainList: PList): Integer;
var
  Nodes       : array of Integer;
  Count, i    : Integer;
  Cur         : PStack;
  ListNode    : PList;
  SubNode     : PNode;
begin
  Result := 0;
  if (Stack <> nil) and (Stack^.Next <> nil) then
  begin
    Count := 0;
    Cur := Stack;
    while Cur <> nil do
    begin
      Inc(Count);
      Cur := Cur^.Next;
    end;
    SetLength(Nodes, Count);
    Cur := Stack;
    i := 0;
    while Cur <> nil do
    begin
      Nodes[i] := Cur^.Vertex^.Name;
      Inc(i);
      Cur := Cur^.Next;
    end;
    // pairs: Nodes[Count-1] -> Nodes[Count-2] -> ... -> Nodes[0]
    for i := Count - 1 downto 1 do
    begin
      ListNode := FindVertexInList(MainList, Nodes[i]);
      if ListNode <> nil then
      begin
        SubNode := ListNode^.Head;
        while (SubNode <> nil) and (SubNode^.Vertex^.Name <> Nodes[i - 1]) do
          SubNode := SubNode^.Next;
        if SubNode <> nil then
          Inc(Result, SubNode^.Edge^.Weight);
      end;
    end;
  end;
end;

{ ======================================================================= }
{                               Q U E U E                                 }
{ ======================================================================= }

// Initialise an empty queue
procedure QueueInit(var Q: TQueueRec);
begin
  Q.Front := nil;
  Q.Rear  := nil;
end;

// Enqueue a vertex together with its accumulated path
{ Appends a new node to the rear; updates both Front and Rear on first enqueue. }
procedure QueuePush(var Q: TQueueRec; Vertex: PVertex; Path: PStack);
var
  NewNode: PQueue;
begin
  New(NewNode);
  NewNode^.Vertex := Vertex;
  NewNode^.Path   := Path;
  NewNode^.Next   := nil;
  if Q.Rear = nil then
  begin
    Q.Front := NewNode; // first element: both pointers target the same node
    Q.Rear  := NewNode;
  end
  else
  begin
    Q.Rear^.Next := NewNode;
    Q.Rear       := NewNode;
  end;
end;

// Dequeue the front vertex and its path
{ Advances Front; sets Rear to nil when the last element is removed. }
procedure QueuePop(var Q: TQueueRec; out Vertex: PVertex; out Path: PStack);
var
  Front: PQueue;
begin
  Vertex := nil;
  Path   := nil;
  if Q.Front <> nil then
  begin
    Front   := Q.Front;
    Vertex  := Front^.Vertex;
    Path    := Front^.Path;
    Q.Front := Front^.Next;
    if Q.Front = nil then
      Q.Rear := nil; // queue is now empty
    Dispose(Front);
  end;
end;

{ ======================================================================= }
{                    D F S  —  depth-first search                         }
{ ======================================================================= }

// Find all simple paths from StartName to FinishName using depth-first search
{ Recursive inner procedure DFSVisit drives the traversal.
  Each call pushes CurName onto the shared Stack and marks it visited.
  When FinishName is reached, a snapshot of the stack is stored in Ways.
  Backtracking pops the vertex and clears its visited flag. }
procedure DFS(StartName, FinishName: Integer; MainList: PList; var Ways: TWayArr);
var
  Stack    : PStack;
  WayCount : Integer;

  procedure DFSVisit(CurName: Integer);
  var
    LN  : PList;
    Sub : PNode;
  begin
    LN := FindVertexInList(MainList, CurName);
    if LN <> nil then
    begin
      StackPush(Stack, LN^.Vertex);
      LN^.Vertex^.Visited := True;
      if CurName = FinishName then
      begin
        Inc(WayCount);
        SetLength(Ways, WayCount);
        Ways[WayCount - 1].Path := CopyStack(Stack);
        Ways[WayCount - 1].Len  := PathLength(Stack, MainList);
      end
      else
      begin
        Sub := LN^.Head;
        while Sub <> nil do
        begin
          if not Sub^.Vertex^.Visited then
            DFSVisit(Sub^.Vertex^.Name);
          Sub := Sub^.Next;
        end;
      end;
      StackPop(Stack);              // backtrack
      LN^.Vertex^.Visited := False; // unmark for other paths
    end;
  end;

begin
  Ways     := nil;
  Stack    := nil;
  WayCount := 0;
  ResetVisited(MainList);
  DFSVisit(StartName);
end;

{ ======================================================================= }
{                    B F S  —  breadth-first search                       }
{ Each queue element carries its own path so all paths can be explored    }
{ without global visited marks.                                           }
{ ======================================================================= }

// Find all simple paths from StartName to FinishName using breadth-first search
{ Enqueues the start vertex with a single-element path.  For every dequeued
  element that is not the destination, all unvisited (within this path)
  neighbours are enqueued with extended path copies. }
procedure BFS(StartName, FinishName: Integer; MainList: PList; var Ways: TWayArr);
var
  Q          : TQueueRec;
  CurVertex  : PVertex;
  CurPath    : PStack;
  NewPath    : PStack;
  SubNode    : PNode;
  ListNode   : PList;
  WayCount   : Integer;
  StartPath  : PStack;
begin
  Ways     := nil;
  WayCount := 0;
  QueueInit(Q);
  ListNode := FindVertexInList(MainList, StartName);
  if ListNode <> nil then
  begin
    StartPath := nil;
    StackPush(StartPath, ListNode^.Vertex);
    QueuePush(Q, ListNode^.Vertex, StartPath);

    while Q.Front <> nil do
    begin
      QueuePop(Q, CurVertex, CurPath);
      if CurVertex^.Name = FinishName then
      begin
        Inc(WayCount);
        SetLength(Ways, WayCount);
        Ways[WayCount - 1].Path := CopyStack(CurPath);
        Ways[WayCount - 1].Len  := PathLength(CurPath, MainList);
      end
      else
      begin
        ListNode := FindVertexInList(MainList, CurVertex^.Name);
        if ListNode <> nil then
        begin
          SubNode := ListNode^.Head;
          while SubNode <> nil do
          begin
            // only enqueue vertices not already in the current path
            if not NodeInStack(CurPath, SubNode^.Vertex^.Name) then
            begin
              NewPath := CopyStack(CurPath);
              StackPush(NewPath, SubNode^.Vertex);
              QueuePush(Q, SubNode^.Vertex, NewPath);
            end;
            SubNode := SubNode^.Next;
          end;
        end;
      end;
      FreeStack(CurPath); // release path copy after processing
    end;
  end;
end;

{ ======================================================================= }
{               D I J K S T R A ' S   A L G O R I T H M                  }
{ ======================================================================= }

// Initialise the Dijkstra priority queue from the adjacency list
{ Creates one entry per vertex: distance 0 and a single-element path for
  the start vertex, MAX_WEIGHT and empty path array for all others. }
procedure PrQueueInit(var PQ: PQueuePr; StartName: Integer; MainList: PList);
var
  CurList   : PList;
  NewNode   : PQueuePr;
  StartPath : PStack;
  Tail      : PQueuePr;
begin
  PQ   := nil;
  Tail := nil;
  CurList := MainList;
  while CurList <> nil do
  begin
    New(NewNode);
    NewNode^.Vertex   := CurList^.Vertex;
    NewNode^.Visited  := False;
    NewNode^.Previous := nil;
    NewNode^.Next     := nil;
    if CurList^.Vertex^.Name = StartName then
    begin
      NewNode^.Dist := 0;           // source distance is zero
      StartPath     := nil;
      StackPush(StartPath, CurList^.Vertex);
      SetLength(NewNode^.Previous, 1);
      NewNode^.Previous[0] := StartPath;
    end
    else
    begin
      NewNode^.Dist := MAX_WEIGHT;  // all other distances are infinity
      SetLength(NewNode^.Previous, 0);
    end;
    if PQ = nil then
      PQ := NewNode
    else
      Tail^.Next := NewNode;
    Tail := NewNode;
    CurList := CurList^.Next;
  end;
end;

// Find a priority-queue entry by vertex name
{ Linear scan; returns nil if the vertex is not in the queue. }
function FindInPQ(PQ: PQueuePr; VertName: Integer): PQueuePr;
var
  Cur: PQueuePr;
begin
  Result := nil;
  Cur := PQ;
  while (Cur <> nil) and (Result = nil) do
  begin
    if Cur^.Vertex^.Name = VertName then
      Result := Cur;
    Cur := Cur^.Next;
  end;
end;

// Check whether a vertex has already been finalised in the priority queue
function QueueVisited(PQ: PQueuePr; VertName: Integer): Boolean;
var
  Node: PQueuePr;
begin
  Node := FindInPQ(PQ, VertName);
  Result := (Node <> nil) and Node^.Visited;
end;

// Relax the distance of a vertex and update its shortest path set
{ If NewDist is strictly less than the current distance, the existing path
  set is discarded and replaced with a copy of NewPath.
  If NewDist equals the current distance, NewPath is appended to the set. }
procedure UpdateDistance(PQ: PQueuePr; VertName, NewDist: Integer;
  const NewPath: PStack);
var
  Node : PQueuePr;
  Len, i: Integer;
begin
  Node := FindInPQ(PQ, VertName);
  if Node <> nil then
  begin
    if NewDist < Node^.Dist then
    begin
      for i := 0 to High(Node^.Previous) do // discard old paths
        FreeStack(Node^.Previous[i]);
      SetLength(Node^.Previous, 1);
      Node^.Previous[0] := CopyStack(NewPath);
      Node^.Dist := NewDist;
    end
    else if NewDist = Node^.Dist then
    begin
      Len := Length(Node^.Previous); // add alternative equal-cost path
      SetLength(Node^.Previous, Len + 1);
      Node^.Previous[Len] := CopyStack(NewPath);
    end;
  end;
end;

// Find all shortest paths from StartName to FinishName using Dijkstra's algorithm
{ Initialises the priority queue, then repeatedly extracts the unvisited
  vertex with the smallest distance, relaxes its outgoing edges, and records
  a step snapshot.  All paths of minimum total weight are stored in Ways.
  Returns True when the destination is reachable. }
function Dijkstra(StartName, FinishName: Integer; MainList: PList;
  var Ways: TWayArr; var Steps: TDijkstraSteps): Boolean;
var
  PQ         : PQueuePr;
  MinNode    : PQueuePr;
  MinDist    : Integer;
  Cur        : PQueuePr;
  ListNode   : PList;
  SubNode    : PNode;
  NewDist    : Integer;
  NewPath    : PStack;
  WayCount   : Integer;
  StepCount  : Integer;
  VertCount  : Integer;
  FinishNode : PQueuePr;
  PQCur      : PQueuePr;
  PQNext     : PQueuePr;
  i          : Integer;

  // Append a step snapshot to Steps with the current distance table
  procedure AddStep(CurVert, EFrom, ETo: Integer; const Desc: string);
  var
    Step  : TDijkstraStep;
    PQTmp : PQueuePr;
    idx   : Integer;
  begin
    Step.CurrentVertex := CurVert;
    Step.EdgeFrom      := EFrom;
    Step.EdgeTo        := ETo;
    Step.Description   := Desc;
    SetLength(Step.Distances,   VertCount);
    SetLength(Step.VertexNames, VertCount);
    PQTmp := PQ;
    idx := 0;
    while PQTmp <> nil do
    begin
      Step.VertexNames[idx] := PQTmp^.Vertex^.Name;
      if PQTmp^.Dist = MAX_WEIGHT then
        Step.Distances[idx] := -1   // -1 represents infinity in the UI
      else
        Step.Distances[idx] := PQTmp^.Dist;
      Inc(idx);
      PQTmp := PQTmp^.Next;
    end;
    Inc(StepCount);
    SetLength(Steps, StepCount);
    Steps[StepCount - 1] := Step;
  end;

begin
  Result    := False;
  Ways      := nil;
  Steps     := nil;
  WayCount  := 0;
  StepCount := 0;
  VertCount := GetVertexCount(MainList);

  PrQueueInit(PQ, StartName, MainList);
  AddStep(StartName, -1, -1,
    'Инициализация. Расстояние до вершины ' + IntToStr(StartName) +
    ' = 0, до остальных = ∞.');

  repeat
    // select the unvisited vertex with the smallest known distance
    MinNode := nil;
    MinDist := MAX_WEIGHT;
    Cur := PQ;
    while Cur <> nil do
    begin
      if (not Cur^.Visited) and (Cur^.Dist < MinDist) then
      begin
        MinDist := Cur^.Dist;
        MinNode := Cur;
      end;
      Cur := Cur^.Next;
    end;
    if MinNode <> nil then
    begin
      MinNode^.Visited := True;
      AddStep(MinNode^.Vertex^.Name, -1, -1,
        'Извлечение вершины ' + IntToStr(MinNode^.Vertex^.Name) +
        ' с расстоянием ' + IntToStr(MinNode^.Dist) + '.');

      // relax all outgoing edges of MinNode
      ListNode := FindVertexInList(MainList, MinNode^.Vertex^.Name);
      if ListNode <> nil then
      begin
        SubNode := ListNode^.Head;
        while SubNode <> nil do
        begin
          if not QueueVisited(PQ, SubNode^.Vertex^.Name) then
          begin
            NewDist := MinNode^.Dist + SubNode^.Edge^.Weight;
            if Length(MinNode^.Previous) > 0 then
            begin
              NewPath := CopyStack(MinNode^.Previous[0]);
              StackPush(NewPath, SubNode^.Vertex);
              UpdateDistance(PQ, SubNode^.Vertex^.Name, NewDist, NewPath);
              FreeStack(NewPath);
            end;
            AddStep(MinNode^.Vertex^.Name,
              MinNode^.Vertex^.Name, SubNode^.Vertex^.Name,
              'Ребро (' + IntToStr(MinNode^.Vertex^.Name) + ',' +
              IntToStr(SubNode^.Vertex^.Name) + '). Расстояние = ' +
              IntToStr(NewDist) + '.');
          end;
          SubNode := SubNode^.Next;
        end;
      end;
    end;
  until MinNode = nil;

  // collect results from the destination entry
  FinishNode := FindInPQ(PQ, FinishName);
  if (FinishNode <> nil) and (FinishNode^.Dist < MAX_WEIGHT) then
  begin
    Result   := True;
    WayCount := Length(FinishNode^.Previous);
    SetLength(Ways, WayCount);
    for i := 0 to WayCount - 1 do
    begin
      Ways[i].Path := CopyStack(FinishNode^.Previous[i]);
      Ways[i].Len  := FinishNode^.Dist;
    end;
    AddStep(FinishName, -1, -1,
      'Готово. Кратчайшее расстояние до вершины ' +
      IntToStr(FinishName) + ' = ' + IntToStr(FinishNode^.Dist) + '.');
  end
  else
    AddStep(-1, -1, -1,
      'Путь не найден: вершина ' + IntToStr(FinishName) +
      ' недостижима из вершины ' + IntToStr(StartName) + '.');

  // release the priority queue memory
  PQCur := PQ;
  while PQCur <> nil do
  begin
    for i := 0 to High(PQCur^.Previous) do
      FreeStack(PQCur^.Previous[i]);
    PQNext := PQCur^.Next;
    Dispose(PQCur);
    PQCur := PQNext;
  end;
end;

{ ======================================================================= }
{                          Q U I C K S O R T                              }
{ ======================================================================= }

// Sort the Ways array in ascending order of path length using quicksort
{ In-place two-pointer partition on the middle-element pivot; recurses on
  both sub-arrays after the partition pass completes. }
procedure QuickSortWaysByLength(var Ways: TWayArr; Left, Right: Integer);
var
  i, j  : Integer;
  Pivot : Integer;
  Tmp   : TWay;
begin
  if Left < Right then
  begin
    i := Left;
    j := Right;
    Pivot := Ways[(Left + Right) div 2].Len;
    repeat
      while Ways[i].Len < Pivot do Inc(i);
      while Ways[j].Len > Pivot do Dec(j);
      if i <= j then
      begin
        Tmp     := Ways[i];
        Ways[i] := Ways[j];
        Ways[j] := Tmp;
        Inc(i);
        Dec(j);
      end;
    until i > j;
    if Left < j then QuickSortWaysByLength(Ways, Left, j);
    if i < Right then QuickSortWaysByLength(Ways, i, Right);
  end;
end;

// Free all path stacks inside Ways and set the array to nil
procedure FreeWays(var Ways: TWayArr);
var
  i: Integer;
begin
  for i := 0 to High(Ways) do
    FreeStack(Ways[i].Path);
  Ways := nil;
end;

end.
