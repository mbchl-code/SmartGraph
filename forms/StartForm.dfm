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
  OnKeyDown = FormKeyDown
  TextHeight = 15
  object LblClose: TLabel
    Left = 830
    Top = 10
    Width = 8
    Height = 19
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
    object LblHomeTitle: TLabel
      Left = 32
      Top = 30
      Width = 204
      Height = 17
      Caption = #1056#1119#1056#1115#1056#1038#1056#8250#1056#8226#1056#8221#1056#1116#1056#152#1056#8226' '#1056#164#1056#1106#1056#8482#1056#8250#1056#171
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
      Width = 552
      Height = 15
      Caption = 
        #1056#1116#1056#181#1057#8218' '#1056#1029#1056#181#1056#1169#1056#176#1056#1030#1056#1029#1056#1105#1057#8230' '#1057#8222#1056#176#1056#8470#1056#187#1056#1109#1056#1030'. '#1056#1115#1057#8218#1056#1108#1057#1026#1056#1109#1056#8470#1057#8218#1056#181' '#1056#1105#1056#187#1056#1105' '#1057#1027 +
        #1056#1109#1056#183#1056#1169#1056#176#1056#8470#1057#8218#1056#181' '#1056#1110#1057#1026#1056#176#1057#8222'.'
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
      Caption = #1056#1038#1056#1115#1056#8212#1056#8221#1056#1106#1056#1118#1056#172' '#1056#1116#1056#1115#1056#8217#1056#171#1056#8482' '#1056#8220#1056#160#1056#1106#1056#164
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
      Caption = #1056#1115#1056#1118#1056#1113#1056#160#1056#171#1056#1118#1056#172' '#1056#8220#1056#160#1056#1106#1056#164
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
      Caption = #1056#1116#1056#8226#1056#8221#1056#1106#1056#8217#1056#1116#1056#152#1056#8226' '#1056#164#1056#1106#1056#8482#1056#8250#1056#171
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
      Caption = #1056#1115#1056#177#1056#183#1056#1109#1057#1026' '#1057#8222#1056#176#1056#8470#1056#187#1056#1109#1056#1030'...'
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
