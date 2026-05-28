object StartForm: TStartForm
  Left = 0
  Top = 0
  BorderStyle = bsNone
  Caption = ''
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
  OnKeyDown = FormKeyDown
  PixelsPerInch = 96
  TextHeight = 15
  object PnlSide: TPanel
    Left = 0
    Top = 0
    Width = 220
    Height = 560
    BevelOuter = bvNone
    Color = clBlack
    ParentBackground = False
    ParentColor = False
    TabOrder = 0
    OnClick = PnlSideClick
    OnMouseLeave = PnlSideMouseLeave
    OnMouseMove = PnlSideMouseMove
    OnPaint = PnlSidePaint
  end
  object PnlSep: TPanel
    Left = 220
    Top = 0
    Width = 1
    Height = 560
    BevelOuter = bvNone
    Color = clGray
    ParentBackground = False
    ParentColor = False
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
    ParentColor = False
    TabOrder = 2
    object LblHomeTitle: TLabel
      Left = 32
      Top = 30
      Width = 180
      Height = 18
      Caption = 'ПОСЛЕДНИЕ ФАЙЛЫ'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 3355443
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
    end
    object LblNoRecent: TLabel
      Left = 32
      Top = 110
      Width = 400
      Height = 17
      Caption = 'Нет недавних файлов. Откройте или создайте граф.'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGray
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
      Visible = False
    end
    object LbRecent: TListBox
      Left = 32
      Top = 62
      Width = 575
      Height = 470
      BorderStyle = bsNone
      Color = clWhite
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ItemHeight = 56
      ParentFont = False
      Style = lbOwnerDrawFixed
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
    ParentColor = False
    TabOrder = 3
    Visible = False
    object LblCreateTitle: TLabel
      Left = 32
      Top = 30
      Width = 200
      Height = 18
      Caption = 'СОЗДАТЬ НОВЫЙ ГРАФ'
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
    ParentColor = False
    TabOrder = 4
    Visible = False
    object LblOpenTitle: TLabel
      Left = 32
      Top = 30
      Width = 150
      Height = 18
      Caption = 'ОТКРЫТЬ ГРАФ'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = 3355443
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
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
      TabOrder = 0
      OnClick = BtnBrowseClick
    end
    object LblOpenSub: TLabel
      Left = 32
      Top = 136
      Width = 140
      Height = 15
      Caption = 'НЕДАВНИЕ ФАЙЛЫ'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGray
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object LbRecentOpen: TListBox
      Left = 32
      Top = 160
      Width = 575
      Height = 370
      BorderStyle = bsNone
      Color = clWhite
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -12
      Font.Name = 'Segoe UI'
      Font.Style = []
      ItemHeight = 56
      ParentFont = False
      Style = lbOwnerDrawFixed
      TabOrder = 0
      OnDblClick = LbRecentOpenDblClick
      OnDrawItem = LbRecentDrawItem
    end
  end
  object LblClose: TLabel
    Left = 830
    Top = 10
    Width = 20
    Height = 20
    Cursor = crHandPoint
    Caption = 'X'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = 9868950
    Font.Height = -14
    Font.Name = 'Segoe UI'
    Font.Style = []
    ParentFont = False
    OnClick = LblCloseClick
  end
  object DlgOpen: TOpenDialog
    DefaultExt = 'vert'
    Filter = 'SmartGraph|*.vert'
    Options = [ofHideReadOnly, ofFileMustExist, ofEnableSizing]
    Left = 800
    Top = 520
  end
end
