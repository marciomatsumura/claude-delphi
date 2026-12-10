Claude Delphi
Manual do usuário: requisitos e configuração
Visão geral
O Claude Delphi é um aplicativo Windows com quatro abas: Claude (chat), Meus PRs, Novo PR e Meus cards (Businessmap). Cada aba tem um botão de configuração que mostra os requisitos dela.
O aplicativo não guarda credenciais: não tem chave de API, senha nem arquivo de configuração. Ele usa ferramentas de linha de comando em que você já fez login.
Requisitos gerais
Windows.
O executável pronto fica em bin\ClaudeDelphi.exe. Só é preciso o Delphi para recompilar.
Contas necessárias
Conta
Como entrar
Usada nas abas
Claude (da organização)
Rodar claude num terminal
Claude, Novo PR, Meus cards
GitHub
gh auth login
Meus PRs, Novo PR
Businessmap
Conector em claude.ai
Meus cards

Aba Claude (chat)
Instale o Claude Code CLI. O app procura o claude.exe em %USERPROFILE%\.local\bin e, se não achar, no PATH.
Faça login: abra um terminal, rode claude e entre com a conta Claude da organização.
Se instalar o Claude Code com o app aberto, feche e abra o app de novo. Sem o Claude Code, os botões Enviar e Nova conversa ficam desabilitados.
A conversa roda na pasta %APPDATA%\claude-delphi, que o app cria sozinho. Ela não tem ferramentas nem conectores: o Claude só responde, não lê nem altera arquivos.
Aba Meus PRs
Instale o GitHub CLI (gh) e deixe-o no PATH.
Faça login com gh auth login, usando a conta GitHub que tem acesso aos repositórios.
Teste no terminal. Se o comando abaixo listar seus PRs, a aba também lista:
gh search prs --author=@me --state=open
A aba mostra os PRs abertos de sua autoria em todos os repositórios. Um duplo clique abre o PR no navegador.
Claude Delphi — Manual do usuário   |   Página 
Aba Novo PR
Claude Code instalado e com login (veja a aba Claude).
GitHub CLI com login (veja a aba Meus PRs).
Git instalado, com permissão de push no repositório.
O repositório clonado em Documentos\GitHub\<nome do repositório>. O campo Repositório é o nome dessa pasta.
A branch do campo Branch já criada e ativa nessa pasta. O Claude não troca de branch.
Os botões Salvar e Copiar não precisam de nada disso: eles geram o texto da solicitação para usar em outro chat.
O botão Enviar ao Claude pede confirmação antes do push. O Claude só pode rodar status, log, diff, fetch, add, commit e "push -u origin" do git, e repo view e pr create/view/list do gh. Ele não lê arquivos do repositório.
Aba Meus cards (Businessmap)
Claude Code instalado e com login na conta Claude da organização (veja a aba Claude).
Conecte o conector do Businessmap na sua conta Claude: em claude.ai, vá em Configurações > Conectores > Businessmap > Conectar e entre com seu usuário do Businessmap.
Teste no terminal. Deve aparecer "claude.ai Businessmap" como Connected:
claude mcp list
No campo Usuário, informe seu nome de usuário do Businessmap (o que aparece no card como responsável) e clique em Pesquisar.
A consulta usa o modelo Haiku e leva cerca de 20 segundos. A aba lista só os cards ativos em que o usuário é o responsável.
