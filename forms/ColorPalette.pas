unit ColorPalette;

interface

uses
  Windows, Messages, SysUtils, Classes, Graphics, Controls, Forms;

const
  PAL_COLS = 14;
  PAL_ROWS = 2;
  PAL_GAP  = 2;
  PAL_PREV = 14;

type
  TColorPalette = class(TCustomControl)
  private
    FPalette  : array[0..PAL_COLS * PAL_ROWS - 1] of TColor;
    FSelected : TColor;
    FOnChange : TNotifyEvent;
    procedure SetSelected(Value: TColor);
    function  CellSz: Integer;
    function  HitIndex(X, Y: Integer): Integer;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
                        X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Selected : TColor        read FSelected write SetSelected default clBlack;
    property OnChange : TNotifyEvent  read FOnChange write FOnChange;
    property Anchors;
    property Enabled;
    property Visible;
    property TabStop default False;
    property TabOrder;
  end;

implementation

constructor TColorPalette.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  TabStop      := False;
  Width        := 186;
  Height       := 46;
  ControlStyle := ControlStyle + [csOpaque];
  FSelected    := clBlack;

  // Row 1 — dark / saturated (like classic MS Paint)
  FPalette[0]  := Windows.RGB(  0,   0,   0);  // Black
  FPalette[1]  := Windows.RGB(128, 128, 128);  // Gray
  FPalette[2]  := Windows.RGB(128,   0,   0);  // Maroon
  FPalette[3]  := Windows.RGB(255,   0,   0);  // Red
  FPalette[4]  := Windows.RGB(255, 128,   0);  // Orange
  FPalette[5]  := Windows.RGB(255, 255,   0);  // Yellow
  FPalette[6]  := Windows.RGB(  0, 128,   0);  // Green
  FPalette[7]  := Windows.RGB(  0, 255,   0);  // Lime
  FPalette[8]  := Windows.RGB(  0, 128, 128);  // Teal
  FPalette[9]  := Windows.RGB(  0, 255, 255);  // Cyan
  FPalette[10] := Windows.RGB(  0,   0, 128);  // Navy
  FPalette[11] := Windows.RGB(  0,   0, 255);  // Blue
  FPalette[12] := Windows.RGB(128,   0, 128);  // Purple
  FPalette[13] := Windows.RGB(255,   0, 255);  // Magenta

  // Row 2 — light / pastel
  FPalette[14] := Windows.RGB(255, 255, 255);  // White
  FPalette[15] := Windows.RGB(192, 192, 192);  // Silver
  FPalette[16] := Windows.RGB(128,  64,   0);  // Brown
  FPalette[17] := Windows.RGB(255, 153, 153);  // Pink
  FPalette[18] := Windows.RGB(255, 200, 120);  // Peach
  FPalette[19] := Windows.RGB(255, 255, 153);  // Light Yellow
  FPalette[20] := Windows.RGB(153, 255, 153);  // Light Green
  FPalette[21] := Windows.RGB(  0, 255, 128);  // Spring Green
  FPalette[22] := Windows.RGB(153, 255, 255);  // Light Cyan
  FPalette[23] := Windows.RGB(102, 178, 255);  // Sky Blue
  FPalette[24] := Windows.RGB(178, 178, 255);  // Lavender
  FPalette[25] := Windows.RGB(255, 153, 255);  // Light Magenta
  FPalette[26] := Windows.RGB( 64,   0, 128);  // Dark Violet
  FPalette[27] := Windows.RGB(255,   0, 128);  // Hot Pink
end;

function TColorPalette.CellSz: Integer;
begin
  Result := (Width - (PAL_COLS + 1) * PAL_GAP) div PAL_COLS;
  if Result < 4 then Result := 4;
end;

function TColorPalette.HitIndex(X, Y: Integer): Integer;
var
  Sz, Step, Col, Row: Integer;
begin
  Result := -1;
  Sz   := CellSz;
  Step := Sz + PAL_GAP;
  // only palette grid area — not the preview strip
  if Y > PAL_GAP + PAL_ROWS * Step then Exit;
  Col := (X - PAL_GAP) div Step;
  Row := (Y - PAL_GAP) div Step;
  if (Col < 0) or (Col >= PAL_COLS) then Exit;
  if (Row < 0) or (Row >= PAL_ROWS) then Exit;
  // reject clicks in the gap between cells
  if (X - PAL_GAP) - Col * Step >= Sz then Exit;
  if (Y - PAL_GAP) - Row * Step >= Sz then Exit;
  Result := Row * PAL_COLS + Col;
end;

procedure TColorPalette.Paint;
var
  Sz, Step, i, Col, Row, CX, CY, PY: Integer;
  R: TRect;
begin
  Sz   := CellSz;
  Step := Sz + PAL_GAP;

  Canvas.Brush.Color := clBtnFace;
  Canvas.FillRect(ClientRect);

  for i := 0 to PAL_COLS * PAL_ROWS - 1 do
  begin
    Col := i mod PAL_COLS;
    Row := i div PAL_COLS;
    CX  := PAL_GAP + Col * Step;
    CY  := PAL_GAP + Row * Step;
    R   := Rect(CX, CY, CX + Sz, CY + Sz);

    Canvas.Brush.Color := FPalette[i];
    Canvas.Pen.Color   := clGray;
    Canvas.Pen.Width   := 1;
    Canvas.Rectangle(R.Left, R.Top, R.Right, R.Bottom);

    if FPalette[i] = FSelected then
    begin
      R := Rect(CX - 1, CY - 1, CX + Sz + 1, CY + Sz + 1);
      DrawEdge(Canvas.Handle, R, EDGE_SUNKEN, BF_RECT);
    end;
  end;

  // Preview strip — shows currently selected colour
  PY := PAL_GAP + PAL_ROWS * Step + PAL_GAP;
  R  := Rect(PAL_GAP, PY, PAL_GAP + Sz * 2 + PAL_GAP, Height - PAL_GAP);
  Canvas.Brush.Color := FSelected;
  Canvas.Pen.Color   := clWindowFrame;
  Canvas.Pen.Width   := 1;
  Canvas.Rectangle(R.Left, R.Top, R.Right, R.Bottom);
end;

procedure TColorPalette.MouseDown(Button: TMouseButton; Shift: TShiftState;
  X, Y: Integer);
var
  Idx: Integer;
begin
  inherited;
  if Button = mbLeft then
  begin
    Idx := HitIndex(X, Y);
    if Idx >= 0 then
      SetSelected(FPalette[Idx]);
  end;
end;

procedure TColorPalette.SetSelected(Value: TColor);
begin
  if FSelected <> Value then
  begin
    FSelected := Value;
    Invalidate;
    if Assigned(FOnChange) then
      FOnChange(Self);
  end;
end;

initialization
  RegisterClasses([TColorPalette]);

end.
