# Sistema de Abertura de Chamados (Helpdesk Simplificado)

> Documentação de escopo técnico — v1.0
> Autor: Thiago Bazani

## 1. Objetivo do projeto

Construir um sistema web de abertura e gestão de chamados de suporte técnico, inspirado em ferramentas como GLPI, aplicando conhecimento prático de front-end (Angular), back-end (C# / .NET) e banco relacional (SQL Server).

O projeto tem duplo propósito:
- Servir como peça de portfólio para vagas de Front-end/Fullstack Júnior.
- Refletir problemas reais vividos na rotina de suporte de TI, unindo experiência prática de domínio + habilidade técnica.

## 2. Stack técnica

| Camada | Tecnologia | Observação |
|---|---|---|
| Front-end | Angular | Componentização, forms reativos, HttpClient |
| Back-end | C# / ASP.NET Core Web API | API REST |
| Banco de dados | SQL Server (Express para dev local) | Modelagem relacional |
| Autenticação | JWT (JSON Web Token) | Login simples (usuário/técnico) |
| Versionamento | Git + GitHub | Commits organizados por etapa |
| Documentação | Markdown (README) | Este documento evolui junto com o projeto |

**Alternativa mais leve para desenvolvimento:** se a configuração do SQL Server local pesar demais no início, pode-se prototipar com SQLite e migrar o script de criação de tabelas para SQL Server antes de publicar no GitHub — o modelo relacional é o mesmo, muda só o provider no Entity Framework.

## 3. Perfis de usuário (papéis)

| Papel | Permissões |
|---|---|
| **Usuário solicitante** | Abre chamado, acompanha status, comenta no próprio chamado |
| **Técnico/Suporte** | Visualiza fila de chamados, assume, atualiza status, resolve/fecha |
| **Administrador** (opcional, fase avançada) | Gerencia usuários, categorias e relatórios |

## 4. Modelagem de dados (entidades principais)

![Estrutura relacional do HelpDesk](docs/database/estrutura-banco.png)

[Abrir SVG](docs/database/estrutura-banco.svg) ·
[Scripts por tabela e relacionamentos](backend/database/estrutura-relacional.md)

O diagrama representa o modelo proposto pelos scripts SQL Server.


**Usuario**
- Id
- Nome
- Email
- SenhaHash
- Papel (Solicitante / Tecnico / Admin)
- Ativo
- DataCriacao (UTC)

**Chamado**
- Id
- Titulo
- Descricao
- CategoriaId (FK)
- PrioridadeId (FK)
- StatusId (FK)
- UsuarioSolicitanteId (FK)
- TecnicoResponsavelId (FK, nullable)
- DataAbertura
- DataFechamento (nullable)
- Versao (rowversion)

**Categoria**
- Id
- Nome (ex: Hardware, Software, Rede, Acesso)

**Prioridade**
- Id
- Nome (Baixa, Média, Alta, Crítica)

**Status**
- Id
- Nome (Aberto, Em andamento, Aguardando usuário, Resolvido, Fechado)

**Comentario** (histórico/interações do chamado)
- Id
- ChamadoId (FK)
- UsuarioId (FK)
- Texto
- DataHora

## 5. Endpoints da API (visão inicial)

```
POST   /api/auth/login
POST   /api/auth/register

GET    /api/chamados                → lista (filtrada por papel do usuário)
GET    /api/chamados/{id}
POST   /api/chamados
PUT    /api/chamados/{id}/status
PUT    /api/chamados/{id}/assumir
POST   /api/chamados/{id}/comentarios

GET    /api/categorias
GET    /api/prioridades
```

## 6. Telas (front-end Angular)

1. **Login / Cadastro**
2. **Dashboard do solicitante** — lista dos próprios chamados + botão "Abrir novo chamado"
3. **Formulário de abertura de chamado** — título, descrição, categoria, prioridade
4. **Detalhe do chamado** — status, histórico de comentários, campo para novo comentário
5. **Fila do técnico** — lista de chamados abertos/não atribuídos, filtro por categoria/prioridade
6. **Detalhe do chamado (visão técnico)** — botão assumir, alterar status, comentar
7. **(Opcional/fase avançada) Dashboard de indicadores** — chamados por status, tempo médio de resolução

## 7. Etapas do projeto (ordem sugerida)

### Fase 1 — Planejamento e ambiente
- [x] Definir escopo (este documento)
- [x] Criar repositório no GitHub com estrutura de pastas (`/frontend`, `/backend`)
- [x] Configurar ambiente: .NET SDK, SQL Server local/Express, Angular CLI
- [x] Criar diagrama simples do banco (pode usar draw.io ou dbdiagram.io)

### Fase 2 — Back-end base
- [x] Criar projeto ASP.NET Core Web API
- [x] Configurar Entity Framework Core + connection string
- [ ] Criar entidades e migrations (Usuario, Chamado, Categoria, Prioridade, Status, Comentario)
- [ ] Popular tabelas de domínio (seed de Categoria, Prioridade, Status)
- [ ] Implementar autenticação (registro/login com JWT)

### Fase 3 — CRUD de chamados (back-end)
- [ ] Endpoint de criação de chamado
- [ ] Endpoint de listagem (com filtro por papel/usuário)
- [ ] Endpoint de detalhe
- [ ] Endpoint de atualização de status
- [ ] Endpoint de "assumir chamado" (vincular técnico)
- [ ] Endpoint de comentários

### Fase 4 — Front-end base (Angular)
- [ ] Criar projeto Angular, configurar roteamento
- [ ] Tela de login/cadastro + serviço de autenticação (guard de rotas)
- [ ] Layout base (header, menu lateral, área de conteúdo)

### Fase 5 — Front-end funcional
- [ ] Tela de listagem de chamados (solicitante)
- [ ] Formulário de abertura de chamado
- [ ] Tela de detalhe do chamado + comentários
- [ ] Fila do técnico (listagem + filtros)
- [ ] Ações do técnico (assumir, mudar status)

### Fase 6 — Polimento
- [ ] Validações de formulário (front e back)
- [ ] Tratamento de erros e mensagens amigáveis
- [ ] Responsividade (mobile-friendly)
- [ ] Ajustes visuais (evitar "cara de tutorial" — capricho na UI)

### Fase 7 — Documentação e publicação
- [ ] Atualizar este README com prints de tela
- [ ] Instruções de instalação/execução local
- [ ] Publicar no GitHub com commits organizados (idealmente 1 commit relevante por item das fases acima)
- [ ] (Opcional) Deploy simples — ex: back-end em Azure/Render, front-end em Vercel/Netlify, banco em alguma instância gratuita

### Fase 8 — Extensões (se sobrar tempo/gás)
- [ ] Dashboard de indicadores (conecta com a ideia do "Projeto 2" que discutimos)
- [ ] Papel de Administrador
- [ ] Notificações por e-mail ao mudar status

## 8. Como este projeto conversa com seu perfil no LinkedIn

- Pode ser citado na seção **Featured/Destaques** com link do repositório.
- Cada fase concluída pode virar um post curto no LinkedIn mostrando evolução (isso gera visibilidade orgânica).
- No "Sobre" e nas Experiências, você pode referenciar este projeto como prova prática da transição suporte → dev.

---

**Próximo passo:** implementar as entidades e os mapeamentos do modelo relacional no Entity Framework e gerar a migration equivalente antes de aplicar as novas tabelas.
