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
  TColorPalette = class(TGraphicControl)
  private
    FPalette  : array[0..PAL_COLS * PAL_ROWS - 1] of TColor;
    FSelected : TColor;
    FOnChange : TNotifyEvent;
    procedure SetSelected(Value: TColor);
    function  CellSz: Integer;
    function  HitIndex(X, Y: Integer): Integer;
    class function MkColor(R, G, B: Byte): TColor; static; inline;
  protected
    procedure Paint; override;
    procedure MouseDown(Button: TMouseButton; Shift: TShiftState;
                        X, Y: Integer); override;
  public
    constructor Create(AOwner: TComponent); override;
  published
    property Selected : TColor       read FSelected write SetSelected;
    property OnChange : TNotifyEvent read FOnChange write FOnChange;
    property Anchors;
    property Enabled;
    property Visible;
  end;

implementation

class function TColorPalette.MkColor(R, G, B: Byte): TColor;
begin
  Result := TColor(R or (G shl 8) or (B shl 16));
end;

constructor TColorPalette.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  Width     := 186;
  Height    := 46;
  FSelected := clBlack;

  // Row 1 — dark / saturated (mirrors classic MS Paint)
  FPalette[0]  := MkColor(  0,   0,   0);  // Black
  FPalette[1]  := MkColor(128, 128, 128);  // Gray
  FPalette[2]  := MkColor(128,   0,   0);  // Maroon
  FPalette[3]  := MkColor(255,   0,   0);  // Red
  FPalette[4]  := MkColor(255, 128,   0);  // Orange
  FPalette[5]  := MkColor(255, 255,   0);  // Yellow
  FPalette[6]  := MkColor(  0, 128,   0);  // Green
  FPalette[7]  := MkColor(  0, 255,   0);  // Lime
  FPalette[8]  := MkColor(  0, 128, 128);  // Teal
  FPalette[9]  := MkColor(  0, 255, 255);  // Cyan
  FPalette[10] := MkColor(  0,   0, 128);  // Navy
  FPalette[11] := MkColor(  0,   0, 255);  // Blue
  FPalette[12] := MkColor(128,   0, 128);  // Purple
  FPalette[13] := MkColor(255,   0, 255);  // Magenta

  // Row 2 — light / pastel
  FPalette[14] := MkColor(255, 255, 255);  // White
  FPalette[15] := MkColor(192, 192, 192);  // Silver
  FPalette[16] := MkColor(128,  64,   0);  // Brown
  FPalette[17] := MkColor(255, 153, 153);  // Pink
  FPalette[18] := MkColor(255, 200, 120);  // Peach
  FPalette[19] := MkColor(255, 255, 153);  // Light Yellow
  FPalette[20] := MkColor(153, 255, 153);  // Light Green
  FPalette[21] := MkColor(  0, 255, 128);  // Spring Green
  FPalette[22] := MkColor(153, 255, 255);  // Light Cyan
  FPalette[23] := MkColor(102, 178, 255);  // Sky Blue
  FPalette[24] := MkColor(178, 178, 255);  // Lavender
  FPalette[25] := MkColor(255, 153, 255);  // Light Magenta
  FPalette[26] := MkColor( 64,   0, 128);  // Dark Violet
  FPalette[27] := MkColor(255,   0, 128);  // Hot Pink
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
  if Y > PAL_GAP + PAL_ROWS * Step then Exit;
  Col := (X - PAL_GAP) div Step;
  Row := (Y - PAL_GAP) div Step;
  if (Col < 0) or (Col >= PAL_COLS) then Exit;
  if (Row < 0) or (Row >= PAL_ROWS) then Exit;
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

  // Background
  Canvas.Brush.Color := clBtnFace;
  Canvas.Brush.Style := bsSolid;
  Canvas.Pen.Style   := psClear;
  Canvas.Rectangle(0, 0, Width, Height);
  Canvas.Pen.Style   := psSolid;

  // Palette cells
  for i := 0 to PAL_COLS * PAL_ROWS - 1 do
  begin
    Col := i mod PAL_COLS;
    Row := i div PAL_COLS;
    CX  := PAL_GAP + Col * Step;
    CY  := PAL_GAP + Row * Step;
    R   := Rect(CX, CY, CX + Sz, CY + Sz);

    Canvas.Brush.Color := FPalette[i];
    Canvas.Brush.Style := bsSolid;
    Canvas.Pen.Color   := $707070;
    Canvas.Pen.Width   := 1;
    Canvas.Rectangle(R.Left, R.Top, R.Right, R.Bottom);

    // Selected cell: thick dark border + inner white highlight
    if FPalette[i] = FSelected then
    begin
      Canvas.Brush.Style := bsClear;
      Canvas.Pen.Color   := clWindowFrame;
      Canvas.Pen.Width   := 2;
      Canvas.Rectangle(CX - 1, CY - 1, CX + Sz + 1, CY + Sz + 1);
      Canvas.Pen.Width   := 1;
      Canvas.Pen.Color   := clWhite;
      Canvas.Rectangle(CX, CY, CX + Sz, CY + Sz);
      Canvas.Brush.Style := bsSolid;
    end;
  end;

  // Preview strip — current colour
  PY := PAL_GAP + PAL_ROWS * Step + PAL_GAP;
  R  := Rect(PAL_GAP, PY, PAL_GAP + Sz * 2 + PAL_GAP, Height - PAL_GAP);
  Canvas.Brush.Color := FSelected;
  Canvas.Brush.Style := bsSolid;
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
