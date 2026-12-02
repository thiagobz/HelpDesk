# Estrutura relacional do HelpDesk

![Diagrama do banco](../../docs/database/estrutura-banco.png)

[Imagem vetorial SVG](../../docs/database/estrutura-banco.svg) ·
[Fonte Graphviz](../../docs/database/estrutura-banco.dot)

## Escopo

Os scripts definem o modelo completo proposto para SQL Server. São arquivos
manuais para revisão e testes, sem registro automático no histórico do EF Core.
O diagrama descreve o esquema proposto, não o estado de uma instalação específica.

| Ordem | Arquivo | Responsabilidade |
|---|---|---|
| Opcional | [001a_criar_usuarios_banco_vazio.sql](scripts/001a_criar_usuarios_banco_vazio.sql) | Cria Usuarios completa somente em banco vazio, sem usuários de exemplo |
| 1 | [002_criar_categorias.sql](scripts/002_criar_categorias.sql) | Categorias e quatro valores iniciais |
| 2 | [003_criar_prioridades.sql](scripts/003_criar_prioridades.sql) | Prioridades e quatro valores iniciais |
| 3 | [004_criar_status.sql](scripts/004_criar_status.sql) | Status e cinco valores iniciais |
| 4 | [005_criar_chamados.sql](scripts/005_criar_chamados.sql) | Chamados, cinco FKs, validações e índices |
| 5 | [006_criar_comentarios.sql](scripts/006_criar_comentarios.sql) | Comentários, duas FKs e índices |
| 6 | [007_validar_estrutura.sql](scripts/007_validar_estrutura.sql) | Consultas de metadados, sem alterações |

Para projetos com EF Core, prefira criar Usuarios pelas migrations existentes
e dispense o `001a`, que é uma alternativa para bancos vazios sem migrations.

## Relacionamentos

| Chave estrangeira | Referência | Obrigatória? | Cardinalidade |
|---|---|---|---|
| Chamados.CategoriaId | Categorias.Id | Sim | Uma categoria para vários chamados |
| Chamados.PrioridadeId | Prioridades.Id | Sim | Uma prioridade para vários chamados |
| Chamados.StatusId | Status.Id | Sim | Um status atual para vários chamados |
| Chamados.UsuarioSolicitanteId | Usuarios.Id | Sim | Um solicitante para vários chamados |
| Chamados.TecnicoResponsavelId | Usuarios.Id | Não | Zero ou um técnico por chamado; vários chamados por técnico |
| Comentarios.ChamadoId | Chamados.Id | Sim | Um chamado para vários comentários |
| Comentarios.UsuarioId | Usuarios.Id | Sim | Um autor para vários comentários |

Todas as FKs usam `ON DELETE NO ACTION` e atualização sem cascata: excluir um
registro referenciado é bloqueado. Usuários devem ser desativados, preservando
chamados e comentários. Isso também evita múltiplos caminhos de cascata no SQL Server.

## Dados iniciais e regras

- Categorias: 1 Hardware, 2 Software, 3 Rede, 4 Acesso.
- Prioridades: 1 Baixa, 2 Média, 3 Alta, 4 Crítica.
- Status: 1 Aberto, 2 Em andamento, 3 Aguardando usuário, 4 Resolvido, 5 Fechado.
- IDs de domínio são explícitos e estáveis; `IDENTITY_INSERT` é usado apenas
  no seed. Nomes são obrigatórios, únicos sem diferenciar maiúsculas/minúsculas
  e não podem conter apenas espaços, tabulações ou quebras de linha.
- Título: até 200 unidades UTF-16; descrição e comentário: até 4000. Conteúdo
  vazio ou composto apenas de espaços, tabulações e quebras de linha é rejeitado.
- Todo chamado começa no status 1 por default; categoria, prioridade e solicitante
  devem ser informados. Técnico e data de fechamento podem ser nulos.
- Datas usam `datetime2(7)` com defaults UTC. Fechamento anterior à abertura
  é rejeitado. Valores de data informados pela aplicação também devem usar UTC.
- `Chamados.Versao` é um `rowversion` gerado pelo SQL Server, não uma data.
  A API deverá usá-lo como token de concorrência para detectar atualizações simultâneas.
- Índices apoiam listagens por solicitante, técnico, status, categoria e prioridade
  e a leitura cronológica dos comentários por chamado.

A FK de técnico verifica a existência do usuário, mas não o papel ou `Ativo`.
A API deve validar autorização, perfil, participação no chamado e transições
de status. A coerência entre status Fechado e data de fechamento também será
uma regra da aplicação; o CHECK atual verifica apenas a ordem das datas.
Comentários armazenam a conversa, não um log automático das mudanças de status.

## Execução

Faça backup e teste em uma cópia antes de alterar o banco principal. Use uma
conta com permissões de criação e alteração de tabelas, índices e referências.
Os scripts respeitam o banco selecionado na conexão e bloqueiam bancos de sistema.

No SSMS, conecte com autenticação Windows e escolha o banco de destino.
Execute cada arquivo inteiro, na ordem da tabela. O arquivo `.sqlcmd` abaixo
exige SQLCMD Mode ou o cliente `sqlcmd` e caminhos relativos à raiz do repositório:

```powershell
# Requer Usuarios já criada e atualizada. Revisar antes de executar.
sqlcmd -S localhost -d HelpDeskDb -E -C -b -f 65001 -i ".\backend\database\scripts\000_criar_estrutura.sqlcmd"
```

`-f 65001` preserva os acentos dos seeds UTF-8; `-E` usa Windows; `-C` aceita
o certificado local; `-b` e `:On Error exit` interrompem em caso de erro.
Não abra uma transação externa. Cada script tem sua própria transação: uma
falha desfaz aquele arquivo, **não os anteriores**. Feche a conexão após falha
durante o seed para limpar eventual estado de `IDENTITY_INSERT` da sessão.

Os scripts de criação não são reaplicáveis: interrompem se a tabela já existir,
sem apagar dados nem assumir que uma tabela de mesmo nome tem o esquema correto.
Após corrigir um erro, retome pelo primeiro arquivo não aplicado. Não há script
de exclusão automática das tabelas.

## Relação com o Entity Framework

Os scripts 001a a 006 não atualizam `__EFMigrationsHistory`. Antes de usá-los
junto de migrations, implemente os mapeamentos equivalentes e defina uma única
estratégia de aplicação. Não aplique uma migration de criação sobre tabelas já
criadas manualmente: isso gera conflito.

## Atualizar a imagem

Com Graphviz instalado, a partir da raiz do projeto:

```sh
dot -Tsvg docs/database/estrutura-banco.dot -o docs/database/estrutura-banco.svg
dot -Tpng docs/database/estrutura-banco.dot -o docs/database/estrutura-banco.png
```

O PNG é incorporado diretamente ao README do GitHub; o SVG permite ampliar
sem perder qualidade. Ao mudar um script, revise também o diagrama e sua legenda.

## Testes reproduzíveis

O teste [validar_relacoes.sql](tests/validar_relacoes.sql) verifica seeds,
sete FKs, o fluxo usuário → chamado → comentário, defaults e 14 rejeições de
dados inválidos. Todos os registros de teste são desfeitos por rollback.

O teste exige um banco cujo nome comece com `HelpDeskScripts_Test_`. Depois de
criar um banco descartável com esse prefixo e aplicar 001a e 002 a 006,
execute a partir da raiz do repositório:

```powershell
sqlcmd -S localhost -d HelpDeskScripts_Test_SeuIdentificador -E -C -b -f 65001 -i ".\backend\database\tests\validar_relacoes.sql"
```

O teste pode avançar contadores identity apesar do rollback; use apenas bancos
descartáveis e remova o banco temporário depois da validação.
