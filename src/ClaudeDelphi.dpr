program ClaudeDelphi;

uses
  Vcl.Forms,
  UPrincipal in 'UPrincipal.pas' {FormPrincipal},
  UExecutorClaude in 'UExecutorClaude.pas',
  UPullRequests in 'UPullRequests.pas',
  USolicitacaoPullRequest in 'USolicitacaoPullRequest.pas',
  UCardsBusinessmap in 'UCardsBusinessmap.pas',
  Vcl.Themes,
  Vcl.Styles;

{$R *.res}

begin
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  TStyleManager.TrySetStyle('Carbon');
  Application.Title := 'Claude Delphi';
  Application.CreateForm(TFormPrincipal, FormPrincipal);
  Application.Run;
end.
