unit UCardsBusinessmap;

interface

type
  TCardBusinessmap = record
    Id: Integer;
    Titulo: string;
    Quadro: string;
    Coluna: string;
    Prioridade: string;
  end;

function BuscarMeusCards(const AExecutavelClaude, APastaTrabalho, AUsuario: string): TArray<TCardBusinessmap>;

implementation

uses
  System.SysUtils, System.JSON, System.RegularExpressions, UPullRequests;

function TraduzirPrioridade(const APrioridade: string): string;
begin
  if SameText(APrioridade, 'critical') then
    Result := 'Crítica'
  else if SameText(APrioridade, 'high') then
    Result := 'Alta'
  else if SameText(APrioridade, 'average') then
    Result := 'Média'
  else if SameText(APrioridade, 'low') then
    Result := 'Baixa'
  else
    Result := APrioridade;
end;

// Consulta pelo conector do Businessmap no Claude Code, já autenticado: o app não guarda chave de API.
// Haiku basta para a tarefa e custa uma fração do modelo padrão.
function BuscarMeusCards(const AExecutavelClaude, APastaTrabalho, AUsuario: string): TArray<TCardBusinessmap>;
const
  PERGUNTA =
    'Busque no Businessmap os cards ativos cujo responsável (owner) é o usuário "%s" e, para eles, o quadro, a ' +
    'coluna e a prioridade. Responda somente com um array JSON, sem texto antes ou depois e sem bloco de código, ' +
    'no formato [{"id":123,"titulo":"...","quadro":"...","coluna":"...","prioridade":"..."}]. Prioridade vazia ' +
    'vira "".';
var
  LSaida, LResultado: string;
  LRetorno, LJson: TJSONValue;
  LLista: TJSONArray;
  I: Integer;
begin
  // O usuário vai no texto enviado ao Claude: só caracteres de nome, para não virar instrução.
  if not TRegEx.IsMatch(AUsuario, '^[\p{L}\p{N} ._-]{1,60}$') then
    raise Exception.Create('Usuário inválido: use só letras, números, espaço, ponto, hífen ou sublinhado.');

  LSaida := ExecutarCapturandoSaida(Format('"%s" -p --model haiku --output-format json --allowedTools ' +
    'mcp__claude_ai_Businessmap__search_cards mcp__claude_ai_Businessmap__get_card_details_batch',
    [AExecutavelClaude]), APastaTrabalho, Format(PERGUNTA, [AUsuario]));

  LRetorno := TJSONObject.ParseJSONValue(LSaida);
  try
    if not (LRetorno is TJSONObject) then
      raise Exception.Create('Não foi possível consultar o Businessmap: ' + Trim(LSaida));
    LResultado := Trim(LRetorno.GetValue<string>('result', ''));
    if LRetorno.GetValue<Boolean>('is_error', False) then
      raise Exception.Create('Não foi possível consultar o Businessmap: ' + LResultado);
  finally
    LRetorno.Free;
  end;

  LJson := TJSONObject.ParseJSONValue(LResultado);
  if not (LJson is TJSONArray) then
  begin
    LJson.Free;
    raise Exception.Create('Resposta inesperada do Claude: ' + LResultado);
  end;

  try
    LLista := TJSONArray(LJson);
    SetLength(Result, LLista.Count);
    for I := 0 to LLista.Count - 1 do
    begin
      Result[I].Id := LLista.Items[I].GetValue<Integer>('id');
      Result[I].Titulo := LLista.Items[I].GetValue<string>('titulo', '');
      Result[I].Quadro := LLista.Items[I].GetValue<string>('quadro', '');
      Result[I].Coluna := LLista.Items[I].GetValue<string>('coluna', '');
      Result[I].Prioridade := TraduzirPrioridade(LLista.Items[I].GetValue<string>('prioridade', ''));
    end;
  finally
    LJson.Free;
  end;
end;

end.
