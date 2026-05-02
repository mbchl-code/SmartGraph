object MatrixWindow: TMatrixWindow
  Left = 150
  Top = 100
  Caption = 'Матрицы графа'
  ClientHeight = 430
  ClientWidth = 680
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  PixelsPerInch = 96
  TextHeight = 16
  object PageControl1: TPageControl
    Left = 0
    Top = 0
    Width = 680
    Height = 390
    Align = alTop
    ActivePage = TabAdj
    TabOrder = 0
    object TabAdj: TTabSheet
      Caption = 'Матрица смежности'
      object GridAdj: TStringGrid
        Left = 0
        Top = 0
        Width = 672
        Height = 360
        Align = alClient
        DefaultColWidth = 45
        DefaultRowHeight = 22
        FixedCols = 1
        FixedRows = 1
        ScrollBars = ssBoth
        TabOrder = 0
      end
    end
    object TabInc: TTabSheet
      Caption = 'Матрица инцидентности'
      object GridInc: TStringGrid
        Left = 0
        Top = 0
        Width = 672
        Height = 360
        Align = alClient
        DefaultColWidth = 45
        DefaultRowHeight = 22
        FixedCols = 1
        FixedRows = 1
        ScrollBars = ssBoth
        TabOrder = 0
      end
    end
  end
  object BtnClose: TButton
    Left = 295
    Top = 396
    Width = 90
    Height = 28
    Caption = 'Закрыть'
    Default = True
    ModalResult = 1
    TabOrder = 1
    OnClick = BtnCloseClick
  end
end
