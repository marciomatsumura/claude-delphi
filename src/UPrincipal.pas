unit UPrincipal;

interface

uses
  Winapi.Windows, Winapi.Messages, System.SysUtils, System.Classes, Vcl.Controls, Vcl.Forms, Vcl.StdCtrls,
  Vcl.ExtCtrls, Vcl.ComCtrls, Vcl.Dialogs, UExecutorClaude, UPullRequests, USolicitacaoPullRequest,
  UCardsBusinessmap, Vcl.Edge, Winapi.WebView2, Winapi.ActiveX;

type
  TFormPrincipal = class(TForm)
    PageControl: TPageControl;
    TabClaude: TTabSheet;
    TabPullRequests: TTabSheet;
    PanelPullRequests: TPanel;
    LabelPullRequests: TLabel;
    ButtonAtualizarPullRequests: TButton;
    ListViewPullRequests: TListView;
    MemoConversa: TMemo;
    PanelComando: TPanel;
    MemoComando: TMemo;
    PanelBotoes: TPanel;
    ButtonEnviar: TButton;
    ButtonNovaConversa: TButton;
    ButtonCancelar: TButton;
    StatusBar: TStatusBar;
    TabNovoPullRequest: TTabSheet;
    PanelSolicitacaoAcoes: TPanel;
    ButtonSalvarSolicitacao: TButton;
    ButtonCopiarSolicitacao: TButton;
    ButtonEnviarSolicitacao: TButton;
    LabelAvisoSolicitacao: TLabel;
    MemoPreviaSolicitacao: TMemo;
    ScrollBoxSolicitacao: TScrollBox;
    GroupBoxBranch: TGroupBox;
    LabelBranch: TLabel;
    EditBranch: TEdit;
    LabelStatusBranch: TLabel;
    LabelRepositorio: TLabel;
    EditRepositorio: TEdit;
    LabelBase: TLabel;
    EditBase: TEdit;
    GroupBoxPendentes: TGroupBox;
    CheckBoxCommitar: TCheckBox;
    LabelMensagemCommit: TLabel;
    EditMensagemCommit: TEdit;
    GroupBoxPullRequest: TGroupBox;
    LabelTitulo: TLabel;
    EditTitulo: TEdit;
    CheckBoxRascunho: TCheckBox;
    LabelRevisores: TLabel;
    EditRevisores: TEdit;
    LabelResponsaveis: TLabel;
    EditResponsaveis: TEdit;
    LabelLabels: TLabel;
    EditLabels: TEdit;
    GroupBoxDescricao: TGroupBox;
    LabelResumo: TLabel;
    MemoResumo: TMemo;
    LabelComoTestar: TLabel;
    MemoComoTestar: TMemo;
    LabelObservacoes: TLabel;
    MemoObservacoes: TMemo;
    TabCards: TTabSheet;
    PanelCards: TPanel;
    LabelCards: TLabel;
    ButtonPesquisarCards: TButton;
    LabelUsuarioCards: TLabel;
    EditUsuarioCards: TEdit;
    ListViewCards: TListView;
    ButtonConfiguracaoClaude: TButton;
    ButtonConfiguracaoPullRequests: TButton;
    ButtonConfiguracaoSolicitacao: TButton;
    ButtonConfiguracaoCards: TButton;
    SaveDialogSolicitacao: TSaveDialog;
    TabTeams: TTabSheet;
    EdgeBrowserTeams: TEdgeBrowser;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure ButtonEnviarClick(Sender: TObject);
    procedure ButtonNovaConversaClick(Sender: TObject);
    procedure ButtonCancelarClick(Sender: TObject);
    procedure MemoComandoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure PageControlChange(Sender: TObject);
    procedure ButtonAtualizarPullRequestsClick(Sender: TObject);
    procedure ListViewPullRequestsDblClick(Sender: TObject);
    procedure EditBranchChange(Sender: TObject);
    procedure EditTituloChange(Sender: TObject);
    procedure EditMensagemCommitChange(Sender: TObject);
    procedure CheckBoxCommitarClick(Sender: TObject);
    procedure SolicitacaoChange(Sender: TObject);
    procedure ButtonSalvarSolicitacaoClick(Sender: TObject);
    procedure ButtonCopiarSolicitacaoClick(Sender: TObject);
    procedure ButtonEnviarSolicitacaoClick(Sender: TObject);
    procedure ButtonPesquisarCardsClick(Sender: TObject);
    procedure ButtonConfiguracaoClick(Sender: TObject);
    procedure EdgeBrowserTeamsCreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HRESULT);
  private
    FExecutavel: string;
    FPastaTrabalho: string;
    FPastaGitHub: string;
    FSessao: TSessaoClaude;
    FRecebeuTexto: Boolean;
    FAguardando: Boolean;
    FPullRequests: TArray<TPullRequest>;
    FPullRequestsCarregados: Boolean;
    FTituloEditado: Boolean;
    FMensagemCommitEditada: Boolean;
    FPreenchendoSolicitacao: Boolean;
    FCardsCarregados: Boolean;
    FTeamsCarregado: Boolean;
    procedure CriarSessao;
    procedure CarregarCards;
    procedure AtualizarBranch;
    procedure AtualizarPreviaSolicitacao;
    function LerSolicitacao: TSolicitacaoPullRequest;
    function SolicitacaoCompleta: Boolean;
    procedure CarregarPullRequests;
    procedure AcrescentarNaConversa(const ATexto: string);
    procedure DefinirAguardando(AAguardando: Boolean);
    procedure SuspenderTeams(ASuspender: Boolean);
  end;

var
  FormPrincipal: TFormPrincipal;

implementation

{$R *.dfm}

uses
  System.IOUtils, Winapi.ShellAPI, Vcl.Graphics, Vcl.Clipbrd, Winapi.TlHelp32, Winapi.PsAPI;

type
  // O Winapi.WebView2 do Delphi 11 só declara a ICoreWebView2 base. Os métodos da _2 ficam aqui apenas para manter a
  // ordem da vtable até o TrySuspend da _3.
  ICoreWebView2TrySuspendCompletedHandler = interface(IUnknown)
    ['{00F206A7-9D17-4605-91F6-4E8E4DE192E3}']
    function Invoke(errorCode: HResult; isSuccessful: Integer): HResult; stdcall;
  end;

  ICoreWebView2_2 = interface(ICoreWebView2)
    ['{9E8F0CF8-E670-4B5E-B2BC-73E061E3184C}']
    function add_WebResourceResponseReceived(const eventHandler: IUnknown; out token: EventRegistrationToken): HResult;
      stdcall;
    function remove_WebResourceResponseReceived(token: EventRegistrationToken): HResult; stdcall;
    function NavigateWithWebResourceRequest(const Request: ICoreWebView2WebResourceRequest): HResult; stdcall;
    function add_DOMContentLoaded(const eventHandler: IUnknown; out token: EventRegistrationToken): HResult; stdcall;
    function remove_DOMContentLoaded(token: EventRegistrationToken): HResult; stdcall;
    function Get_CookieManager(out CookieManager: IUnknown): HResult; stdcall;
    function Get_Environment(out Environment: ICoreWebView2Environment): HResult; stdcall;
  end;

  ICoreWebView2_3 = interface(ICoreWebView2_2)
    ['{A0D6DF20-3B92-416D-AA0C-437A9C727857}']
    function TrySuspend(const handler: ICoreWebView2TrySuspendCompletedHandler): HResult; stdcall;
    function Resume: HResult; stdcall;
  end;

  TSuspensaoTeamsConcluida = class(TInterfacedObject, ICoreWebView2TrySuspendCompletedHandler)
  private
    FProcessoNavegador: Cardinal;
  public
    constructor Create(AProcessoNavegador: Cardinal);
    function Invoke(errorCode: HResult; isSuccessful: Integer): HResult; stdcall;
  end;

procedure EsvaziarMemoriaProcesso(AProcesso: Cardinal);
var
  LHandle: THandle;
begin
  LHandle := OpenProcess(PROCESS_QUERY_INFORMATION or PROCESS_SET_QUOTA, False, AProcesso);
  if LHandle = 0 then
    Exit;
  try
    EmptyWorkingSet(LHandle);
  finally
    CloseHandle(LHandle);
  end;
end;

constructor TSuspensaoTeamsConcluida.Create(AProcessoNavegador: Cardinal);
begin
  inherited Create;
  FProcessoNavegador := AProcessoNavegador;
end;

function TSuspensaoTeamsConcluida.Invoke(errorCode: HResult; isSuccessful: Integer): HResult;
var
  LSnapshot: THandle;
  LEntrada: TProcessEntry32;
begin
  Result := S_OK;
  // Se não suspender (chamada ou áudio em andamento), o Teams segue rodando normalmente.
  if isSuccessful = 0 then
    Exit;

  // Suspender não devolve a RAM já ocupada. Como o app do Teams faz em segundo plano, tira da RAM física o processo
  // do navegador e os filhos dele (páginas, GPU); o Windows traz de volta sob demanda ao reabrir a aba.
  EsvaziarMemoriaProcesso(FProcessoNavegador);
  LSnapshot := CreateToolhelp32Snapshot(TH32CS_SNAPPROCESS, 0);
  if LSnapshot = INVALID_HANDLE_VALUE then
    Exit;
  try
    LEntrada.dwSize := SizeOf(LEntrada);
    if Process32First(LSnapshot, LEntrada) then
      repeat
        if LEntrada.th32ParentProcessID = FProcessoNavegador then
          EsvaziarMemoriaProcesso(LEntrada.th32ProcessID);
      until not Process32Next(LSnapshot, LEntrada);
  finally
    CloseHandle(LSnapshot);
  end;
end;

const
  CONFIGURACAO_CLAUDE =
    'Para a aba Claude funcionar:' + sLineBreak + sLineBreak +
    '1. Instale o Claude Code CLI. O app procura o claude.exe em %USERPROFILE%\.local\bin e, se não achar, no PATH.' +
    sLineBreak +
    '2. Faça login: abra um terminal, rode "claude" e entre com a conta Claude da organização.' + sLineBreak +
    '3. Feche e abra o app de novo depois de instalar. Sem o Claude Code, os botões Enviar e Nova conversa ficam ' +
    'desabilitados.' + sLineBreak + sLineBreak +
    'A conversa roda na pasta %APPDATA%\claude-delphi, criada sozinha, sem ferramentas e sem conectores: o Claude ' +
    'só responde, não lê nem altera arquivos.';

  CONFIGURACAO_PULL_REQUESTS =
    'Para a aba Meus PRs funcionar:' + sLineBreak + sLineBreak +
    '1. Instale o GitHub CLI (gh) e deixe-o no PATH.' + sLineBreak +
    '2. Faça login: rode "gh auth login" num terminal, com a conta GitHub que tem acesso aos repositórios.' +
    sLineBreak +
    '3. Teste com "gh search prs --author=@me --state=open": se listar seus PRs, a aba também lista.' +
    sLineBreak + sLineBreak +
    'A aba mostra os PRs abertos de sua autoria em todos os repositórios. Duplo clique abre o PR no navegador.';

  CONFIGURACAO_SOLICITACAO =
    'Para a aba Novo PR funcionar:' + sLineBreak + sLineBreak +
    '1. Claude Code instalado e com login (veja o manual da aba Claude).' + sLineBreak +
    '2. GitHub CLI com login (veja o manual da aba Meus PRs).' + sLineBreak +
    '3. Git instalado, com permissão de push no repositório.' + sLineBreak +
    '4. O repositório clonado em Documentos\GitHub\<nome do repositório>: o campo Repositório é o nome dessa pasta.' +
    sLineBreak +
    '5. A branch do campo Branch já criada e ativa nessa pasta. O Claude não troca de branch.' + sLineBreak +
    sLineBreak +
    'Salvar e Copiar não precisam de nada disso: geram o texto da solicitação para usar em outro chat. Enviar ao ' +
    'Claude pede confirmação antes do push. O Claude só pode rodar status, log, diff, fetch, add, commit e ' +
    '"push -u origin" do git, e repo view e pr create/view/list do gh; não lê arquivos do repositório.';

  CONFIGURACAO_CARDS =
    'Para a aba Meus cards funcionar:' + sLineBreak + sLineBreak +
    '1. Claude Code instalado e com login na conta Claude da organização (veja o manual da aba Claude).' +
    sLineBreak +
    '2. Conector do Businessmap conectado na sua conta Claude: em claude.ai, Configurações > Conectores, ' +
    'Businessmap > Conectar, e entre com seu usuário do Businessmap.' + sLineBreak +
    '3. Teste com "claude mcp list" num terminal: deve aparecer "claude.ai Businessmap" como Connected.' +
    sLineBreak +
    '4. No campo Usuário, informe o nome de usuário do Businessmap (o que aparece no card como responsável) e ' +
    'clique em Pesquisar.' + sLineBreak + sLineBreak +
    'A consulta usa o modelo Haiku e leva uns 20 segundos. Lista só os cards ativos em que o usuário é o ' +
    'responsável.';

procedure TFormPrincipal.FormCreate(Sender: TObject);
begin
  FExecutavel := LocalizarClaude;
  FPastaTrabalho := TPath.Combine(TPath.GetHomePath, 'claude-delphi');
  ForceDirectories(FPastaTrabalho);

  if FExecutavel = '' then
  begin
    StatusBar.SimpleText := 'Claude Code não encontrado. Instale o Claude Code CLI e faça login.';
    ButtonEnviar.Enabled := False;
    ButtonNovaConversa.Enabled := False;
  end
  else
    CriarSessao;

  FPastaGitHub := TPath.Combine(TPath.GetDocumentsPath, 'GitHub');
  SaveDialogSolicitacao.InitialDir := FPastaGitHub;
  ButtonEnviarSolicitacao.Enabled := FExecutavel <> '';
  AtualizarBranch;
  AtualizarPreviaSolicitacao;
end;

procedure TFormPrincipal.FormDestroy(Sender: TObject);
begin
  FSessao.Free;
end;

procedure TFormPrincipal.CriarSessao;
begin
  FreeAndNil(FSessao);
  FSessao := TSessaoClaude.Create(FExecutavel, FPastaTrabalho,
    procedure(const ATexto: string)
    begin
      TThread.Queue(nil,
        procedure
        begin
          // Descarta o que chega depois de um cancelamento.
          if not FAguardando then
            Exit;
          FRecebeuTexto := True;
          AcrescentarNaConversa(AdjustLineBreaks(ATexto));
        end);
    end,
    procedure(AErro: Boolean; const ATexto: string)
    begin
      TThread.Queue(nil,
        procedure
        begin
          if AErro then
            AcrescentarNaConversa(sLineBreak + 'Erro: ' + ATexto)
          else if not FRecebeuTexto then
            AcrescentarNaConversa(AdjustLineBreaks(ATexto));
          AcrescentarNaConversa(sLineBreak + sLineBreak);
          DefinirAguardando(False);
        end);
    end);
  DefinirAguardando(False);
end;

procedure TFormPrincipal.AcrescentarNaConversa(const ATexto: string);
begin
  MemoConversa.SelStart := MemoConversa.GetTextLen;
  MemoConversa.SelText := ATexto;
  MemoConversa.Perform(EM_SCROLLCARET, 0, 0);
end;

procedure TFormPrincipal.DefinirAguardando(AAguardando: Boolean);
begin
  FAguardando := AAguardando;
  ButtonCancelar.Enabled := AAguardando;
  ButtonEnviar.Enabled := not AAguardando;
  ButtonNovaConversa.Enabled := not AAguardando;
  MemoComando.ReadOnly := AAguardando;
  if AAguardando then
    StatusBar.SimpleText := 'Aguardando resposta do Claude...'
  else
    StatusBar.SimpleText := 'Pronto. Ctrl+Enter envia.';
end;

procedure TFormPrincipal.ButtonEnviarClick(Sender: TObject);
var
  LPergunta: string;
begin
  LPergunta := Trim(MemoComando.Text);
  if LPergunta = '' then
    Exit;

  AcrescentarNaConversa('Você:' + sLineBreak + LPergunta + sLineBreak + sLineBreak + 'Claude:' + sLineBreak);
  MemoComando.Clear;
  FRecebeuTexto := False;
  DefinirAguardando(True);
  try
    FSessao.Enviar(LPergunta);
  except
    on E: Exception do
    begin
      AcrescentarNaConversa('Erro: ' + E.Message + sLineBreak + sLineBreak);
      DefinirAguardando(False);
    end;
  end;
end;

procedure TFormPrincipal.ButtonNovaConversaClick(Sender: TObject);
begin
  MemoConversa.Clear;
  CriarSessao;
end;

procedure TFormPrincipal.ButtonCancelarClick(Sender: TObject);
begin
  FSessao.Cancelar;
  AcrescentarNaConversa(sLineBreak + '[resposta cancelada]' + sLineBreak + sLineBreak);
  DefinirAguardando(False);
end;

procedure TFormPrincipal.PageControlChange(Sender: TObject);
begin
  if FTeamsCarregado then
    SuspenderTeams(PageControl.ActivePage <> TabTeams);

  if (PageControl.ActivePage = TabPullRequests) and not FPullRequestsCarregados then
    CarregarPullRequests
  else if (PageControl.ActivePage = TabCards) and not FCardsCarregados then
    CarregarCards
  else if (PageControl.ActivePage = TabTeams) and not FTeamsCarregado then
  begin
    FTeamsCarregado := True;
    // Pasta fixa para o login do Teams sobreviver ao fechar o app.
    EdgeBrowserTeams.UserDataFolder := TPath.Combine(FPastaTrabalho, 'WebView2');
    EdgeBrowserTeams.Navigate('https://teams.microsoft.com');
  end;
end;

procedure TFormPrincipal.EdgeBrowserTeamsCreateWebViewCompleted(Sender: TCustomEdgeBrowser; AResult: HRESULT);
begin
  if not Succeeded(AResult) then
  begin
    FTeamsCarregado := False;
    MessageDlg('Não foi possível abrir o Teams (erro ' + IntToHex(AResult, 8) + ').' + sLineBreak + sLineBreak +
      'Verifique se o Microsoft Edge WebView2 Runtime está instalado e se o arquivo WebView2Loader.dll está na ' +
      'mesma pasta do ClaudeDelphi.exe.', mtError, [mbOK], 0);
  end;
end;

procedure TFormPrincipal.SuspenderTeams(ASuspender: Boolean);
var
  LWebView: ICoreWebView2_3;
  LProcessoNavegador: SYSUINT;
begin
  if not EdgeBrowserTeams.WebViewCreated or
    not Supports(EdgeBrowserTeams.DefaultInterface, ICoreWebView2_3, LWebView) then
    Exit;

  // O WebView só suspende oculto, e esconder a aba não oculta o TEdgeBrowser.
  EdgeBrowserTeams.ControllerInterface.Set_IsVisible(Integer(LongBool(not ASuspender)));
  if ASuspender then
  begin
    LWebView.Get_BrowserProcessId(LProcessoNavegador);
    LWebView.TrySuspend(TSuspensaoTeamsConcluida.Create(LProcessoNavegador));
  end
  else
    LWebView.Resume;
end;

procedure TFormPrincipal.ButtonConfiguracaoClick(Sender: TObject);
var
  LTexto: string;
begin
  if Sender = ButtonConfiguracaoClaude then
    LTexto := CONFIGURACAO_CLAUDE
  else if Sender = ButtonConfiguracaoPullRequests then
    LTexto := CONFIGURACAO_PULL_REQUESTS
  else if Sender = ButtonConfiguracaoSolicitacao then
    LTexto := CONFIGURACAO_SOLICITACAO
  else
    LTexto := CONFIGURACAO_CARDS;
  MessageDlg(LTexto, mtInformation, [mbOK], 0);
end;

procedure TFormPrincipal.ButtonPesquisarCardsClick(Sender: TObject);
begin
  CarregarCards;
end;

procedure TFormPrincipal.CarregarCards;
var
  LExecutavel, LPasta, LUsuario: string;
begin
  if FExecutavel = '' then
  begin
    LabelCards.Caption := 'Claude Code não encontrado.';
    Exit;
  end;

  FCardsCarregados := True;
  ButtonPesquisarCards.Enabled := False;
  LabelCards.Caption := 'Consultando o Businessmap pelo Claude...';
  LExecutavel := FExecutavel;
  LPasta := FPastaTrabalho;
  LUsuario := Trim(EditUsuarioCards.Text);

  TThread.CreateAnonymousThread(
    procedure
    var
      LLista: TArray<TCardBusinessmap>;
      LErro: string;
      LExibir: TThreadProcedure;
    begin
      LErro := '';
      try
        LLista := BuscarMeusCards(LExecutavel, LPasta, LUsuario);
      except
        on E: Exception do
          LErro := E.Message;
      end;

      LExibir :=
        procedure
        var
          LCard: TCardBusinessmap;
          LItem: TListItem;
        begin
          ButtonPesquisarCards.Enabled := True;
          if LErro <> '' then
          begin
            LabelCards.Caption := LErro;
            Exit;
          end;

          ListViewCards.Items.BeginUpdate;
          try
            ListViewCards.Items.Clear;
            for LCard in LLista do
            begin
              LItem := ListViewCards.Items.Add;
              LItem.Caption := IntToStr(LCard.Id);
              LItem.SubItems.Add(LCard.Titulo);
              LItem.SubItems.Add(LCard.Quadro);
              LItem.SubItems.Add(LCard.Coluna);
              LItem.SubItems.Add(LCard.Prioridade);
            end;
          finally
            ListViewCards.Items.EndUpdate;
          end;
          LabelCards.Caption := Format('%d cards ativos de %s.', [Length(LLista), LUsuario]);
        end;
      TThread.Queue(nil, LExibir);
    end).Start;
end;

procedure TFormPrincipal.ButtonAtualizarPullRequestsClick(Sender: TObject);
begin
  CarregarPullRequests;
end;

procedure TFormPrincipal.CarregarPullRequests;
begin
  FPullRequestsCarregados := True;
  ButtonAtualizarPullRequests.Enabled := False;
  LabelPullRequests.Caption := 'Consultando o GitHub...';

  TThread.CreateAnonymousThread(
    procedure
    var
      LLista: TArray<TPullRequest>;
      LErro: string;
      LExibir: TThreadProcedure;
    begin
      LErro := '';
      try
        LLista := BuscarMeusPullRequests;
      except
        on E: Exception do
          LErro := E.Message;
      end;

      LExibir :=
        procedure
        var
          LPullRequest: TPullRequest;
          LItem: TListItem;
        begin
          ButtonAtualizarPullRequests.Enabled := True;
          if LErro <> '' then
          begin
            LabelPullRequests.Caption := LErro;
            Exit;
          end;

          FPullRequests := LLista;
          ListViewPullRequests.Items.BeginUpdate;
          try
            ListViewPullRequests.Items.Clear;
            for LPullRequest in FPullRequests do
            begin
              LItem := ListViewPullRequests.Items.Add;
              LItem.Caption := LPullRequest.Repositorio;
              LItem.SubItems.Add(IntToStr(LPullRequest.Numero));
              LItem.SubItems.Add(LPullRequest.Titulo);
              LItem.SubItems.Add(LPullRequest.Situacao);
              LItem.SubItems.Add(FormatDateTime('dd/mm/yyyy', LPullRequest.Atualizado));
            end;
          finally
            ListViewPullRequests.Items.EndUpdate;
          end;
          LabelPullRequests.Caption := Format('%d PRs abertos. Duplo clique abre no navegador.', [Length(FPullRequests)]);
        end;
      TThread.Queue(nil, LExibir);
    end).Start;
end;

procedure TFormPrincipal.ListViewPullRequestsDblClick(Sender: TObject);
begin
  if ListViewPullRequests.Selected <> nil then
    ShellExecute(Handle, 'open', PChar(FPullRequests[ListViewPullRequests.Selected.Index].Url), nil, nil, SW_SHOWNORMAL);
end;

procedure TFormPrincipal.AtualizarBranch;
var
  LBranch: TBranchPullRequest;
begin
  LBranch := AnalisarBranch(Trim(EditBranch.Text));
  if Trim(EditBranch.Text) = '' then
    LabelStatusBranch.Caption := ''
  else if LBranch.Valida then
  begin
    LabelStatusBranch.Caption := 'Tipo: ' + LBranch.Tipo + ' · Chamado: ' + LBranch.Chamado + ' · Descrição: ' +
      LBranch.Descricao;
    LabelStatusBranch.Font.Color := clGreen;
  end
  else
  begin
    LabelStatusBranch.Caption := 'Fora do padrão <tipo>/(<id Businessmap>)<descricao>. Tipos: ' +
      string.Join(', ', TIPOS_BRANCH) + '. Sem chamado use (0).';
    LabelStatusBranch.Font.Color := clRed;
  end;

  // Os textos gerados não podem marcar o campo como editado pelo usuário.
  FPreenchendoSolicitacao := True;
  try
    if not FTituloEditado then
      EditTitulo.Text := TituloDaBranch(Trim(EditBranch.Text));
    if not FMensagemCommitEditada then
      EditMensagemCommit.Text := MensagemCommitDaBranch(LBranch);
  finally
    FPreenchendoSolicitacao := False;
  end;
end;

function TFormPrincipal.LerSolicitacao: TSolicitacaoPullRequest;
begin
  Result.Repositorio := EditRepositorio.Text;
  Result.Branch := EditBranch.Text;
  Result.Base := EditBase.Text;
  Result.CommitarPendentes := CheckBoxCommitar.Checked;
  Result.MensagemCommit := EditMensagemCommit.Text;
  Result.Titulo := EditTitulo.Text;
  Result.Rascunho := CheckBoxRascunho.Checked;
  Result.Revisores := EditRevisores.Text;
  Result.Responsaveis := EditResponsaveis.Text;
  Result.Labels := EditLabels.Text;
  Result.Resumo := MemoResumo.Text;
  Result.ComoTestar := MemoComoTestar.Text;
  Result.Observacoes := MemoObservacoes.Text;
end;

procedure TFormPrincipal.AtualizarPreviaSolicitacao;
begin
  MemoPreviaSolicitacao.Text := GerarTextoSolicitacao(LerSolicitacao);
end;

function TFormPrincipal.SolicitacaoCompleta: Boolean;
var
  LFaltando: string;
begin
  LFaltando := PendenciasSolicitacao(LerSolicitacao);
  Result := LFaltando = '';
  if not Result then
    LabelAvisoSolicitacao.Caption := 'Preencha: ' + LFaltando + '.';
end;

procedure TFormPrincipal.EditBranchChange(Sender: TObject);
begin
  AtualizarBranch;
  AtualizarPreviaSolicitacao;
end;

procedure TFormPrincipal.EditTituloChange(Sender: TObject);
begin
  if not FPreenchendoSolicitacao then
    FTituloEditado := Trim(EditTitulo.Text) <> '';
  AtualizarPreviaSolicitacao;
end;

procedure TFormPrincipal.EditMensagemCommitChange(Sender: TObject);
begin
  if not FPreenchendoSolicitacao then
    FMensagemCommitEditada := Trim(EditMensagemCommit.Text) <> '';
  AtualizarPreviaSolicitacao;
end;

procedure TFormPrincipal.CheckBoxCommitarClick(Sender: TObject);
begin
  LabelMensagemCommit.Enabled := CheckBoxCommitar.Checked;
  EditMensagemCommit.Enabled := CheckBoxCommitar.Checked;
  AtualizarPreviaSolicitacao;
end;

procedure TFormPrincipal.SolicitacaoChange(Sender: TObject);
begin
  AtualizarPreviaSolicitacao;
end;

procedure TFormPrincipal.ButtonSalvarSolicitacaoClick(Sender: TObject);
begin
  if not SolicitacaoCompleta or not SaveDialogSolicitacao.Execute then
    Exit;

  // UTF-8 sem BOM, como o arquivo gerado pela página HTML.
  TFile.WriteAllBytes(SaveDialogSolicitacao.FileName, TEncoding.UTF8.GetBytes(GerarTextoSolicitacao(LerSolicitacao)));
  LabelAvisoSolicitacao.Caption := 'Arquivo salvo. Peça ao Claude: "leia ' +
    ExtractFileName(SaveDialogSolicitacao.FileName) + ' e abra o PR".';
end;

procedure TFormPrincipal.ButtonCopiarSolicitacaoClick(Sender: TObject);
begin
  if not SolicitacaoCompleta then
    Exit;

  Clipboard.AsText := GerarTextoSolicitacao(LerSolicitacao);
  LabelAvisoSolicitacao.Caption := 'Conteúdo copiado. Cole no chat do Claude ou no arquivo ' +
    NOME_ARQUIVO_SOLICITACAO + '.';
end;

procedure TFormPrincipal.ButtonEnviarSolicitacaoClick(Sender: TObject);
var
  LExecutavel, LPasta, LSolicitacao, LAcoes: string;
begin
  if not SolicitacaoCompleta then
    Exit;

  LPasta := TPath.Combine(FPastaGitHub, Trim(EditRepositorio.Text));
  if not DirectoryExists(LPasta) then
  begin
    LabelAvisoSolicitacao.Caption := 'Pasta não encontrada: ' + LPasta;
    Exit;
  end;

  if CheckBoxCommitar.Checked then
    LAcoes := 'commitar as alterações pendentes, fazer push'
  else
    LAcoes := 'fazer push';
  if MessageDlg(Format('O Claude vai %s da branch %s e abrir o PR em %s. Continuar?',
    [LAcoes, Trim(EditBranch.Text), Trim(EditRepositorio.Text)]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    Exit;

  LExecutavel := FExecutavel;
  LSolicitacao := GerarTextoSolicitacao(LerSolicitacao);
  ButtonEnviarSolicitacao.Enabled := False;
  LabelAvisoSolicitacao.Caption := 'O Claude está abrindo o PR. Pode levar alguns minutos...';

  TThread.CreateAnonymousThread(
    procedure
    var
      LRetorno: string;
    begin
      try
        LRetorno := AbrirPullRequestPeloClaude(LExecutavel, LPasta, LSolicitacao);
      except
        on E: Exception do
          LRetorno := 'Erro: ' + E.Message;
      end;

      TThread.Queue(nil,
        procedure
        begin
          ButtonEnviarSolicitacao.Enabled := True;
          FPullRequestsCarregados := False;
          LabelAvisoSolicitacao.Caption := 'Claude terminou. Veja o retorno.';
          MessageDlg(LRetorno, mtInformation, [mbOK], 0);
        end);
    end).Start;
end;

procedure TFormPrincipal.MemoComandoKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
begin
  if (Key = VK_RETURN) and (ssCtrl in Shift) and ButtonEnviar.Enabled then
  begin
    Key := 0;
    ButtonEnviarClick(Sender);
  end;
end;

end.
