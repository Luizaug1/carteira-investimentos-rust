# Alterações desta cópia

Base: `digitalinnovationone/rust-fullstack-carteira-investimentos`.

Alterações feitas para facilitar o estudo e a execução local:

1. Adicionado `.env.example` e `.env` passou a ser ignorado pelo Git.
2. Segredos de autenticação JWT e acesso administrativo deixaram de ficar hardcoded e passaram a ser lidos de variáveis de ambiente locais.
3. Corrigida a chave de configuração do container PostgreSQL para `POSTGRES_DB`.
4. Adicionados scripts PowerShell para verificar, preparar e iniciar o ambiente local.
5. Adicionado README em PT-BR com instalação, migrations, execução, testes e troubleshooting.

Nenhum `.env` real, token, chave privada ou credencial pessoal foi incluído no ZIP.

## Validação neste ambiente

O conteúdo do repositório-base foi inspecionado e reconstruído a partir do GitHub público. A estrutura e os arquivos foram verificados estaticamente.

Este ambiente de geração não possui Rust/Cargo, Docker nem PowerShell instalados, portanto `cargo check`, `cargo test`, Docker Compose e os scripts `.ps1` não puderam ser executados aqui. O script `Preparar-Local.ps1` executará `cargo check` no computador local depois de preparar banco e migrations.
