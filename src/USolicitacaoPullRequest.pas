unit USolicitacaoPullRequest;

interface

type
  TBranchPullRequest = record
    Valida: Boolean;
    Tipo: string;
    Chamado: string;
    Descricao: string;
  end;

  TSolicitacaoPullRequest = record
    Repositorio: string;
    Branch: string;
    Base: string;
    CommitarPendentes: Boolean;
    MensagemCommit: string;
    Titulo: string;
    Rascunho: Boolean;
    Revisores: string;
    Responsaveis: string;
    Labels: string;
    Resumo: string;
    ComoTestar: string;
    Observacoes: string;
  end;

const
  TIPOS_BRANCH: array[0..9] of string = ('feature', 'hotfix', 'build', 'chore', 'ci', 'docs', 'style', 'refactor',
    'perf', 'test');
  NOME_ARQUIVO_SOLICITACAO = 'solicitacao-pr.txt';

function AnalisarBranch(const ABranch: string): TBranchPullRequest;
function TituloDaBranch(const ABranch: string): string;
function MensagemCommitDaBranch(const ABranch: TBranchPullRequest): string;
function PendenciasSolicitacao(const ASolicitacao: TSolicitacaoPullRequest): string;
function GerarTextoSolicitacao(const ASolicitacao: TSolicitacaoPullRequest): string;

implementation

uses
  System.SysUtils, System.RegularExpressions;

function AnalisarBranch(const ABranch: string): TBranchPullRequest;
var
  LMatch: TMatch;
begin
  LMatch := TRegEx.Match(ABranch, '^(' + string.Join('|', TIPOS_BRANCH) + ')/\(([0-9.]+)\)([A-Za-z0-9][A-Za-z0-9-]*)$');
  Result.Valida := LMatch.Success;
  if Result.Valida then
  begin
    Result.Tipo := LMatch.Groups[1].Value;
    Result.Chamado := LMatch.Groups[2].Value;
    Result.Descricao := LMatch.Groups[3].Value;
  end;
end;

function TituloDaBranch(const ABranch: string): string;
var
  LParentese: Integer;
begin
  LParentese := Pos(')', ABranch);
  if LParentese = 0 then
    Result := ABranch.Replace('-', ' ')
  else
    Result := Copy(ABranch, 1, LParentese) + ' ' + Copy(ABranch, LParentese + 1, MaxInt).Replace('-', ' ');
end;

function MensagemCommitDaBranch(const ABranch: TBranchPullRequest): string;
var
  LPrefixo: string;
begin
  if not ABranch.Valida then
    Exit('');

  if ABranch.Tipo = 'feature' then
    LPrefixo := 'feat'
  else if ABranch.Tipo = 'hotfix' then
    LPrefixo := 'fix'
  else
    LPrefixo := ABranch.Tipo;
  Result := LPrefixo + ': ' + ABranch.Descricao.Replace('-', ' ').ToLower;
end;

function LinhaSimples(const AValor: string): string;
begin
  Result := TRegEx.Replace(AValor, '[\r\n]+', ' ').Trim;
end;

function PendenciasSolicitacao(const ASolicitacao: TSolicitacaoPullRequest): string;
var
  LFaltando: TArray<string>;
begin
  LFaltando := nil;
  if Trim(ASolicitacao.Branch) = '' then
    LFaltando := LFaltando + ['branch'];
  if Trim(ASolicitacao.Repositorio) = '' then
    LFaltando := LFaltando + ['repositório'];
  if ASolicitacao.CommitarPendentes and (Trim(ASolicitacao.MensagemCommit) = '') then
    LFaltando := LFaltando + ['mensagem do commit'];
  Result := string.Join(', ', LFaltando);
end;

function SimNao(AValor: Boolean): string;
begin
  if AValor then
    Result := 'SIM'
  else
    Result := 'NAO';
end;

function GerarTextoSolicitacao(const ASolicitacao: TSolicitacaoPullRequest): string;
var
  LMensagemCommit: string;
begin
  if ASolicitacao.CommitarPendentes then
    LMensagemCommit := LinhaSimples(ASolicitacao.MensagemCommit)
  else
    LMensagemCommit := '';

  Result := string.Join(#13#10, [
    '================================================================',
    ' SOLICITACAO DE PR',
    ' Preencha os campos e peca ao Claude: "leia solicitacao-pr.txt e abra o PR"',
    ' Linhas que comecam com # sao comentarios. Campo vazio = usar o padrao indicado.',
    '================================================================',
    '',
    '# --- Repositorio e branch -------------------------------------',
    '# Pasta do repositorio dentro de C:\Users\marcio\Documents\GitHub',
    'REPOSITORIO=' + LinhaSimples(ASolicitacao.Repositorio),
    '',
    '# Nome da branch local. Padrao: <tipo>/(<id Businessmap>)<descricao-em-portugues>',
    '# Tipos: ' + string.Join(', ', TIPOS_BRANCH),
    '# Sem chamado use (0). Ex.: feature/(123)ajustar-calculo-de-glosa',
    'BRANCH=' + LinhaSimples(ASolicitacao.Branch),
    '',
    '# Branch de destino do PR. Vazio = branch padrao do repositorio',
    'BASE=' + LinhaSimples(ASolicitacao.Base),
    '',
    '# --- Alteracoes pendentes -------------------------------------',
    '# Se houver arquivos alterados sem commit: SIM para commitar antes, NAO para parar e avisar',
    'COMMITAR_PENDENTES=' + SimNao(ASolicitacao.CommitarPendentes),
    '',
    '# Mensagem do commit (Conventional Commits, em portugues). Ex.: feat: ajusta calculo de glosa',
    'MENSAGEM_COMMIT=' + LMensagemCommit,
    '',
    '# --- Pull request ---------------------------------------------',
    '# Vazio = gerado a partir da branch (hifens viram espacos, espaco apos o parentese)',
    '# Ex.: feature/(123)ajustar-calculo-de-glosa -> feature/(123) ajustar calculo de glosa',
    'TITULO=' + LinhaSimples(ASolicitacao.Titulo),
    '',
    '# SIM = abre como rascunho (draft)',
    'RASCUNHO=' + SimNao(ASolicitacao.Rascunho),
    '',
    '# Logins do GitHub separados por virgula (sem @)',
    'REVISORES=' + LinhaSimples(ASolicitacao.Revisores),
    'RESPONSAVEIS=' + LinhaSimples(ASolicitacao.Responsaveis),
    'LABELS=' + LinhaSimples(ASolicitacao.Labels),
    '',
    '# --- Descricao do PR ------------------------------------------',
    '# Escreva livremente entre as marcacoes. Vazio = o Claude monta a partir dos commits.',
    '[RESUMO]', AdjustLineBreaks(Trim(ASolicitacao.Resumo)), '[/RESUMO]',
    '',
    '[COMO_TESTAR]', AdjustLineBreaks(Trim(ASolicitacao.ComoTestar)), '[/COMO_TESTAR]',
    '',
    '[OBSERVACOES]', AdjustLineBreaks(Trim(ASolicitacao.Observacoes)), '[/OBSERVACOES]',
    ''
  ]);
end;

end.
