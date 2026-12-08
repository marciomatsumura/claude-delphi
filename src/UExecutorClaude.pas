unit UExecutorClaude;

interface

uses
  Winapi.Windows, System.SysUtils, System.Classes;

type
  TEventoTextoClaude = reference to procedure(const ATexto: string);
  TEventoFimClaude = reference to procedure(AErro: Boolean; const ATexto: string);

  // Mantém um único processo do Claude Code aberto: a inicialização, que é a maior parte da
  // latência de uma chamada isolada, acontece uma vez só.
  TSessaoClaude = class
  private
    FExecutavel: string;
    FPastaTrabalho: string;
    FIdSessao: string;
    FProcesso: TProcessInformation;
    FEntrada: THandle;
    FSaida: THandle;
    FLeitor: TThread;
    FAguardando: Boolean;
    FResultadosPendentes: Integer;
    FEncerrando: Boolean;
    FAoReceberTexto: TEventoTextoClaude;
    FAoTerminar: TEventoFimClaude;
    function EmExecucao: Boolean;
    procedure Iniciar;
    procedure Encerrar;
    procedure Ler;
    procedure TratarLinha(const ALinha: string);
    procedure EscreverLinha(const AJson: string);
  public
    constructor Create(const AExecutavel, APastaTrabalho: string; AAoReceberTexto: TEventoTextoClaude;
      AAoTerminar: TEventoFimClaude);
    destructor Destroy; override;
    procedure Enviar(const APergunta: string);
    procedure Cancelar;
  end;

function LocalizarClaude: string;

implementation

uses
  System.IOUtils, System.JSON;

function LocalizarClaude: string;
var
  LCaminho: array[0..MAX_PATH] of Char;
  LParteNome: PChar;
begin
  Result := TPath.Combine(GetEnvironmentVariable('USERPROFILE'), '.local\bin\claude.exe');
  if FileExists(Result) then
    Exit;

  if SearchPath(nil, 'claude.exe', nil, MAX_PATH, LCaminho, LParteNome) > 0 then
    Result := LCaminho
  else
    Result := '';
end;

{ TSessaoClaude }

constructor TSessaoClaude.Create(const AExecutavel, APastaTrabalho: string; AAoReceberTexto: TEventoTextoClaude;
  AAoTerminar: TEventoFimClaude);
begin
  inherited Create;
  FExecutavel := AExecutavel;
  FPastaTrabalho := APastaTrabalho;
  FAoReceberTexto := AAoReceberTexto;
  FAoTerminar := AAoTerminar;
  Iniciar;
end;

destructor TSessaoClaude.Destroy;
begin
  Encerrar;
  inherited;
end;

function TSessaoClaude.EmExecucao: Boolean;
begin
  Result := (FProcesso.hProcess <> 0) and (WaitForSingleObject(FProcesso.hProcess, 0) = WAIT_TIMEOUT);
end;

procedure TSessaoClaude.Iniciar;
var
  LSeguranca: TSecurityAttributes;
  LEntradaFilho, LSaidaFilho: THandle;
  LInicio: TStartupInfo;
  LComando: string;
begin
  Encerrar;

  // Sem ferramentas e sem servidores MCP: só conversa, e o contexto inicial fica bem menor.
  LComando := Format('"%s" -p --input-format stream-json --output-format stream-json --verbose ' +
    '--include-partial-messages --tools "" --strict-mcp-config', [FExecutavel]);
  if FIdSessao <> '' then
    LComando := LComando + ' --resume ' + FIdSessao;

  LSeguranca.nLength := SizeOf(LSeguranca);
  LSeguranca.bInheritHandle := True;
  LSeguranca.lpSecurityDescriptor := nil;
  Win32Check(CreatePipe(LEntradaFilho, FEntrada, @LSeguranca, 0));
  Win32Check(CreatePipe(FSaida, LSaidaFilho, @LSeguranca, 0));
  SetHandleInformation(FEntrada, HANDLE_FLAG_INHERIT, 0);
  SetHandleInformation(FSaida, HANDLE_FLAG_INHERIT, 0);

  FillChar(LInicio, SizeOf(LInicio), 0);
  LInicio.cb := SizeOf(LInicio);
  LInicio.dwFlags := STARTF_USESTDHANDLES;
  LInicio.hStdInput := LEntradaFilho;
  LInicio.hStdOutput := LSaidaFilho;
  LInicio.hStdError := LSaidaFilho;

  UniqueString(LComando);
  try
    if not CreateProcess(nil, PChar(LComando), nil, nil, True, CREATE_NO_WINDOW, nil, PChar(FPastaTrabalho),
      LInicio, FProcesso) then
    begin
      FillChar(FProcesso, SizeOf(FProcesso), 0);
      CloseHandle(FEntrada);
      CloseHandle(FSaida);
      FEntrada := 0;
      FSaida := 0;
      RaiseLastOSError;
    end;
  finally
    // Sem as pontas do filho abertas aqui, o ReadFile recebe fim de arquivo quando ele terminar.
    CloseHandle(LEntradaFilho);
    CloseHandle(LSaidaFilho);
  end;

  FEncerrando := False;
  FResultadosPendentes := 0;
  FLeitor := TThread.CreateAnonymousThread(Ler);
  FLeitor.FreeOnTerminate := False;
  FLeitor.Start;
end;

procedure TSessaoClaude.Encerrar;
begin
  FEncerrando := True;
  if FEntrada <> 0 then
  begin
    CloseHandle(FEntrada);
    FEntrada := 0;
  end;

  if FProcesso.hProcess <> 0 then
  begin
    if WaitForSingleObject(FProcesso.hProcess, 3000) = WAIT_TIMEOUT then
      TerminateProcess(FProcesso.hProcess, 0);
    CloseHandle(FProcesso.hThread);
    CloseHandle(FProcesso.hProcess);
    FillChar(FProcesso, SizeOf(FProcesso), 0);
  end;

  if FLeitor <> nil then
  begin
    FLeitor.WaitFor;
    FreeAndNil(FLeitor);
  end;

  if FSaida <> 0 then
  begin
    CloseHandle(FSaida);
    FSaida := 0;
  end;
  FAguardando := False;
end;

procedure TSessaoClaude.EscreverLinha(const AJson: string);
var
  LBytes: TBytes;
  LEscritos: DWORD;
begin
  LBytes := TEncoding.UTF8.GetBytes(AJson + #10);
  if not WriteFile(FEntrada, LBytes[0], Length(LBytes), LEscritos, nil) then
    RaiseLastOSError;
end;

procedure TSessaoClaude.Cancelar;
begin
  if not FAguardando or not EmExecucao then
    Exit;

  // O "result" do turno interrompido ainda chega e é descontado em FResultadosPendentes.
  FAguardando := False;
  EscreverLinha(Format('{"type":"control_request","request_id":"%s","request":{"subtype":"interrupt"}}',
    [TGUID.NewGuid.ToString]));
end;

procedure TSessaoClaude.Enviar(const APergunta: string);
var
  LMensagem, LConteudo: TJSONObject;
  LJson: string;
begin
  if not EmExecucao then
    Iniciar;

  LConteudo := TJSONObject.Create;
  LMensagem := TJSONObject.Create;
  try
    LConteudo.AddPair('role', 'user');
    LConteudo.AddPair('content', APergunta);
    LMensagem.AddPair('type', 'user');
    LMensagem.AddPair('message', LConteudo);
    LConteudo := nil;
    LJson := LMensagem.ToJSON;
  finally
    LConteudo.Free;
    LMensagem.Free;
  end;

  FAguardando := True;
  Inc(FResultadosPendentes);
  EscreverLinha(LJson);
end;

procedure TSessaoClaude.Ler;
var
  LBuffer: array[0..8191] of Byte;
  LLidos: DWORD;
  LPendente: TBytes;
  LInicioLinha, I, LTamanho: Integer;
begin
  LPendente := nil;
  while ReadFile(FSaida, LBuffer, SizeOf(LBuffer), LLidos, nil) and (LLidos > 0) do
  begin
    LTamanho := Length(LPendente);
    SetLength(LPendente, LTamanho + Integer(LLidos));
    Move(LBuffer, LPendente[LTamanho], LLidos);

    LInicioLinha := 0;
    for I := 0 to High(LPendente) do
      if LPendente[I] = 10 then
      begin
        TratarLinha(TEncoding.UTF8.GetString(LPendente, LInicioLinha, I - LInicioLinha));
        LInicioLinha := I + 1;
      end;
    LPendente := Copy(LPendente, LInicioLinha, Length(LPendente) - LInicioLinha);
  end;

  if FAguardando and not FEncerrando then
  begin
    FAguardando := False;
    FAoTerminar(True, 'O Claude Code encerrou inesperadamente. Envie de novo para reiniciar.');
  end;
end;

procedure TSessaoClaude.TratarLinha(const ALinha: string);
var
  LJson: TJSONValue;
  LTipo, LTexto: string;
begin
  if FEncerrando or not ALinha.TrimLeft.StartsWith('{') then
    Exit;

  LJson := TJSONObject.ParseJSONValue(ALinha);
  if LJson = nil then
    Exit;
  try
    LTipo := LJson.GetValue<string>('type', '');
    if (LTipo = 'stream_event') and (LJson.GetValue<string>('event.delta.type', '') = 'text_delta') then
    begin
      LTexto := LJson.GetValue<string>('event.delta.text', '');
      if LTexto <> '' then
        FAoReceberTexto(LTexto);
    end
    // O "result" só chega depois de um resumo interno do turno (~1,5 s): o fim da resposta já libera a tela.
    else if (LTipo = 'stream_event') and (LJson.GetValue<string>('event.delta.stop_reason', '') = 'end_turn') then
    begin
      if FAguardando then
      begin
        FAguardando := False;
        FAoTerminar(False, '');
      end;
    end
    else if LTipo = 'result' then
    begin
      FIdSessao := LJson.GetValue<string>('session_id', FIdSessao);
      Dec(FResultadosPendentes);
      // Um "result" atrasado do turno anterior não pode encerrar a pergunta nova.
      if FAguardando and (FResultadosPendentes = 0) then
      begin
        FAguardando := False;
        FAoTerminar(LJson.GetValue<Boolean>('is_error', False), LJson.GetValue<string>('result', ''));
      end;
    end;
  finally
    LJson.Free;
  end;
end;

end.
