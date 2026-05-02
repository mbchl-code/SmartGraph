unit GraphTypes;

// Shared type definitions: vertices, edges, adjacency list, stack, queue, priority queue, paths.

interface

uses
  Graphics;

const
  MAX_WEIGHT = MaxInt div 2; // Sentinel "infinity" value for Dijkstra

type
  // Stores all visual and logical data for a single graph vertex
  TVertex = record
    Name       : Integer;    // Unique integer identifier (label shown on canvas)
    X          : Integer;    // World X coordinate of the vertex centre
    Y          : Integer;    // World Y coordinate of the vertex centre
    BackColor  : TColor;     // Fill colour of the vertex circle
    BorderColor: TColor;     // Outline colour of the vertex circle
    TextColor  : TColor;     // Colour of the label text
    Size       : Integer;    // Radius of the vertex circle in world units
    BorderSize : Integer;    // Thickness of the vertex outline in world units
    Visited    : Boolean;    // Traversal flag used by graph algorithms
    Selected   : Boolean;    // UI selection flag
    Title      : string[40]; // Optional user-defined label (empty = show Name)
  end;
  PVertex = ^TVertex; // Pointer to TVertex

  // Stores all data for a single graph edge
  TEdge = record
    Vert1      : Integer; // Name of the first incident vertex
    Vert2      : Integer; // Name of the second incident vertex
    Weight     : Integer; // Edge weight used in path-finding algorithms
    BackColor  : TColor;  // Colour of the edge line
    TextColor  : TColor;  // Colour of the weight label
    Directed   : Boolean; // True if the edge is directed (one-way)
    Highlighted: Boolean; // Visual highlight flag for step animation
    IsUsed     : Boolean; // Deduplication flag used when saving to file
  end;
  PEdge = ^TEdge; // Pointer to TEdge

  // Adjacency sub-list node: one neighbour entry for a vertex
  PNode = ^TNode;
  TNode = record
    Vertex : PVertex; // Pointer to the adjacent vertex
    Edge   : PEdge;   // Pointer to the connecting edge record
    Next   : PNode;   // Next node in the sub-list
  end;

  // Main adjacency list node: one entry per vertex in the graph
  PList = ^TList;
  TList = record
    Vertex : PVertex; // The vertex this entry represents
    Head   : PNode;   // Head of the sub-list of adjacent vertices
    Next   : PList;   // Next entry in the main list
  end;

  // Stack node (LIFO) — used in DFS and to record path vertices
  PStack = ^TStack;
  TStack = record
    Vertex : PVertex; // Vertex stored in this stack node
    Next   : PStack;  // Next element deeper in the stack
  end;

  TStackArr = array of PStack; // Array of stack pointers for multi-path storage

  // Queue node (FIFO) — used in BFS
  PQueue = ^TQueue;
  TQueue = record
    Vertex : PVertex; // Vertex stored in this queue node
    Path   : PStack;  // Path accumulated up to this vertex
    Next   : PQueue;  // Next element in the queue
  end;

  // Queue wrapper holding head and tail pointers
  TQueueRec = record
    Front : PQueue; // Head of the queue (dequeue end)
    Rear  : PQueue; // Tail of the queue (enqueue end)
  end;

  // Priority queue node used by Dijkstra's algorithm
  PQueuePr = ^TQueuePr;
  TQueuePr = record
    Vertex   : PVertex;   // The graph vertex this entry represents
    Dist     : Integer;   // Current shortest distance from the source vertex
    Previous : TStackArr; // All shortest paths leading to this vertex
    Visited  : Boolean;   // True once the vertex has been finalised
    Next     : PQueuePr;  // Next entry in the priority queue list
  end;

  // Represents one found path between source and destination
  TWay = record
    Path : PStack;  // Stack of vertices forming the path (top = destination)
    Len  : Integer; // Total weight (length) of the path
  end;

  TWayArr = array of TWay; // Dynamic array of found paths

  // Snapshot of one step in the Dijkstra step-by-step visualisation
  TDijkstraStep = record
    CurrentVertex : Integer;          // Vertex being processed in this step
    EdgeFrom      : Integer;          // Source vertex of the relaxed edge (-1 if none)
    EdgeTo        : Integer;          // Destination vertex of the relaxed edge (-1 if none)
    Distances     : array of Integer; // Distance table snapshot (-1 represents infinity)
    VertexNames   : array of Integer; // Vertex names matching the Distances array order
    Description   : string;          // Human-readable description of this step
  end;

  TDijkstraSteps = array of TDijkstraStep; // Ordered sequence of algorithm steps

implementation

end.
