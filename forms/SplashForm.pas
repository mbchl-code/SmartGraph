unit SplashForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.ExtCtrls,
  Vcl.Imaging.pngimage;

type
  TSplashForm = class(TForm)
    AnimTimer: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormPaint(Sender: TObject);
    procedure AnimTimerFire(Sender: TObject);
  private
    FCurrentProgress: Double;
    FTargetProgress: Integer;
    FStatusText: string;
    FLogoPng: TPngImage;
    procedure GradFill(ACanvas: TCanvas; ARect: TRect;
      C1, C2: COLORREF; Horiz: Boolean);
    procedure WMEraseBkgnd(var Msg: TWMEraseBkgnd); message WM_ERASEBKGND;
  protected
    procedure CreateParams(var Params: TCreateParams); override;
  public
    procedure SetProgress(AValue: Integer; const AMessage: string);
  end;

implementation

{$R *.dfm}

{ Вычисляет прямоугольник для рисования PNG с сохранением пропорций
  внутри области (AX, AY, AX+AW, AY+AH), центрируя по обеим осям. }
function PngFitRect(AX, AY, AW, AH, PW, PH: Integer): TRect;
var
  DW, DH: Integer;
begin
  if PW * AH > PH * AW then
  begin
    DW := AW;
    DH := MulDiv(PH, AW, PW);
  end else
  begin
    DH := AH;
    DW := MulDiv(PW, AH, PH);
  end;
  Result.Left   := AX + (AW - DW) div 2;
  Result.Top    := AY + (AH - DH) div 2;
  Result.Right  := Result.Left + DW;
  Result.Bottom := Result.Top  + DH;
end;

const
  FW     = 480;
  FH     = 270;
  HDR_H  = 152; // высота синего заголовка
  BAR_H  = 7;   // высота прогресс-бара внизу

procedure TSplashForm.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.WindowClass.Style := Params.WindowClass.Style or CS_DROPSHADOW;
end;

procedure TSplashForm.WMEraseBkgnd(var Msg: TWMEraseBkgnd);
begin
  Msg.Result := 1; // отключаем мигание: фон рисуем сами в OnPaint
end;

procedure TSplashForm.FormCreate(Sender: TObject);
begin
  FCurrentProgress := 0;
  FTargetProgress  := 0;
  FStatusText      := #1048#1085#1080#1094#1080#1072#1083#1080#1079#1072#1094#1080#1103'...';
  AnimTimer.Enabled := True;

  FLogoPng := TPngImage.Create;
  try
    FLogoPng.LoadFromFile(ExtractFilePath(Application.ExeName) + 'SmartGraph_Pict.png');
  except
    FreeAndNil(FLogoPng);
  end;
end;

procedure TSplashForm.FormDestroy(Sender: TObject);
begin
  FreeAndNil(FLogoPng);
end;

procedure TSplashForm.SetProgress(AValue: Integer; const AMessage: string);
begin
  FTargetProgress := AValue;
  FStatusText     := AMessage;
  Application.ProcessMessages;
end;

procedure TSplashForm.AnimTimerFire(Sender: TObject);
var
  Prev: Double;
begin
  Prev := FCurrentProgress;
  if FCurrentProgress < FTargetProgress then
  begin
    FCurrentProgress := FCurrentProgress +
      (FTargetProgress - FCurrentProgress) * 0.12;
    if FTargetProgress - FCurrentProgress < 0.5 then
      FCurrentProgress := FTargetProgress;
  end;
  if FCurrentProgress <> Prev then
    Invalidate;
end;

procedure TSplashForm.GradFill(ACanvas: TCanvas; ARect: TRect;
  C1, C2: COLORREF; Horiz: Boolean);
var
  i, Total: Integer;
  R, G, B: Integer;
begin
  if Horiz then Total := ARect.Right - ARect.Left
  else Total := ARect.Bottom - ARect.Top;
  if Total <= 0 then Exit;
  ACanvas.Pen.Style  := psClear;
  ACanvas.Brush.Style := bsSolid;
  for i := 0 to Total - 1 do
  begin
    if Total > 1 then
    begin
      R := Integer(GetRValue(C1)) +
           MulDiv(Integer(GetRValue(C2)) - Integer(GetRValue(C1)), i, Total - 1);
      G := Integer(GetGValue(C1)) +
           MulDiv(Integer(GetGValue(C2)) - Integer(GetGValue(C1)), i, Total - 1);
      B := Integer(GetBValue(C1)) +
           MulDiv(Integer(GetBValue(C2)) - Integer(GetBValue(C1)), i, Total - 1);
    end
    else
    begin
      R := GetRValue(C1); G := GetGValue(C1); B := GetBValue(C1);
    end;
    ACanvas.Brush.Color := RGB(R, G, B);
    if Horiz then
      ACanvas.FillRect(Rect(ARect.Left + i, ARect.Top,
                            ARect.Left + i + 1, ARect.Bottom))
    else
      ACanvas.FillRect(Rect(ARect.Left, ARect.Top + i,
                            ARect.Right, ARect.Top + i + 1));
  end;
  ACanvas.Pen.Style := psSolid;
end;

procedure TSplashForm.FormPaint(Sender: TObject);
var
  R: TRect;
  IconSz, IconX, IconY: Integer;
  ProgFill, TxtW: Integer;
  PctStr: string;
begin
  // === ЗАГОЛОВОК: синий градиент сверху вниз ===
  GradFill(Canvas, Rect(0, 0, FW, HDR_H),
    RGB(30, 120, 215), RGB(10, 70, 158), False);

  // === ПОДВАЛ: светлый фон ===
  Canvas.Pen.Style  := psClear;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := RGB(242, 246, 252);
  Canvas.FillRect(Rect(0, HDR_H, FW, FH));

  // Разделитель
  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Width := 1;
  Canvas.Pen.Color := RGB(8, 55, 130);
  Canvas.MoveTo(0, HDR_H);
  Canvas.LineTo(FW, HDR_H);

  // Граница окна (тёмно-синяя, 1px)
  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Color   := RGB(6, 45, 110);
  Canvas.Rectangle(0, 0, FW, FH);

  // === ЛОГОТИП ===
  IconSz := 72;
  IconX  := (FW - IconSz) div 2;
  IconY  := 16;
  if Assigned(FLogoPng) and (FLogoPng.Width > 0) then
    FLogoPng.Draw(Canvas,
      PngFitRect(IconX, IconY, IconSz, IconSz,
                 FLogoPng.Width, FLogoPng.Height));

  // === НАЗВАНИЕ ПРИЛОЖЕНИЯ (белое, по центру, внизу заголовка) ===
  Canvas.Brush.Style := bsClear;
  Canvas.Font.Name   := 'Segoe UI';
  Canvas.Font.Size   := 21;
  Canvas.Font.Style  := [fsBold];
  Canvas.Font.Color  := clWhite;
  TxtW := Canvas.TextWidth('SmartGraph');
  Canvas.TextOut((FW - TxtW) div 2, IconY + IconSz + 10, 'SmartGraph');

  // === ПОДЗАГОЛОВОК (по центру, подвал) ===
  Canvas.Font.Size  := 10;
  Canvas.Font.Style := [];
  Canvas.Font.Color := RGB(85, 115, 165);
  TxtW := Canvas.TextWidth(#1048#1085#1089#1090#1088#1091#1084#1077#1085#1090' '#1076#1083#1103' '#1079#1072#1076#1072#1095' '#1085#1072' '#1075#1088#1072#1092#1072#1093);
  Canvas.TextOut((FW - TxtW) div 2, HDR_H + 14, #1048#1085#1089#1090#1088#1091#1084#1077#1085#1090' '#1076#1083#1103' '#1079#1072#1076#1072#1095' '#1085#1072' '#1075#1088#1072#1092#1072#1093);

  // Версия справа на той же строке
  Canvas.Font.Size  := 9;
  Canvas.Font.Color := RGB(160, 185, 220);
  Canvas.TextOut(FW - 28 - Canvas.TextWidth('v 1.0'), HDR_H + 15, 'v 1.0');

  // === СТАТУС И ПРОЦЕНТ ===
  Canvas.Font.Size  := 9;
  Canvas.Font.Color := RGB(100, 130, 175);
  Canvas.TextOut(24, HDR_H + 46, FStatusText);

  PctStr := Format('%d%%', [Round(FCurrentProgress)]);
  Canvas.TextOut(FW - 28 - Canvas.TextWidth(PctStr), HDR_H + 46, PctStr);

  // === ПРОГРЕСС-БАР: во всю ширину, 7px снизу ===
  // Трек (тёмно-синий, почти незаметный)
  R := Rect(0, FH - BAR_H, FW, FH);
  Canvas.Pen.Style   := psClear;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := RGB(180, 205, 235);
  Canvas.FillRect(R);

  // Заполнение (светло-голубой → синий)
  ProgFill := Round(FW * FCurrentProgress / 100);
  if ProgFill > 0 then
  begin
    R := Rect(0, FH - BAR_H, ProgFill, FH);
    GradFill(Canvas, R, RGB(95, 185, 255), RGB(30, 120, 215), True);
  end;

  Canvas.Pen.Style := psSolid;
end;

end.
