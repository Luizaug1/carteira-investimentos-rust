# Carteira de Investimentos Fullstack com Rust

Versão preparada para estudo local a partir do projeto-base da DIO:
`digitalinnovationone/rust-fullstack-carteira-investimentos`.

## O que o projeto faz

A aplicação demonstra uma carteira de investimentos Fullstack construída com Rust. A base contém:

- servidor HTTP com **Axum**;
- PostgreSQL com **SQLx**;
- autenticação com senha, cookie e **JWT**;
- templates HTML com **Askama**;
- banco local via **Docker Compose**;
- API para listar, criar e atualizar ativos;
- testes com `sqlx::test` e snapshots do **Insta**.

A aplicação sobe em `http://localhost:3000`.

## Ajustes desta versão

Para facilitar o uso local no Windows, esta cópia adiciona:

- `.env.example` e proteção do `.env` no `.gitignore`;
- correção da variável de configuração do PostgreSQL para `POSTGRES_DB`;
- remoção das credenciais de demonstração hardcoded do código: JWT e acesso administrativo passam a vir do `.env`;
- `scripts/Verificar-Ambiente.ps1`;
- `scripts/Preparar-Local.ps1`;
- `scripts/Iniciar-Local.ps1`;
- documentação completa de instalação e solução de problemas.

O código funcional do projeto-base foi mantido; os ajustes acima são de preparação e documentação do ambiente.

---

# Instalação no Windows 11

## 1. Instalar Rust

Instale Rust com **rustup** usando o instalador oficial para Windows.

Depois, feche e abra o PowerShell novamente e confirme:

```powershell
rustc --version
cargo --version
rustup --version
```

Se o instalador do Rust informar que faltam ferramentas C/C++, instale o **Visual Studio Build Tools** com o workload de desenvolvimento Desktop com C++.

## 2. Instalar Docker Desktop

Instale o Docker Desktop e use o backend WSL 2 recomendado para a maioria dos PCs Windows.

Depois de abrir o Docker Desktop e esperar o engine iniciar, confirme:

```powershell
docker --version
docker compose version
```

Se o Docker reclamar de WSL, abra o PowerShell como Administrador e verifique/atualize:

```powershell
wsl --version
wsl --update
```

Reinicie o Windows se a instalação do WSL/Docker solicitar.

## 3. Abrir o projeto

Extraia o ZIP e, no PowerShell, entre na pasta:

```powershell
cd "C:\CAMINHO\PARA\carteira-investimentos-rust"
```

Opcionalmente, faça uma checagem rápida:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Verificar-Ambiente.ps1
```

## 4. Criar o `.env`

```powershell
Copy-Item .env.example .env
notepad .env
```

Substitua os dois valores `CHANGE_ME` por valores longos e aleatórios. Se preferir, pule esta criação manual e use o script `Preparar-Local.ps1`, que gera esses valores automaticamente.

O `.env` fica ignorado pelo Git e não deve ser publicado.

## 5. Subir o PostgreSQL

```powershell
docker compose up -d db
```

Confirme:

```powershell
docker compose ps
```

O PostgreSQL desta configuração fica exposto localmente na porta `5432`.

## 6. Instalar o SQLx CLI

Instale uma vez:

```powershell
cargo install sqlx-cli --no-default-features --features native-tls,postgres
```

Confirme:

```powershell
cargo sqlx --version
```

## 7. Aplicar as migrations

Isto é importante **antes da primeira compilação**, pois o projeto-base usa macros SQLx que validam consultas em tempo de compilação.

```powershell
cargo sqlx migrate run
```

Você deverá ter as tabelas `assets` e `users` no PostgreSQL.

## 8. Compilar e iniciar

```powershell
cargo run
```

Na primeira compilação o Cargo precisará baixar e compilar as dependências, então pode demorar alguns minutos.

Quando o servidor estiver ativo, abra:

```text
http://localhost:3000
```

Ou diretamente:

```text
http://localhost:3000/login
```

Na implementação original, ao informar um usuário ainda inexistente na tela de login, ele é cadastrado e autenticado automaticamente.

---

# Jeito automatizado

Depois de instalar **Rust** e **Docker Desktop**, você pode deixar o script preparar o restante:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Preparar-Local.ps1
```

Depois, para iniciar:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\Iniciar-Local.ps1
```

O script de preparação cria `.env` com segredos locais aleatórios se necessário, sobe o banco, espera o PostgreSQL responder, instala o SQLx CLI se ele não estiver disponível, aplica as migrations e executa `cargo check`.

---

# Testes

Com o Docker/PostgreSQL ativo e as migrations aplicadas:

```powershell
cargo test
```

Outras verificações úteis:

```powershell
cargo fmt -- --check
cargo check
```

## Testando a leitura da API

Com a aplicação rodando:

```powershell
Invoke-RestMethod -Method Get -Uri "http://localhost:3000/api/assets"
```

As operações administrativas de criação/alteração usam a variável local `ADMIN_SECRET_KEY`. Esta versão também lê a chave do JWT de `JWT_SECRET_KEY`, evitando manter esses valores hardcoded no código-fonte.

---

# Parar o projeto

Pare o servidor Rust com `Ctrl + C` no PowerShell onde `cargo run` está executando.

Para parar o PostgreSQL:

```powershell
docker compose down
```

Os dados continuam no volume Docker.

Para apagar **também todos os dados do banco local** e começar do zero:

```powershell
docker compose down -v
```

> Atenção: `-v` remove o volume e apaga os dados persistidos do PostgreSQL deste projeto.

---

# Problemas comuns

## `cargo` ou `rustc` não reconhecido

Feche e abra o PowerShell após instalar Rust. Depois:

```powershell
rustup update stable
rustc --version
cargo --version
```

## Erro de linker / Visual C++

Instale **Visual Studio Build Tools** com as ferramentas C++ para desktop e reinicie o terminal.

## Docker não inicia

Confira:

```powershell
wsl --version
docker --version
docker compose version
```

Abra o Docker Desktop e aguarde o engine ficar ativo.

## Porta 5432 ocupada

```powershell
Get-NetTCPConnection -LocalPort 5432 -ErrorAction SilentlyContinue
```

Se já existir outro PostgreSQL nessa porta, pare o serviço conflitante ou altere de forma consistente a porta em `compose.yml` e em `DATABASE_URL`.

## SQLx informa que a tabela não existe durante a compilação

Garanta que o banco esteja ativo e rode as migrations primeiro:

```powershell
docker compose up -d db
cargo sqlx migrate run
cargo check
```

## Quero zerar o banco

```powershell
docker compose down -v
docker compose up -d db
cargo sqlx migrate run
```

---

# Estrutura principal

```text
.
├── migrations/             # migrations PostgreSQL
├── scripts/                # auxiliares PowerShell adicionados nesta versão
├── src/
│   ├── auth/               # autenticação/admin/JWT
│   ├── routes/             # rotas API e frontend
│   ├── app.rs              # inicialização do servidor
│   ├── error.rs            # erros da aplicação
│   ├── models.rs           # modelos de dados
│   └── repository.rs       # acesso ao PostgreSQL
├── templates/
│   └── login.html          # página Askama
├── .env.example
├── Cargo.toml
└── compose.yml
```

## Tecnologias

Rust, Cargo, Axum, Tokio, SQLx, PostgreSQL, Docker Compose, Askama, JWT, password-auth, Serde, Tracing e Insta.

## Próxima evolução sugerida para o desafio DIO

Depois de confirmar que a base funciona, uma evolução pequena e fácil de explicar no README é criar um dashboard de ativos com cálculo do valor total da carteira, validação de valores e testes. Faça essa etapa em um commit separado para ficar claro o que foi alterado por você em relação ao projeto-base.
