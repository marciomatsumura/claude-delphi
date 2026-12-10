object FormPrincipal: TFormPrincipal
  Left = 0
  Top = 0
  Caption = 'Claude Delphi'
  ClientHeight = 586
  ClientWidth = 812
  Color = clBtnFace
  Font.Charset = DEFAULT_CHARSET
  Font.Color = clWindowText
  Font.Height = -13
  Font.Name = 'Segoe UI'
  Font.Style = []
  Position = poScreenCenter
  OnCreate = FormCreate
  OnDestroy = FormDestroy
  TextHeight = 17
  object PageControl: TPageControl
    Left = 0
    Top = 0
    Width = 812
    Height = 586
    ActivePage = TabClaude
    Align = alClient
    TabOrder = 0
    OnChange = PageControlChange
    object TabClaude: TTabSheet
      Caption = 'Claude'
      object MemoConversa: TMemo
        Left = 0
        Top = 0
        Width = 812
        Height = 377
        Align = alClient
        ReadOnly = True
        ScrollBars = ssVertical
        TabOrder = 1
        ExplicitWidth = 804
        ExplicitHeight = 363
      end
      object PanelComando: TPanel
        Left = 0
        Top = 377
        Width = 812
        Height = 172
        Align = alBottom
        BevelOuter = bvNone
        TabOrder = 0
        ExplicitTop = 363
        ExplicitWidth = 804
        object MemoComando: TMemo
          Left = 0
          Top = 0
          Width = 692
          Height = 172
          Align = alClient
          ScrollBars = ssVertical
          TabOrder = 0
          OnKeyDown = MemoComandoKeyDown
          ExplicitWidth = 684
        end
        object PanelBotoes: TPanel
          Left = 692
          Top = 0
          Width = 120
          Height = 172
          Align = alRight
          BevelOuter = bvNone
          TabOrder = 1
          ExplicitLeft = 684
          object ButtonEnviar: TButton
            Left = 8
            Top = 8
            Width = 104
            Height = 32
            Caption = 'Enviar'
            TabOrder = 0
            OnClick = ButtonEnviarClick
          end
          object ButtonNovaConversa: TButton
            Left = 8
            Top = 48
            Width = 104
            Height = 32
            Caption = 'Nova conversa'
            TabOrder = 1
            OnClick = ButtonNovaConversaClick
          end
          object ButtonCancelar: TButton
            Left = 8
            Top = 88
            Width = 104
            Height = 32
            Caption = 'Cancelar'
            Enabled = False
            TabOrder = 2
            OnClick = ButtonCancelarClick
          end
          object ButtonConfiguracaoClaude: TButton
            Left = 8
            Top = 128
            Width = 104
            Height = 32
            Caption = 'Como configurar'
            TabOrder = 3
            OnClick = ButtonConfiguracaoClick
          end
        end
      end
      object StatusBar: TStatusBar
        Left = 0
        Top = 549
        Width = 812
        Height = 19
        Panels = <>
        SimplePanel = True
        ExplicitTop = 535
        ExplicitWidth = 804
      end
    end
    object TabPullRequests: TTabSheet
      Caption = 'Meus PRs'
      ImageIndex = 1
      object PanelPullRequests: TPanel
        Left = 0
        Top = 0
        Width = 812
        Height = 44
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        object LabelPullRequests: TLabel
          Left = 236
          Top = 14
          Width = 4
          Height = 17
        end
        object ButtonAtualizarPullRequests: TButton
          Left = 8
          Top = 6
          Width = 104
          Height = 32
          Caption = 'Atualizar'
          TabOrder = 0
          OnClick = ButtonAtualizarPullRequestsClick
        end
        object ButtonConfiguracaoPullRequests: TButton
          Left = 120
          Top = 6
          Width = 104
          Height = 32
          Caption = 'Como configurar'
          TabOrder = 1
          OnClick = ButtonConfiguracaoClick
        end
      end
      object ListViewPullRequests: TListView
        Left = 0
        Top = 44
        Width = 812
        Height = 524
        Align = alClient
        Columns = <
          item
            Caption = 'Reposit'#243'rio'
            Width = 150
          end
          item
            Caption = 'N'#186
            Width = 60
          end
          item
            Caption = 'T'#237'tulo'
            Width = 420
          end
          item
            Caption = 'Situa'#231#227'o'
            Width = 80
          end
          item
            Caption = 'Atualizado'
            Width = 90
          end>
        ReadOnly = True
        RowSelect = True
        TabOrder = 1
        ViewStyle = vsReport
        OnDblClick = ListViewPullRequestsDblClick
      end
    end
    object TabNovoPullRequest: TTabSheet
      Caption = 'Novo PR'
      ImageIndex = 2
      object MemoPreviaSolicitacao: TMemo
        Left = 432
        Top = 0
        Width = 380
        Height = 524
        Align = alRight
        Font.Charset = DEFAULT_CHARSET
        Font.Color = clWindowText
        Font.Height = -12
        Font.Name = 'Consolas'
        Font.Style = []
        ParentFont = False
        ReadOnly = True
        ScrollBars = ssVertical
        TabOrder = 1
      end
      object ScrollBoxSolicitacao: TScrollBox
        Left = 0
        Top = 0
        Width = 432
        Height = 524
        VertScrollBar.Tracking = True
        Align = alClient
        BorderStyle = bsNone
        TabOrder = 0
        object GroupBoxBranch: TGroupBox
          AlignWithMargins = True
          Left = 3
          Top = 3
          Width = 405
          Height = 216
          Align = alTop
          Caption = 'Reposit'#243'rio e branch'
          TabOrder = 0
          DesignSize = (
            397
            216)
          object LabelBranch: TLabel
            Left = 12
            Top = 24
            Width = 299
            Height = 17
            Caption = 'Branch '#8212' ex.: feature/(123)ajustar-calculo-de-glosa'
          end
          object LabelStatusBranch: TLabel
            Left = 12
            Top = 72
            Width = 373
            Height = 34
            Anchors = [akLeft, akTop, akRight]
            AutoSize = False
            WordWrap = True
            ExplicitWidth = 385
          end
          object LabelRepositorio: TLabel
            Left = 12
            Top = 108
            Width = 349
            Height = 17
            Caption = 'Reposit'#243'rio '#8212' nome da pasta dentro de GitHub, ex.: banco'
          end
          object LabelBase: TLabel
            Left = 12
            Top = 160
            Width = 349
            Height = 17
            Caption = 'Branch de destino '#8212' vazio = branch padr'#227'o do reposit'#243'rio'
          end
          object EditBranch: TEdit
            Left = 12
            Top = 44
            Width = 373
            Height = 25
            Anchors = [akLeft, akTop, akRight]
            TabOrder = 0
            OnChange = EditBranchChange
            ExplicitWidth = 381
          end
          object EditRepositorio: TEdit
            Left = 12
            Top = 128
            Width = 373
            Height = 25
            Anchors = [akLeft, akTop, akRight]
            TabOrder = 1
            OnChange = SolicitacaoChange
            ExplicitWidth = 381
          end
          object EditBase: TEdit
            Left = 12
            Top = 180
            Width = 373
            Height = 25
            Anchors = [akLeft, akTop, akRight]
            TabOrder = 2
            OnChange = SolicitacaoChange
            ExplicitWidth = 381
          end
        end
        object GroupBoxPendentes: TGroupBox
          AlignWithMargins = True
          Left = 3
          Top = 225
          Width = 397
          Height = 108
          Align = alTop
          Caption = 'Altera'#231#245'es pendentes'
          TabOrder = 1
          ExplicitWidth = 405
          DesignSize = (
            397
            108)
          object LabelMensagemCommit: TLabel
            Left = 12
            Top = 52
            Width = 372
            Height = 17
            Caption = 'Mensagem do commit '#8212' Conventional Commits, em portugu'#234's'
            Enabled = False
          end
          object CheckBoxCommitar: TCheckBox
            Left = 12
            Top = 24
            Width = 385
            Height = 20
            Caption = 'Commitar arquivos alterados antes de abrir o PR'
            TabOrder = 0
            OnClick = CheckBoxCommitarClick
          end
          object EditMensagemCommit: TEdit
            Left = 12
            Top = 72
            Width = 373
            Height = 25
            Anchors = [akLeft, akTop, akRight]
            Enabled = False
            TabOrder = 1
            OnChange = EditMensagemCommitChange
            ExplicitWidth = 381
          end
        end
        object GroupBoxPullRequest: TGroupBox
          AlignWithMargins = True
          Left = 3
          Top = 339
          Width = 397
          Height = 264
          Align = alTop
          Caption = 'Pull request'
          TabOrder = 2
          ExplicitWidth = 405
          DesignSize = (
            397
            264)
          object LabelTitulo: TLabel
            Left = 12
            Top = 24
            Width = 282
            Height = 17
            Caption = 'T'#237'tulo '#8212' gerado a partir da branch, pode editar'
          end
          object LabelRevisores: TLabel
            Left = 12
            Top = 104
            Width = 357
            Height = 17
            Caption = 'Revisores '#8212' logins do GitHub separados por v'#237'rgula, sem @'
          end
          object LabelResponsaveis: TLabel
            Left = 12
            Top = 156
            Width = 79
            Height = 17
            Caption = 'Respons'#225'veis'
          end
          object LabelLabels: TLabel
            Left = 12
            Top = 208
            Width = 37
            Height = 17
            Caption = 'Labels'
          end
          object EditTitulo: TEdit
            Left = 12
            Top = 44
            Width = 373
            Height = 25
            Anchors = [akLeft, akTop, akRight]
            TabOrder = 0
            OnChange = EditTituloChange
            ExplicitWidth = 381
          end
          object CheckBoxRascunho: TCheckBox
            Left = 12
            Top = 76
            Width = 385
            Height = 20
            Caption = 'Abrir como rascunho (draft)'
            TabOrder = 1
            OnClick = SolicitacaoChange
          end
          object EditRevisores: TEdit
            Left = 12
            Top = 124
            Width = 373
            Height = 25
            Anchors = [akLeft, akTop, akRight]
            TabOrder = 2
            OnChange = SolicitacaoChange
            ExplicitWidth = 381
          end
          object EditResponsaveis: TEdit
            Left = 12
            Top = 176
            Width = 373
            Height = 25
            Anchors = [akLeft, akTop, akRight]
            TabOrder = 3
            OnChange = SolicitacaoChange
            ExplicitWidth = 381
          end
          object EditLabels: TEdit
            Left = 12
            Top = 228
            Width = 373
            Height = 25
            Anchors = [akLeft, akTop, akRight]
            TabOrder = 4
            OnChange = SolicitacaoChange
            ExplicitWidth = 381
          end
        end
        object GroupBoxDescricao: TGroupBox
          AlignWithMargins = True
          Left = 3
          Top = 609
          Width = 397
          Height = 304
          Align = alTop
          Caption = 'Descri'#231#227'o '#8212' vazio = o Claude monta a partir dos commits'
          TabOrder = 3
          ExplicitWidth = 405
          DesignSize = (
            397
            304)
          object LabelResumo: TLabel
            Left = 12
            Top = 24
            Width = 47
            Height = 17
            Caption = 'Resumo'
          end
          object LabelComoTestar: TLabel
            Left = 12
            Top = 116
            Width = 72
            Height = 17
            Caption = 'Como testar'
          end
          object LabelObservacoes: TLabel
            Left = 12
            Top = 208
            Width = 76
            Height = 17
            Caption = 'Observa'#231#245'es'
          end
          object MemoResumo: TMemo
            Left = 12
            Top = 44
            Width = 373
            Height = 64
            Anchors = [akLeft, akTop, akRight]
            ScrollBars = ssVertical
            TabOrder = 0
            OnChange = SolicitacaoChange
            ExplicitWidth = 381
          end
          object MemoComoTestar: TMemo
            Left = 12
            Top = 136
            Width = 373
            Height = 64
            Anchors = [akLeft, akTop, akRight]
            ScrollBars = ssVertical
            TabOrder = 1
            OnChange = SolicitacaoChange
            ExplicitWidth = 381
          end
          object MemoObservacoes: TMemo
            Left = 12
            Top = 228
            Width = 373
            Height = 64
            Anchors = [akLeft, akTop, akRight]
            ScrollBars = ssVertical
            TabOrder = 2
            OnChange = SolicitacaoChange
            ExplicitWidth = 381
          end
        end
      end
      object PanelSolicitacaoAcoes: TPanel
        Left = 0
        Top = 510
        Width = 804
        Height = 44
        Align = alBottom
        BevelOuter = bvNone
        TabOrder = 2
        ExplicitTop = 524
        ExplicitWidth = 812
        object LabelAvisoSolicitacao: TLabel
          Left = 556
          Top = 14
          Width = 4
          Height = 17
        end
        object ButtonSalvarSolicitacao: TButton
          Left = 8
          Top = 6
          Width = 180
          Height = 32
          Caption = 'Salvar solicitacao-pr.txt'
          TabOrder = 0
          OnClick = ButtonSalvarSolicitacaoClick
        end
        object ButtonCopiarSolicitacao: TButton
          Left = 196
          Top = 6
          Width = 112
          Height = 32
          Caption = 'Copiar conte'#250'do'
          TabOrder = 1
          OnClick = ButtonCopiarSolicitacaoClick
        end
        object ButtonEnviarSolicitacao: TButton
          Left = 316
          Top = 6
          Width = 120
          Height = 32
          Caption = 'Enviar ao Claude'
          TabOrder = 2
          OnClick = ButtonEnviarSolicitacaoClick
        end
        object ButtonConfiguracaoSolicitacao: TButton
          Left = 444
          Top = 6
          Width = 104
          Height = 32
          Caption = 'Como configurar'
          TabOrder = 3
          OnClick = ButtonConfiguracaoClick
        end
      end
    end
    object TabCards: TTabSheet
      Caption = 'Meus cards'
      ImageIndex = 3
      object PanelCards: TPanel
        Left = 0
        Top = 0
        Width = 812
        Height = 44
        Align = alTop
        BevelOuter = bvNone
        TabOrder = 0
        object LabelCards: TLabel
          Left = 456
          Top = 14
          Width = 4
          Height = 17
        end
        object LabelUsuarioCards: TLabel
          Left = 8
          Top = 14
          Width = 45
          Height = 17
          Caption = 'Usu'#225'rio'
        end
        object EditUsuarioCards: TEdit
          Left = 60
          Top = 10
          Width = 160
          Height = 25
          TabOrder = 0
          Text = 'Marcio'
        end
        object ButtonPesquisarCards: TButton
          Left = 228
          Top = 6
          Width = 104
          Height = 32
          Caption = 'Pesquisar'
          TabOrder = 1
          OnClick = ButtonPesquisarCardsClick
        end
        object ButtonConfiguracaoCards: TButton
          Left = 340
          Top = 6
          Width = 104
          Height = 32
          Caption = 'Como configurar'
          TabOrder = 2
          OnClick = ButtonConfiguracaoClick
        end
      end
      object ListViewCards: TListView
        Left = 0
        Top = 44
        Width = 812
        Height = 524
        Align = alClient
        Columns = <
          item
            Caption = 'Card'
            Width = 60
          end
          item
            Caption = 'T'#237'tulo'
            Width = 330
          end
          item
            Caption = 'Quadro'
            Width = 130
          end
          item
            Caption = 'Coluna'
            Width = 180
          end
          item
            Caption = 'Prioridade'
            Width = 80
          end>
        ReadOnly = True
        RowSelect = True
        TabOrder = 1
        ViewStyle = vsReport
      end
    end
    object TabTeams: TTabSheet
      Caption = 'Teams'
      ImageIndex = 4
      object EdgeBrowserTeams: TEdgeBrowser
        Left = 0
        Top = 0
        Width = 812
        Height = 568
        Align = alClient
        TabOrder = 0
        UserDataFolder = '%LOCALAPPDATA%\bds.exe.WebView2'
        OnCreateWebViewCompleted = EdgeBrowserTeamsCreateWebViewCompleted
      end
    end
  end
  object SaveDialogSolicitacao: TSaveDialog
    DefaultExt = 'txt'
    FileName = 'solicitacao-pr.txt'
    Filter = 'Texto (*.txt)|*.txt'
    Options = [ofOverwritePrompt, ofHideReadOnly, ofEnableSizing]
    Left = 641
    Top = 68
  end
end
