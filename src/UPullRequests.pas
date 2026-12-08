unit UPullRequests;

interface

type
  TPullRequest = record
    Repositorio: string;
    Numero: Integer;
    Titulo: string;
    Situacao: string;
    Atualizado: TDateTime;
    Url: string;
  end;

function ExecutarCapturandoSaida(const ALinhaComando: string; const APastaTrabalho: string = '';
  const AEntrada: string = ''): string;
function BuscarMeusPullRequests: TArray<TPullRequest>;
function AbrirPullRequestPeloClaude(const AExecutavelClaude, APastaRepositorio, ASolicitacao: string): string;

implementation

uses
  Winapi.Windows, System.SysUtils, System.Classes, System.JSON, System.DateUtils;

function ExecutarCapturandoSaida(const ALinhaComando: string; const APastaTrabalho: string = '';
  const AEntrada: string = ''): string;
var
  LSeguranca: TSecurityAttributes;
  LSaidaLeitura, LSaidaEscrita, LEntradaLeitura, LEntradaEscrita: THandle;
  LInicio: TStartupInfo;
  LProcesso: TProcessInformation;
  LBuffer: array[0..8191] of Byte;
  LLidos, LEscritos: DWORD;
  LSaida: TBytesStream;
  LBytesEntrada: TBytes;
  LComando: string;
  LPasta: PChar;
begin
  LSeguranca.nLength := SizeOf(LSeguranca);
  LSeguranca.bInheritHandle := True;
  LSeguranca.lpSecurityDescriptor := nil;
  Win32Check(CreatePipe(LSaidaLeitura, LSaidaEscrita, @LSeguranca, 0));
  SetHandleInformation(LSaidaLeitura, HANDLE_FLAG_INHERIT, 0);

  LEntradaLeitura := 0;
  LEntradaEscrita := 0;
  if AEntrada <> '' then
  begin
    Win32Check(CreatePipe(LEntradaLeitura, LEntradaEscrita, @LSeguranca, 0));
    SetHandleInformation(LEntradaEscrita, HANDLE_FLAG_INHERIT, 0);
  end;

  FillChar(LInicio, SizeOf(LInicio), 0);
  LInicio.cb := SizeOf(LInicio);
  LInicio.dwFlags := STARTF_USESTDHANDLES;
  LInicio.hStdInput := LEntradaLeitura;
  LInicio.hStdOutput := LSaidaEscrita;
  LInicio.hStdError := LSaidaEscrita;

  LPasta := nil;
  if APastaTrabalho <> '' then
    LPasta := PChar(APastaTrabalho);

  LComando := ALinhaComando;
  UniqueString(LComando);
  try
    if not CreateProcess(nil, PChar(LComando), nil, nil, True, CREATE_NO_WINDOW, nil, LPasta, LInicio, LProcesso) then
    begin
      CloseHandle(LSaidaLeitura);
      if LEntradaEscrita <> 0 then
        CloseHandle(LEntradaEscrita);
      RaiseLastOSError;
    end;
  finally
    CloseHandle(LSaidaEscrita);
    if LEntradaLeitura <> 0 then
      CloseHandle(LEntradaLeitura);
  end;

  // Fechar a entrada sinaliza fim de arquivo: o processo só começa depois de ler tudo.
  if LEntradaEscrita <> 0 then
  begin
    LBytesEntrada := TEncoding.UTF8.GetBytes(AEntrada);
    try
      WriteFile(LEntradaEscrita, LBytesEntrada[0], Length(LBytesEntrada), LEscritos, nil);
    finally
      CloseHandle(LEntradaEscrita);
    end;
  end;

  LSaida := TBytesStream.Create;
  try
    try
      while ReadFile(LSaidaLeitura, LBuffer, SizeOf(LBuffer), LLidos, nil) and (LLidos > 0) do
        LSaida.WriteBuffer(LBuffer, LLidos);
      WaitForSingleObject(LProcesso.hProcess, INFINITE);
    finally
      CloseHandle(LSaidaLeitura);
      CloseHandle(LProcesso.hThread);
      CloseHandle(LProcesso.hProcess);
    end;
    Result := TEncoding.UTF8.GetString(LSaida.Bytes, 0, LSaida.Size);
  finally
    LSaida.Free;
  end;
end;

function BuscarMeusPullRequests: TArray<TPullRequest>;
var
  LSaida: string;
  LJson: TJSONValue;
  LLista: TJSONArray;
  I: Integer;
begin
  LSaida := ExecutarCapturandoSaida('gh search prs --author=@me --state=open --sort updated --limit 100 ' +
    '--json repository,number,title,isDraft,updatedAt,url');

  LJson := TJSONObject.ParseJSONValue(LSaida);
  if not (LJson is TJSONArray) then
  begin
    LJson.Free;
    raise Exception.Create('Não foi possível consultar o GitHub: ' + Trim(LSaida));
  end;

  try
    LLista := TJSONArray(LJson);
    SetLength(Result, LLista.Count);
    for I := 0 to LLista.Count - 1 do
    begin
      Result[I].Repositorio := LLista.Items[I].GetValue<string>('repository.name');
      Result[I].Numero := LLista.Items[I].GetValue<Integer>('number');
      Result[I].Titulo := LLista.Items[I].GetValue<string>('title');
      if LLista.Items[I].GetValue<Boolean>('isDraft') then
        Result[I].Situacao := 'Rascunho'
      else
        Result[I].Situacao := 'Aberto';
      Result[I].Atualizado := ISO8601ToDate(LLista.Items[I].GetValue<string>('updatedAt'), False);
      Result[I].Url := LLista.Items[I].GetValue<string>('url');
    end;
  finally
    LJson.Free;
  end;
end;

function AbrirPullRequestPeloClaude(const AExecutavelClaude, APastaRepositorio, ASolicitacao: string): string;
const
  INSTRUCOES =
    'Abra o pull request descrito na solicitação abaixo, no repositório da pasta atual. Este pedido é a ' +
    'autorização explícita para fazer push da branch, abrir o PR e, só se COMMITAR_PENDENTES=SIM, commitar.' + #10 +
    '- Linhas que começam com # são comentários. Campo vazio usa o padrão indicado no comentário.' + #10 +
    '- Se a branch atual não for BRANCH, pare e explique. Não troque de branch.' + #10 +
    '- Com arquivos alterados sem commit: se COMMITAR_PENDENTES=NAO, pare e avise; se SIM, commite tudo com ' +
    'MENSAGEM_COMMIT.' + #10 +
    '- Faça push com exatamente "git push -u origin BRANCH".' + #10 +
    '- Abra o PR com gh pr create: base BASE (vazio = padrão do repositório), título TITULO exatamente como está, ' +
    '--draft se RASCUNHO=SIM, e --reviewer, --assignee e --label quando informados.' + #10 +
    '- Corpo do PR com as seções Resumo, Como testar e Observações. Seção vazia: monte Resumo e Como testar a ' +
    'partir dos commits da branch em relação à base; omita Observações.' + #10 +
    '- Responda em português e termine com uma linha contendo só a URL do PR, ou com o motivo de não tê-lo aberto.' +
    #10#10;
  // Só os comandos que o fluxo usa. "git:*" e "gh:*" liberariam "gh auth token" e "gh api", e um texto
  // malicioso no repositório poderia induzir o Claude a expor o token do GitHub.
  COMANDOS_PERMITIDOS =
    '"Bash(git status:*)" "Bash(git branch --show-current)" "Bash(git rev-parse:*)" "Bash(git log:*)" ' +
    '"Bash(git diff:*)" "Bash(git fetch:*)" "Bash(git add:*)" "Bash(git commit:*)" "Bash(git push -u origin:*)" ' +
    '"Bash(gh repo view:*)" "Bash(gh pr create:*)" "Bash(gh pr view:*)" "Bash(gh pr list:*)"';
begin
  Result := Trim(ExecutarCapturandoSaida(Format('"%s" -p --allowedTools %s', [AExecutavelClaude, COMANDOS_PERMITIDOS]),
    APastaRepositorio, INSTRUCOES + ASolicitacao));
end;

end.
