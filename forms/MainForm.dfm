object MainForm: TMainForm
  Left = 100
  Top = 50
  Caption = 'SmartGraph'
  ClientHeight = 693
  ClientWidth = 1058
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  WindowState = wsMaximized
  KeyPreview = True
  Menu = MainMenu1
  OnClose = FormClose
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  OnKeyDown = FormKeyDown
  OnMouseWheel = FormMouseWheel
  OnResize = FormResize
  DesignSize = (
    1058
    693)
  TextHeight = 17
  object PaintBox1: TPaintBox
    Left = 0
    Top = 0
    Width = 1058
    Height = 452
    Align = alClient
    OnMouseDown = PaintBox1MouseDown
    OnMouseMove = PaintBox1MouseMove
    OnMouseUp = PaintBox1MouseUp
    OnPaint = PaintBox1Paint
    ExplicitLeft = 210
    ExplicitWidth = 588
    ExplicitHeight = 460
  end
  object PanelGripL: TPanel
    Left = 210
    Top = 0
    Width = 14
    Height = 452
    BevelOuter = bvNone
    TabOrder = 3
    object BtnToggleL: TButton
      Left = 0
      Top = 0
      Width = 14
      Height = 452
      Align = alClient
      Caption = #59243
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe MDL2 Assets'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      OnClick = BtnToggleLClick
    end
  end
  object PanelLeft: TPanel
    Left = 0
    Top = 0
    Width = 210
    Height = 452
    BevelOuter = bvNone
    TabOrder = 0
    object LblMode: TLabel
      Left = 8
      Top = 6
      Width = 194
      Height = 17
      Alignment = taCenter
      AutoSize = False
      Caption = 'Добавить вершину'
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clGrayText
      Font.Height = -11
      Font.Name = 'Segoe UI'
      Font.Style = []
      ParentFont = False
    end
    object BtnAddVert: TButton
      Left = 4
      Top = 26
      Width = 202
      Height = 30
      Caption = 'Добавить вершину'
      TabOrder = 0
      OnClick = BtnAddVertClick
    end
    object BtnAddEdge: TButton
      Left = 4
      Top = 60
      Width = 202
      Height = 30
      Caption = 'Добавить ребро'
      TabOrder = 1
      OnClick = BtnAddEdgeClick
    end
    object BtnDelVert: TButton
      Left = 4
      Top = 94
      Width = 202
      Height = 30
      Caption = 'Удалить вершину'
      TabOrder = 2
      OnClick = BtnDelVertClick
    end
    object BtnDelEdge: TButton
      Left = 4
      Top = 128
      Width = 202
      Height = 30
      Caption = 'Удалить ребро'
      TabOrder = 3
      OnClick = BtnDelEdgeClick
    end
    object BtnMove: TButton
      Left = 4
      Top = 162
      Width = 202
      Height = 30
      Caption = 'Переместить'
      TabOrder = 4
      OnClick = BtnMoveClick
    end
    object BtnSelect: TButton
      Left = 4
      Top = 196
      Width = 202
      Height = 30
      Caption = 'Выделить / изменить'
      TabOrder = 5
      OnClick = BtnSelectClick
    end
    object GrpVertex: TGroupBox
      Left = 4
      Top = 234
      Width = 202
      Height = 280
      Caption = ' Вершина '
      TabOrder = 6
      object LblVSize: TLabel
        Left = 8
        Top = 20
        Width = 47
        Height = 17
        Caption = 'Размер:'
      end
      object LblVBack: TLabel
        Left = 8
        Top = 52
        Width = 27
        Height = 17
        Caption = 'Фон:'
      end
      object LblVBorder: TLabel
        Left = 8
        Top = 120
        Width = 52
        Height = 17
        Caption = 'Граница:'
      end
      object LblVText: TLabel
        Left = 8
        Top = 188
        Width = 34
        Height = 17
        Caption = 'Текст:'
      end
      object LblVLabel: TLabel
        Left = 8
        Top = 256
        Width = 53
        Height = 17
        Caption = 'Надпись:'
      end
      object SpnVSize: TSpinEdit
        Left = 106
        Top = 17
        Width = 86
        Height = 27
        MaxValue = 60
        MinValue = 10
        TabOrder = 0
        Value = 22
        OnChange = SpnVSizeChange
      end
      object CbxVBack: TColorPalette
        Left = 8
        Top = 70
        Width = 186
        Height = 46
        Selected = clWhite
        OnChange = CbxVBackChange
      end
      object CbxVBorder: TColorPalette
        Left = 8
        Top = 138
        Width = 186
        Height = 46
        OnChange = CbxVBorderChange
      end
      object CbxVText: TColorPalette
        Left = 8
        Top = 206
        Width = 186
        Height = 46
        OnChange = CbxVTextChange
      end
      object EdtVLabel: TEdit
        Left = 90
        Top = 253
        Width = 104
        Height = 25
        MaxLength = 40
        TabOrder = 4
        OnChange = EdtVLabelChange
      end
    end
    object GrpEdge: TGroupBox
      Left = 4
      Top = 234
      Width = 202
      Height = 200
      Caption = ' Ребро '
      TabOrder = 7
      object LblEWeight: TLabel
        Left = 8
        Top = 20
        Width = 23
        Height = 17
        Caption = 'Вес:'
      end
      object LblEColor: TLabel
        Left = 8
        Top = 52
        Width = 32
        Height = 17
        Caption = 'Цвет:'
      end
      object LblEDir: TLabel
        Left = 8
        Top = 146
        Width = 186
        Height = 17
        AutoSize = False
        Caption = #8212
      end
      object SpnEWeight: TSpinEdit
        Left = 106
        Top = 17
        Width = 86
        Height = 27
        MaxValue = 9999
        MinValue = 1
        TabOrder = 0
        Value = 1
        OnChange = SpnEWeightChange
      end
      object CbxEColor: TColorPalette
        Left = 8
        Top = 70
        Width = 186
        Height = 46
        OnChange = CbxEColorChange
      end
      object ChkDirected: TCheckBox
        Left = 8
        Top = 120
        Width = 186
        Height = 22
        Caption = 'Ориентированное'
        TabOrder = 2
        OnClick = ChkDirectedClick
      end
      object BtnFlipDir: TButton
        Left = 8
        Top = 166
        Width = 186
        Height = 26
        Caption = '↔  Перевернуть направление'
        Enabled = False
        TabOrder = 3
        OnClick = BtnFlipDirClick
      end
    end
  end
  object PanelGripR: TPanel
    Left = 782
    Top = 0
    Width = 14
    Height = 452
    Anchors = [akTop, akRight]
    BevelOuter = bvNone
    TabOrder = 4
    ExplicitLeft = 780
    object BtnToggleR: TButton
      Left = 0
      Top = 0
      Width = 14
      Height = 452
      Align = alClient
      Caption = #59244
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe MDL2 Assets'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      OnClick = BtnToggleRClick
    end
  end
  object PanelRight: TPanel
    Left = 796
    Top = 0
    Width = 260
    Height = 452
    Anchors = [akTop, akRight]
    BevelOuter = bvNone
    TabOrder = 1
    ExplicitLeft = 794
    object LblAlgo: TLabel
      Left = 6
      Top = 6
      Width = 60
      Height = 17
      Caption = 'Алгоритм:'
    end
    object LblFrom: TLabel
      Left = 6
      Top = 56
      Width = 19
      Height = 17
      Caption = 'Из:'
    end
    object LblTo: TLabel
      Left = 140
      Top = 56
      Width = 20
      Height = 17
      Caption = 'До:'
    end
    object CbxAlgo: TComboBox
      Left = 6
      Top = 25
      Width = 246
      Height = 25
      Style = csDropDownList
      TabOrder = 0
    end
    object CbxFrom: TComboBox
      Left = 40
      Top = 53
      Width = 90
      Height = 25
      Style = csDropDownList
      TabOrder = 1
    end
    object CbxTo: TComboBox
      Left = 158
      Top = 53
      Width = 94
      Height = 25
      Style = csDropDownList
      TabOrder = 2
    end
    object BtnRun: TButton
      Left = 6
      Top = 84
      Width = 246
      Height = 28
      Caption = 'Запустить алгоритм'
      Default = True
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe UI'
      Font.Style = [fsBold]
      ParentFont = False
      TabOrder = 3
      OnClick = BtnRunClick
    end
    object BtnSortAsc: TButton
      Left = 6
      Top = 118
      Width = 120
      Height = 24
      Caption = 'Сорт. ↑ (по возр.)'
      TabOrder = 4
      OnClick = BtnSortAscClick
    end
    object BtnSortDesc: TButton
      Left = 132
      Top = 118
      Width = 120
      Height = 24
      Caption = 'Сорт. ↓ (по убыв.)'
      TabOrder = 5
      OnClick = BtnSortDescClick
    end
    object MemoResults: TMemo
      Left = 6
      Top = 148
      Width = 246
      Height = 300
      ReadOnly = True
      ScrollBars = ssVertical
      TabOrder = 6
    end
  end
  object PanelStep: TPanel
    Left = 0
    Top = 493
    Width = 1058
    Height = 200
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 2
    ExplicitTop = 444
    ExplicitWidth = 1056
    object LblStep: TLabel
      Left = 6
      Top = 6
      Width = 64
      Height = 17
      Caption = 'Шаг 0 из 0'
    end
    object BtnPrev: TButton
      Left = 120
      Top = 2
      Width = 50
      Height = 24
      Caption = #59232
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe MDL2 Assets'
      Font.Style = []
      ParentFont = False
      TabOrder = 0
      OnClick = BtnPrevClick
    end
    object BtnNext: TButton
      Left = 175
      Top = 2
      Width = 50
      Height = 24
      Caption = #59233
      Font.Charset = DEFAULT_CHARSET
      Font.Color = clWindowText
      Font.Height = -13
      Font.Name = 'Segoe MDL2 Assets'
      Font.Style = []
      ParentFont = False
      TabOrder = 1
      OnClick = BtnNextClick
    end
    object BtnPlay: TButton
      Left = 230
      Top = 2
      Width = 80
      Height = 24
      Caption = 'Авто'
      TabOrder = 2
      OnClick = BtnPlayClick
    end
    object MemoStep: TMemo
      Left = 6
      Top = 32
      Width = 380
      Height = 155
      ReadOnly = True
      ScrollBars = ssVertical
      TabOrder = 3
    end
    object GridDist: TStringGrid
      Left = 392
      Top = 6
      Width = 470
      Height = 182
      DefaultColWidth = 45
      DefaultRowHeight = 22
      TabOrder = 4
    end
  end
  object PanelGripB: TPanel
    Left = 0
    Top = 452
    Width = 1058
    Height = 22
    Align = alBottom
    BevelOuter = bvNone
    TabOrder = 5
    ExplicitTop = 403
    ExplicitWidth = 1056
    object BtnToggleB: TButton
      Left = 0
      Top = 0
      Width = 1058
      Height = 22
      Align = alClient
      Caption = 'Шаги алгоритма'
      TabOrder = 0
      OnClick = BtnToggleBClick
      ExplicitWidth = 1056
    end
  end
  object StatusBar1: TStatusBar
    Left = 0
    Top = 474
    Width = 1058
    Height = 19
    Panels = <
      item
        Width = 550
      end
      item
        Text = '100%'
        Width = 70
      end>
    ExplicitTop = 425
    ExplicitWidth = 1056
  end
  object MainMenu1: TMainMenu
    Left = 8
    Top = 460
    object MnuFile: TMenuItem
      Caption = 'Файл'
      object MnuNew: TMenuItem
        Caption = 'Новый'
        ShortCut = 16462
        OnClick = MnuNewClick
      end
      object MnuOpen: TMenuItem
        Caption = 'Открыть...'
        ShortCut = 16463
        OnClick = MnuOpenClick
      end
      object MnuSave: TMenuItem
        Caption = 'Сохранить'
        ShortCut = 16467
        OnClick = MnuSaveClick
      end
      object MnuSaveBmp: TMenuItem
        Caption = 'Сохранить как BMP...'
        OnClick = MnuSaveBmpClick
      end
      object MnuSep1: TMenuItem
        Caption = '-'
      end
      object MnuExportXLS: TMenuItem
        Caption = 'Экспорт в Excel...'
        OnClick = MnuExportXLSClick
      end
      object MnuImportXLS: TMenuItem
        Caption = 'Импорт из Excel...'
        OnClick = MnuImportXLSClick
      end
      object MnuSep2: TMenuItem
        Caption = '-'
      end
      object MnuExit: TMenuItem
        Caption = 'Выход'
        ShortCut = 16499
        OnClick = MnuExitClick
      end
    end
    object MnuEdit: TMenuItem
      Caption = 'Правка'
      object MnuUndo: TMenuItem
        Caption = 'Отменить'
        ShortCut = 16474
        OnClick = MnuUndoClick
      end
      object MnuRedo: TMenuItem
        Caption = 'Повторить'
        ShortCut = 16473
        OnClick = MnuRedoClick
      end
      object MnuEditSep1: TMenuItem
        Caption = '-'
      end
      object MnuSelectAll: TMenuItem
        Caption = 'Выделить всё'
        ShortCut = 16449
        OnClick = MnuSelectAllClick
      end
      object MnuDeleteSelected: TMenuItem
        Caption = 'Удалить выделенное'
        ShortCut = 46
        OnClick = MnuDeleteSelectedClick
      end
    end
    object MnuInsert: TMenuItem
      Caption = 'Вставка'
      object MnuInsChain: TMenuItem
        Caption = 'Цепочка...'
        OnClick = MnuInsChainClick
      end
      object MnuInsCycle: TMenuItem
        Caption = 'Цикл...'
        OnClick = MnuInsCycleClick
      end
      object MnuInsComplete: TMenuItem
        Caption = 'Полный граф K_n...'
        OnClick = MnuInsCompleteClick
      end
      object MnuInsStar: TMenuItem
        Caption = 'Звезда...'
        OnClick = MnuInsStarClick
      end
    end
    object MnuGraph: TMenuItem
      Caption = 'Граф'
      object MnuMatrix: TMenuItem
        Caption = 'Матрицы смежности / инцидентности'
        OnClick = MnuMatrixClick
      end
      object MnuClear: TMenuItem
        Caption = 'Очистить граф'
        OnClick = MnuClearClick
      end
    end
    object MnuAnalysis: TMenuItem
      Caption = 'Анализ'
      object MnuStats: TMenuItem
        Caption = 'Статистика графа'
        OnClick = MnuStatsClick
      end
      object MnuConnectivity: TMenuItem
        Caption = 'Проверить связность'
        OnClick = MnuConnectivityClick
      end
      object MnuCycles: TMenuItem
        Caption = 'Поиск циклов'
        OnClick = MnuCyclesClick
      end
      object MnuMST: TMenuItem
        Caption = 'Минимальное остовное дерево'
        OnClick = MnuMSTClick
      end
    end
    object MnuView: TMenuItem
      Caption = 'Вид'
      object MnuGrid: TMenuItem
        Caption = 'Сетка'
        ShortCut = 16455
        OnClick = MnuGridClick
      end
      object MnuViewSep1: TMenuItem
        Caption = '-'
      end
      object MnuFitGraph: TMenuItem
        Caption = 'Вписать граф'
        ShortCut = 16454
        OnClick = MnuFitGraphClick
      end
      object MnuResetZoom: TMenuItem
        Caption = 'Сброс масштаба'
        ShortCut = 16432
        OnClick = MnuResetZoomClick
      end
      object MnuViewSep2: TMenuItem
        Caption = '-'
      end
      object MnuThemeClassic: TMenuItem
        Caption = 'Тема: Классическая'
        OnClick = MnuThemeClassicClick
      end
      object MnuThemeDark: TMenuItem
        Caption = 'Тема: Тёмная'
        OnClick = MnuThemeDarkClick
      end
      object MnuThemeBlue: TMenuItem
        Caption = 'Тема: Синяя'
        OnClick = MnuThemeBlueClick
      end
      object MnuThemeGreen: TMenuItem
        Caption = 'Тема: Зелёная'
        OnClick = MnuThemeGreenClick
      end
      object MnuViewSep3: TMenuItem
        Caption = '-'
      end
      object MnuBgColor: TMenuItem
        Caption = 'Цвет фона...'
        OnClick = MnuBgColorClick
      end
    end
    object MnuAlgo: TMenuItem
      Caption = 'Алгоритмы'
      object MnuDijkstra: TMenuItem
        Caption = 'Дейкстра'
        OnClick = MnuDijkstraClick
      end
      object MnuDFS: TMenuItem
        Caption = 'DFS (поиск в глубину)'
        OnClick = MnuDFSClick
      end
      object MnuBFS: TMenuItem
        Caption = 'BFS (поиск в ширину)'
        OnClick = MnuBFSClick
      end
    end
    object MnuHelp: TMenuItem
      Caption = 'Справка'
      object MnuAbout: TMenuItem
        Caption = 'О программе'
        OnClick = MnuAboutClick
      end
    end
  end
  object DlgOpen: TOpenDialog
    Filter = 'SmartGraph|*.vert|Все файлы|*.*'
    Left = 8
    Top = 504
  end
  object DlgSave: TSaveDialog
    Filter = 'SmartGraph|*.vert|Все файлы|*.*'
    Left = 56
    Top = 504
  end
  object DlgOpenXLS: TOpenDialog
    Filter = 'Excel|*.xlsx;*.xls|Все файлы|*.*'
    Left = 104
    Top = 504
  end
  object DlgSaveXLS: TSaveDialog
    Filter = 'Excel|*.xlsx|Все файлы|*.*'
    Left = 152
    Top = 504
  end
  object DlgSaveBmp: TSaveDialog
    Filter = 'BMP|*.bmp|Все файлы|*.*'
    Left = 200
    Top = 504
  end
  object DlgBgColor: TColorDialog
    Left = 296
    Top = 504
  end
  object Timer1: TTimer
    Enabled = False
    OnTimer = Timer1Timer
    Left = 248
    Top = 504
  end
end
