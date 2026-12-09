# Repository Guidelines

## Project Structure & Module Organization

This directory (`Contabilista/3532` within the parent Git repository) contains Senior LSP business rules for quotation workflows. Source files live directly in this directory:

- `iniciaOrcamento.LSP`: initializes quotation headers, defaults, and customer address information.
- `AdicionarItemAoOrcamento.LSP`: validates products, prices, and stock; selects transactions and warehouses; inserts quotation items.
- `SimularPedido.LSP`: calls `SimularPedidos_2` and persists returned item, header, and installment values.

The rules depend on Senior runtime variables, SGI components, internal services, and database tables such as `USU_T119OCT`, `USU_T119OCI`, and `USU_T119PAR`. No separate tests, assets, or build configuration are present here.

## Build, Test, and Development Commands

Run these review commands from this directory:

- `git status --short -- .`: inspect local changes, including untracked rules.
- `git diff -- .`: review tracked source edits.
- `git diff --check -- .`: detect whitespace errors in tracked changes.

There is no standalone build or test command. Validate changed rules in the target Senior rule editor and execute their associated screen actions in a nonproduction environment with the required schema and services.

## Coding Style & Naming Conventions

Use two spaces for new indentation and follow the surrounding brace layout. Preserve Portuguese identifiers and messages, `.LSP` filenames, semicolon terminators, and existing file encoding. Avoid unrelated reformatting.

Declare types with `Definir`; follow prefixes such as `a` for Alfa, `n` for Numero, `d` for Data, `cur` for cursors, and `ws` for services. Preserve existing service-field mappings. Use SQL bind parameters (`:nCodEmp`), retain multiline continuation backslashes, close opened cursors, and destroy dynamically created SQL handles.

## Testing Guidelines

No automated framework or coverage threshold is configured. Manually verify quotation creation, valid item insertion, missing inputs, insufficient stock, and affected transaction/warehouse branches. For simulation changes, compare persisted totals and installments with service results and exercise error rollback. Record inputs, expected outcomes, and actual results in the PR.

## Commit & Pull Request Guidelines

The available history contains only `fm`, so no established message convention is evident. Use descriptive imperative messages, for example `Corrige validacao de estoque do orcamento`. Keep commits focused. PRs should explain changed behavior, affected rules and tables, relevant issue links, and Senior validation results; include screenshots when screen behavior changes.

## Data Integrity

Preserve company, branch, and quotation filters and transaction rollback handling. Do not commit credentials or customer data. Document dependencies on environment-specific transaction and warehouse codes.
