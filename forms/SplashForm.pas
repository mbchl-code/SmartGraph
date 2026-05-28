unit SplashForm;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes,
  Vcl.Graphics, Vcl.Controls, Vcl.Forms, Vcl.ExtCtrls;

type
  TSplashForm = class(TForm)
    AnimTimer: TTimer;
    procedure FormCreate(Sender: TObject);
    procedure FormPaint(Sender: TObject);
    procedure AnimTimerFire(Sender: TObject);
  private
    FCurrentProgress: Double;
    FTargetProgress: Integer;
    FStatusText: string;
    procedure GradFill(ACanvas: TCanvas; ARect: TRect;
      C1, C2: COLORREF; Horizontal: Boolean);
    procedure DrawAppIcon(ACanvas: TCanvas; X, Y, Sz: Integer);
  protected
    procedure CreateParams(var Params: TCreateParams); override;
  public
    procedure SetProgress(AValue: Integer; const AMessage: string);
  end;

var
  SplashForm: TSplashForm;

implementation

{$R *.dfm}

{ Размеры и позиции }
const
  FW         = 520;
  FH         = 300;
  MARGIN     = 36;
  FOOTER_Y   = 242;
  ICON_SZ    = 68;
  ICON_X     = 36;
  ICON_Y     = 87;
  TEXT_X     = ICON_X + ICON_SZ + 18;

{ Узлы иконки-графа (координаты внутри квадрата иконки) }
  NX: array[0..3] of Integer = (13, 53, 14, 52);
  NY: array[0..3] of Integer = (17, 13, 51, 50);

{ Добавляем системную тень (CS_DROPSHADOW) к безрамочному окну }
procedure TSplashForm.CreateParams(var Params: TCreateParams);
begin
  inherited;
  Params.WindowClass.Style := Params.WindowClass.Style or CS_DROPSHADOW;
end;

procedure TSplashForm.FormCreate(Sender: TObject);
begin
  FCurrentProgress := 0;
  FTargetProgress  := 0;
  FStatusText      := 'Инициализация...';
  AnimTimer.Enabled := True;
end;

procedure TSplashForm.SetProgress(AValue: Integer; const AMessage: string);
begin
  FTargetProgress := AValue;
  FStatusText     := AMessage;
  Application.ProcessMessages;
end;

{ Плавное приближение текущего прогресса к целевому (60 fps) }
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

{ Заливка прямоугольника линейным градиентом }
procedure TSplashForm.GradFill(ACanvas: TCanvas; ARect: TRect;
  C1, C2: COLORREF; Horizontal: Boolean);
var
  i, Total: Integer;
  R, G, B: Integer;
begin
  if Horizontal then
    Total := ARect.Right - ARect.Left
  else
    Total := ARect.Bottom - ARect.Top;
  if Total <= 0 then Exit;
  ACanvas.Pen.Style := psClear;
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
    end else
    begin
      R := GetRValue(C1);
      G := GetGValue(C1);
      B := GetBValue(C1);
    end;
    ACanvas.Brush.Color := RGB(R, G, B);
    if Horizontal then
      ACanvas.FillRect(Rect(ARect.Left + i, ARect.Top,
                            ARect.Left + i + 1, ARect.Bottom))
    else
      ACanvas.FillRect(Rect(ARect.Left, ARect.Top + i,
                            ARect.Right, ARect.Top + i + 1));
  end;
  ACanvas.Pen.Style := psSolid;
end;

{ Иконка-граф: синий градиентный квадрат с белыми узлами и рёбрами }
procedure TSplashForm.DrawAppIcon(ACanvas: TCanvas; X, Y, Sz: Integer);
const
  NODE_R = 5;
var
  i: Integer;
begin
  // Фон иконки: градиент сверху (#1E88E5) вниз (#0D47A1)
  GradFill(ACanvas, Rect(X, Y, X + Sz, Y + Sz),
    RGB(30, 136, 229), RGB(13, 71, 161), False);

  // Рёбра графа белым
  ACanvas.Pen.Color := clWhite;
  ACanvas.Pen.Width := 2;
  ACanvas.Pen.Style := psSolid;
  ACanvas.MoveTo(X + NX[0], Y + NY[0]); ACanvas.LineTo(X + NX[1], Y + NY[1]);
  ACanvas.MoveTo(X + NX[0], Y + NY[0]); ACanvas.LineTo(X + NX[2], Y + NY[2]);
  ACanvas.MoveTo(X + NX[1], Y + NY[1]); ACanvas.LineTo(X + NX[3], Y + NY[3]);
  ACanvas.MoveTo(X + NX[2], Y + NY[2]); ACanvas.LineTo(X + NX[3], Y + NY[3]);
  ACanvas.MoveTo(X + NX[0], Y + NY[0]); ACanvas.LineTo(X + NX[3], Y + NY[3]);

  // Узлы: белые кружки с синей обводкой
  ACanvas.Pen.Width := 1;
  ACanvas.Pen.Color := RGB(13, 71, 161);
  ACanvas.Brush.Color := clWhite;
  ACanvas.Brush.Style := bsSolid;
  for i := 0 to 3 do
    ACanvas.Ellipse(X + NX[i] - NODE_R, Y + NY[i] - NODE_R,
                    X + NX[i] + NODE_R, Y + NY[i] + NODE_R);
end;

{ Основная отрисовка }
procedure TSplashForm.FormPaint(Sender: TObject);
var
  R: TRect;
  ProgW, ProgFill: Integer;
  PctStr: string;
begin
  // Белый фон
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := clWhite;
  Canvas.Pen.Style   := psClear;
  Canvas.FillRect(Rect(0, 0, FW, FH));

  // Подвал (очень светло-серый)
  Canvas.Brush.Color := RGB(248, 249, 250);
  Canvas.FillRect(Rect(0, FOOTER_Y, FW, FH));

  // Разделительная линия
  Canvas.Pen.Style := psSolid;
  Canvas.Pen.Color := RGB(218, 220, 224);
  Canvas.Pen.Width := 1;
  Canvas.MoveTo(0, FOOTER_Y);
  Canvas.LineTo(FW, FOOTER_Y);

  // Граница окна
  Canvas.Brush.Style := bsClear;
  Canvas.Pen.Color   := RGB(189, 193, 198);
  Canvas.Rectangle(0, 0, FW, FH);

  // Иконка
  DrawAppIcon(Canvas, ICON_X, ICON_Y, ICON_SZ);

  // Название приложения
  Canvas.Brush.Style := bsClear;
  Canvas.Font.Name   := 'Segoe UI';
  Canvas.Font.Size   := 26;
  Canvas.Font.Style  := [fsBold];
  Canvas.Font.Color  := RGB(26, 26, 26);
  Canvas.TextOut(TEXT_X, ICON_Y + 4, 'SmartGraph');

  // Подзаголовок
  Canvas.Font.Size  := 11;
  Canvas.Font.Style := [];
  Canvas.Font.Color := RGB(117, 117, 117);
  Canvas.TextOut(TEXT_X, ICON_Y + 46, 'Инструмент для задач');
  Canvas.TextOut(TEXT_X, ICON_Y + 65, 'на графах');

  // Версия (правый верхний угол белой области)
  Canvas.Font.Size  := 9;
  Canvas.Font.Color := RGB(189, 193, 198);
  Canvas.TextOut(FW - MARGIN - Canvas.TextWidth('v 1.0'), 18, 'v 1.0');

  // Текст статуса в подвале
  Canvas.Font.Size  := 10;
  Canvas.Font.Color := RGB(117, 117, 117);
  Canvas.TextOut(MARGIN, FOOTER_Y + 10, FStatusText);

  // Процент (выравнивание вправо)
  PctStr := Format('%d%%', [Round(FCurrentProgress)]);
  Canvas.TextOut(FW - MARGIN - Canvas.TextWidth(PctStr), FOOTER_Y + 10, PctStr);

  // Трек прогресс-бара
  R := Rect(MARGIN, FOOTER_Y + 34, FW - MARGIN, FOOTER_Y + 44);
  Canvas.Pen.Style   := psClear;
  Canvas.Brush.Style := bsSolid;
  Canvas.Brush.Color := RGB(224, 224, 224);
  Canvas.FillRect(R);

  // Заполнение прогресс-бара (синий градиент слева направо)
  ProgW    := FW - MARGIN * 2;
  ProgFill := Round(ProgW * FCurrentProgress / 100);
  if ProgFill > 0 then
  begin
    R := Rect(MARGIN, FOOTER_Y + 34, MARGIN + ProgFill, FOOTER_Y + 44);
    GradFill(Canvas, R,
      RGB(30, 136, 229), RGB(21, 101, 192), True);
  end;

  Canvas.Pen.Style := psSolid;
end;

end.
