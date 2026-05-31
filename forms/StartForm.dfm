object StartForm: TStartForm
  Left = 0
  Top = 0
  BorderStyle = bsNone
  ClientHeight = 560
  ClientWidth = 860
  Color = clWhite
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -12
  Font.Name = 'Segoe UI'
  Font.Style = []
  FormStyle = fsStayOnTop
  KeyPreview = True
  Position = poScreenCenter
  StyleElements = []
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnKeyDown = FormKeyDown
  TextHeight = 15
  object LblClose: TLabel
    Left = 830
    Top = 10
    Width = 8
    Height = 19
    Cursor = crHandPoint
    Caption = #59579
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 9868950
    Font.Height = -14
    Font.Name = 'Segoe MDL2 Assets'
    Font.Style = []
    ParentFont = False
    OnClick = LblCloseClick
  end
  object PnlSide: TPanel
    Left = 0
    Top = 0
    Width = 220
    Height = 560
    BevelOuter = bvNone
    Color = clBlack
    ParentBackground = False
    TabOrder = 0
    OnClick = PnlSideClick
    OnMouseLeave = PnlSideMouseLeave
    OnMouseMove = PnlSideMouseMove
  end
  object PnlSep: TPanel
    Left = 220
    Top = 0
    Width = 1
    Height = 560
    BevelOuter = bvNone
    Color = clGray
    ParentBackground = False
    TabOrder = 1
  end
  object PnlHome: TPanel
    Left = 221
    Top = 0
    Width = 639
    Height = 560
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 2
    object LblNewGraph: TLabel
      Left = 32
      Top = 28
      Width = 100
      Height = 17
      Caption = 'Новый граф'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 3355443
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object PbNewGraph: TPaintBox
      Left = 32
      Top = 52
      Width = 140
      Height = 130
      OnClick = PbNewGraphClick
      OnMouseLeave = PbNewGraphMouseLeave
      OnMouseMove = PbNewGraphMouseMove
      OnPaint = PbNewGraphPaint
    end
    object LblHomeTitle: TLabel
      Left = 32
      Top = 200
      Width = 204
      Height = 17
      Caption = 'Последние файлы'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 3355443
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object LblNoRecent: TLabel
      Left = 32
      Top = 268
      Width = 552
      Height = 15
      Caption = 'Нет недавних файлов. Откройте или создайте граф.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGray
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      Visible = False
    end
    object BtnAbout: TButton
      Left = 460
      Top = 22
      Width = 150
      Height = 28
      Caption = 'О программе'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      OnClick = BtnAboutClick
    end
    object LbRecent: TListBox
      Left = 32
      Top = 224
      Width = 575
      Height = 318
      Style = lbOwnerDrawFixed
      BorderStyle = bsNone
      Color = clWhite
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ItemHeight = 56
      ParentFont = False
      TabOrder = 0
      OnDblClick = LbRecentDblClick
      OnDrawItem = LbRecentDrawItem
    end
  end
  object PnlCreate: TPanel
    Left = 221
    Top = 0
    Width = 639
    Height = 560
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 3
    Visible = False
    object LblCreateTitle: TLabel
      Left = 32
      Top = 30
      Width = 257
      Height = 17
      Caption = 'Создать новый граф'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 3355443
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object PbTemplates: TPaintBox
      Left = 0
      Top = 64
      Width = 639
      Height = 496
      OnClick = PbTemplatesClick
      OnMouseLeave = PbTemplatesMouseLeave
      OnMouseMove = PbTemplatesMouseMove
      OnPaint = PbTemplatesPaint
    end
  end
  object PnlOpen: TPanel
    Left = 221
    Top = 0
    Width = 639
    Height = 560
    BevelOuter = bvNone
    Color = clWhite
    ParentBackground = False
    TabOrder = 4
    Visible = False
    object LblOpenTitle: TLabel
      Left = 32
      Top = 30
      Width = 170
      Height = 17
      Caption = 'Открыть граф'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 3355443
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object LblOpenSub: TLabel
      Left = 32
      Top = 136
      Width = 146
      Height = 13
      Caption = 'Недавние файлы'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGray
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object BtnBrowse: TButton
      Left = 32
      Top = 68
      Width = 240
      Height = 46
      Caption = 'Обзор файлов...'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      OnClick = BtnBrowseClick
    end
    object LbRecentOpen: TListBox
      Left = 32
      Top = 160
      Width = 575
      Height = 370
      Style = lbOwnerDrawFixed
      BorderStyle = bsNone
      Color = clWhite
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ItemHeight = 56
      ParentFont = False
      TabOrder = 0
      OnDblClick = LbRecentOpenDblClick
      OnDrawItem = LbRecentDrawItem
    end
  end
  object DlgOpen: TOpenDialog
    DefaultExt = 'vert'
    Filter = 'SmartGraph|*.vert'
    Options = [ofHideReadOnly, ofFileMustExist, ofEnableSizing]
    Left = 800
    Top = 520
  end
end
