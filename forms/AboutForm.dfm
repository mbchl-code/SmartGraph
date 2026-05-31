object AboutWindow: TAboutWindow
  Left = 200
  Top = 150
  BorderStyle = bsDialog
  Caption = 'О программе'
  ClientHeight = 420
  ClientWidth = 580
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
  object LblTitle: TLabel
    Left = 0
    Top = 8
    Width = 580
    Height = 32
    Alignment = taCenter
    AutoSize = False
    Caption = 'SmartGraph'
    Font.Charset = DEFAULT_CHARSET
    Font.Color = clWindowText
    Font.Height = -21
    Font.Name = 'Segoe UI'
    Font.Style = [fsBold]
    ParentFont = False
  end
  object MemoAbout: TMemo
    Left = 8
    Top = 48
    Width = 564
    Height = 326
    ReadOnly = True
    ScrollBars = ssVertical
    WordWrap = True
    TabOrder = 0
  end
  object BtnClose: TButton
    Left = 245
    Top = 382
    Width = 90
    Height = 28
    Caption = 'Закрыть'
    Default = True
    ModalResult = 1
    TabOrder = 1
    OnClick = BtnCloseClick
  end
end
