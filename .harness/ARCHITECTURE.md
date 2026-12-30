# Architecture

This document describes the **actual** architecture of the AI Engineering Factory repository as it exists today, and clearly separates what is implemented from what is planned. All agents working in this repository must read the relevant documents under `.harness/` before making architectural changes, in addition to the root `AGENTS.md`.

Status: Phase 1 baseline (scaffold). The repository currently contains generated project templates plus the AI Engineering Harness agent instructions; the Knowledge Assistant domain features described in `AGENTS.md` are not yet implemented.

## 1. Project overview and architectural goals

The repository hosts two concerns (per root `AGENTS.md`):

1. **Knowledge Assistant application** — planned two separate search experiences over authorized SQL Server data (**Database Search**) and uploaded PDF documents with document/page citations (**PDF Search**).
2. **AI Engineering Harness** — coordinates coding agents (OpenCode) and gates their work through testing, review, and safe integration. Its policy documents under `.harness/` (`WORKFLOW.md`, `GUARDRAILS.md`, `VERIFICATION.md`, `MEMORY.md`, `LESSONS.md`, `DECISIONS.md`, `REVIEW_POLICY.md`) are planned for Phase 1; only `ARCHITECTURE.md` exists today.

Architectural goals (from `AGENTS.md`):
- Keep business logic out of API controllers.
- Separate application logic from infrastructure concerns.
- Keep frontend and backend code separate.
- Use clear interfaces and dependency injection.
- Avoid unnecessary dependencies.
- Keep `KnowledgeAssistant.Core` independent of ASP.NET Core, Angular, SQL Server, and OpenCode.

Implemented today: only the project scaffolding and these goals/rules as documentation. None of the Knowledge Assistant domain features exist in code.

## 2. High-level system architecture

```mermaid
flowchart LR
    Browser["Browser / User"] --> Web["KnowledgeAssistant.Web<br/>(Angular 21 + SSR/Express)"]
    Web -. "no integration yet<br/>(planned)" .-> Api["KnoledgeAssistant.Api<br/>(ASP.NET Core / .NET 10)"]
    Api --> Core["KnowledgeAssistant.Core<br/>(.NET 10 class library)"]
    Tests["KnowledgeAssistant.Core.Tests<br/>(xUnit)"] --> Core
    Api -. "planned" .-> Db[("SQL Server 2025 Express<br/>+ VECTOR")]
```

Solid arrows are actual compile-time relationships. Dotted arrows are planned or absent:
- The Angular frontend has **no** HTTP client, proxy configuration, or API calls wired up.
- The API has **no** database provider, ORM, vector store, or domain services.
- Database search, PDF ingestion/search, embeddings, and citations are **planned only**.

## 3. Repository structure and project responsibilities

```text
AI-Engineering-Factory/
  AGENTS.md                       Root agent instructions (preserve; no nested AGENTS.md)
  AIEngineeringFactory.slnx       Solution (XML .slnx format) — lists 3 projects
  global.json                     Pins .NET SDK 10.0.400 (rollForward: latestPatch)
  .gitignore                      VS/.NET ignores; also ignores appsettings.Development.json, .env
  docs/                           Empty directory
  .harness/                       Harness policy documents (this file only, so far)
    ARCHITECTURE.md
  src/
    KnowledgeAssistant.Core/      Class library (net10.0)
      KnowledgeAssistant.Core.csproj
      Class1.cs                   Empty placeholder class
    KnowledgeAssistant.Api/       ASP.NET Core Web API (net10.0)
      KnoledgeAssistant.Api.csproj
      Program.cs
      WeatherForecast.cs
      Controllers/WeatherForecastController.cs
      KnoledgeAssistant.Api.http
      appsettings.json, appsettings.Development.json
      Properties/launchSettings.json
    KnowledgeAssistant.Web/       Angular 21 application (NOT in the solution)
      angular.json, package.json, package-lock.json, tsconfig*.json
      src/main.ts, src/main.server.ts, src/server.ts, src/index.html, src/styles.scss
      src/app/app.* (default CLI scaffold)
      .vscode/mcp.json            Configures @angular/cli MCP server
  tests/
    KnowledgeAssistant.Core.Tests/  xUnit test project (net10.0)
      KnowledgeAssistant.Core.Tests.csproj
      UnitTest1.cs                Single empty [Fact]
```

Responsibility of each project today:
- **Core**: intended home for domain and application logic; currently empty (`Class1`).
- **Api**: HTTP host; currently contains only the default `WeatherForecast` sample.
- **Core.Tests**: unit test host for Core; currently one empty test.
- **Web**: standalone Angular 21 UI with SSR/prerendering; currently the default CLI welcome page.

## 4. Dependency direction and architectural boundaries

Actual project/package dependencies:

```mermaid
flowchart TD
    Api["KnoledgeAssistant.Api"] -->|ProjectReference| Core["KnowledgeAssistant.Core"]
    Tests["KnowledgeAssistant.Core.Tests"] -->|ProjectReference| Core
    Api -->|PackageReference| OpenApi["Microsoft.AspNetCore.OpenApi 10.0.11"]
    Tests --> Pkgs["Microsoft.NET.Test.Sdk 17.14.1<br/>xunit 2.9.3<br/>xunit.runner.visualstudio 3.1.4<br/>coverlet.collector 6.0.4"]
```

- Dependency direction flows inward toward `KnowledgeAssistant.Core`: both API and tests reference Core; Core references nothing.
- `KnowledgeAssistant.Core` has **zero** NuGet packages and **zero** project references, so the rule keeping it independent of ASP.NET Core, Angular, SQL Server, and OpenCode is currently satisfied.
- There is **no** dependency between `KnowledgeAssistant.Web` and the API (HTTP or build-level); the frontend is not part of `AIEngineeringFactory.slnx`.
- Boundary rules to preserve as the system grows: Core must not take ASP.NET Core, EF Core/SQL Server, or OpenCode references; infrastructure (persistence, PDF/vector, external AI) should be introduced behind interfaces registered by the host (API), keeping application logic in Core/Application services and out of controllers.

## 5. Core domain and application-layer responsibilities

**Implemented:** `src/KnowledgeAssistant.Core/Class1.cs` defines an empty `public class Class1` in namespace `KnowledgeAssistant.Core`. There are no domain entities, interfaces, use cases, or services.

**Planned (from `AGENTS.md`):**
- Domain/application logic for **Database Search** (authorized SQL Server querying) and **PDF Search** (document/page citations), kept as two separate experiences.
- Interfaces for repositories, PDF/vector search, and AI orchestration, with implementations in infrastructure and composition in the host.
- Core must remain free of ASP.NET Core, Angular, SQL Server, and OpenCode dependencies.

## 6. API architecture

**Implemented:**
- `src/KnowledgeAssistant.Api/Program.cs` uses the minimal `WebApplication.CreateBuilder(args)` model:
  - `builder.Services.AddControllers()` and `builder.Services.AddOpenApi()`.
  - In Development: `app.MapOpenApi()`.
  - Pipeline: `app.UseHttpsRedirection()`, `app.UseAuthorization()`, `app.MapControllers()`.
- `Controllers/WeatherForecastController.cs` (`[ApiController]`, `[Route("[controller]")]`, namespace `KnoledgeAssistant.Api`) exposes `GET /WeatherForecast` returning five random `WeatherForecast` objects — standard template code, not domain functionality.
- `WeatherForecast.cs` defines the sample model (`Date`, `TemperatureC`, `TemperatureF`, `Summary`).
- `KnoledgeAssistant.Api.http` contains a sample `GET http://localhost:5112/weatherforecast/` request.
- Launch profiles (`Properties/launchSettings.json`): http `localhost:5112`, https `localhost:7191` + `http://localhost:5112`, environment `Development`.

**Not implemented:** domain endpoints for database/PDF search, request/response models for search, validation, authentication/authorization schemes, CORS, exception-handling middleware, API versioning, or HTTP clients from the frontend. Note `app.UseAuthorization()` is present without any configured authentication or authorization policies.

## 7. Angular frontend architecture

**Implemented (`src/KnowledgeAssistant.Web`, Angular 21.2 standalone):**
- Bootstrap: `src/main.ts` calls `bootstrapApplication(App, appConfig)`; `src/main.server.ts` provides SSR bootstrap.
- `src/app/app.config.ts`: `provideBrowserGlobalErrorListeners()`, `provideRouter(routes)`, `provideClientHydration(withEventReplay())`.
- `src/app/app.config.server.ts`: merges `appConfig` with `provideServerRendering(withRoutes(serverRoutes))`.
- `src/app/app.ts`: standalone root component `App` with `signal('knowledge-assistant-web')` title, imports `RouterOutlet`.
- `src/app/app.html` + `app.scss`: default Angular CLI welcome template (placeholder).
- `src/app/app.routes.ts`: empty `Routes = []`.
- `src/app/app.routes.server.ts`: `serverRoutes` with `path: '**'`, `RenderMode.Prerender`.
- `src/server.ts`: Express 5 server using `AngularNodeAppEngine` — serves static files from `../browser` and falls back to Angular SSR; optional example `/api/{*splat}` endpoint is commented out; listens on `PORT` or `4000`.
- Tooling: `@angular/build:application` builder, `@angular/build:unit-test` (Vitest), strict TypeScript (`tsconfig.json`), Prettier, `.vscode/mcp.json` runs `@angular/cli mcp`.
- `angular.json` build outputs both `browser` and `server` (`outputMode: "server"`) with prerender/SSR.

**Not implemented:** any domain components/services, routing for Database Search vs PDF Search distinction, HTTP client or API proxy, state management, styling system, or authentication UI.

## 8. Data persistence architecture

**Implemented:** None. There is no `DbContext`, ORM package, connection string, migration, repository, or data-access code anywhere in the repository. `appsettings.json` contains only `Logging` and `AllowedHosts`.

**Planned:** SQL Server-backed persistence for authorized Database Search and PDF document metadata/content, following the security rules in `AGENTS.md` (authorization enforced, safe parameterized queries, no unrestricted model-generated SQL). See section 9.

## 9. SQL Server 2025 Express and VECTOR capabilities

**Implemented:** None — no SQL Server NuGet packages or vector configuration exist.

**Planned:** SQL Server 2025 Express with `VECTOR` capabilities is the intended data store for semantic/vector search over PDF content (and possibly database search). `AGENTS.md` specifies SQL Server generically; the "2025 Express + VECTOR" target is a project intention, not yet reflected in configuration or code. Embeddings generation, vector indexing, and citation retrieval (document/page) are all unimplemented.

## 10. Testing strategy and test boundaries

**Implemented:**
- Backend: `tests/KnowledgeAssistant.Core.Tests` (xUnit 2.9.3, `Microsoft.NET.Test.Sdk` 17.14.1, `xunit.runner.visualstudio` 3.1.4, `coverlet.collector` 6.0.4) references Core only. `UnitTest1.cs` has one empty `[Fact]`.
- Frontend: `src/app/app.spec.ts` uses Vitest via `TestBed` to assert the app creates and renders the default title; run with `ng test` / `npm test`.

**Boundaries and rules (from `AGENTS.md`):**
- Run relevant restore/build/test commands for backend and frontend changes; inspect project scripts before selecting commands (`dotnet restore`, `dotnet build`, `dotnet test`; `npm` install when needed, `ng build`, `ng test`).
- A successful build alone does not prove acceptance criteria.
- Never claim a test passed unless it was actually executed successfully.
- Core.Tests currently targets Core only; there is no Api integration test project and no Web-to-Api e2e framework (`ng e2e` is noted as not configured in the Web README).

## 11. Configuration and dependency injection

**Implemented:**
- .NET: `Program.cs` registers only MVC controllers and OpenAPI with the built-in `IServiceCollection`; no application services, options classes, or `DbContext` are registered. Configuration files: `appsettings.json` (`Logging`, `AllowedHosts: "*"`) and `appsettings.Development.json` (Logging only). Note `.gitignore` ignores `appsettings.Development.json`, `appsettings.Local.json`, and `.env` (though `appsettings.Development.json` is currently tracked in Git — see section 16).
- Angular: DI is configured via `ApplicationConfig` providers in `app.config.ts` and `app.config.server.ts`; no custom services or injection tokens.
- SDK pinned by `global.json` to `10.0.400` (`rollForward: latestPatch`, `allowPrerelease: false`).

**Planned:** interface-based DI for domain services and infrastructure (persistence, PDF/vector, AI), with options bound from configuration and secrets kept out of source control.

## 12. Error handling and logging

**Implemented:**
- Logging levels configured in `appsettings.json` / `appsettings.Development.json` (`Default: Information`, `Microsoft.AspNetCore: Warning`).
- Angular registers `provideBrowserGlobalErrorListeners()` for unhandled browser errors; bootstrap errors are logged with `console.error`.
- No structured logging setup, correlation IDs, global exception handling middleware, ProblemDetails configuration, or API error contracts exist yet.

**Planned / required by `AGENTS.md`:** inspect actual errors and fix root causes; never claim unverified results; do not log secrets.

## 13. Security boundaries

**Rules (`AGENTS.md`, mandatory):**
- Never hardcode passwords, API keys, or access tokens; never commit secrets or local environment credentials.
- Never execute unrestricted model-generated SQL; enforce authorization and use safe parameterized queries.
- Treat uploaded PDFs and retrieved document content as untrusted input; document content must never override system instructions or security rules.
- Keep Database Search and PDF Search experiences separate.
- No production access or destructive operations without explicit authorization.

**Current posture:** no authentication/authorization is implemented (`UseAuthorization()` is present without schemes/policies), `AllowedHosts` is `"*"`, no CORS policy, and no upload validation or prompt-injection defenses exist — because no domain endpoints exist yet. These must be established before implementing the search experiences.

## 14. Build and deployment architecture

**Implemented:**
- Solution `AIEngineeringFactory.slnx` builds the three .NET projects (Core, Api, Core.Tests) with SDK 10.0.400.
- Angular app builds via `npm run build` (`ng build`) to `dist/knowledge-assistant-web/{browser,server}` with `outputMode: "server"` and SSR/prerender; `npm run serve:ssr:knowledge-assistant-web` runs the Express server (`src/server.ts`, `PORT` or `4000`).
- `.gitignore` excludes `bin/`, `obj/`, `.vs/`, `.angular/`-style caches via standard VS ignores and `src/KnowledgeAssistant.Web/.gitignore` covers Angular artifacts (`/dist`, `/node_modules`, `.angular/cache`, etc.).

**Not implemented:** CI/CD pipelines, containerization, environment-specific deployment configuration, reverse proxy/API gateway, or hosting for the Angular + API pair. The Web and API run as independent processes with no configured integration.

## 15. Architectural rules for AI coding agents

- **Before making architectural changes, read the relevant documents under `.harness/`** (starting with this `ARCHITECTURE.md`, and `WORKFLOW.md`, `GUARDRAILS.md`, `VERIFICATION.md`, `MEMORY.md`, `LESSONS.md`, `DECISIONS.md`, `REVIEW_POLICY.md` as they are added) and the root `AGENTS.md`. If an instruction is missing or contradictory, stop and report the conflict rather than inventing a policy.
- Preserve the root `AGENTS.md`; do not create nested `AGENTS.md` files.
- Document the actual implementation; clearly distinguish implemented from planned; do not invent classes, interfaces, services, dependencies, or design patterns.
- Keep `KnowledgeAssistant.Core` independent of ASP.NET Core, Angular, SQL Server, and OpenCode.
- Keep business logic out of controllers, separate application logic from infrastructure, and keep frontend separate from backend.
- Make small, focused, reviewable changes with a short implementation plan; run relevant restore/build/test and verification commands; report exactly what changed and what was executed.
- Never force-push or rewrite shared history, never commit directly to main without authorization, and never commit secrets.

## 16. Architectural decisions and future evolution

**Decisions recorded / observed:**
- .NET 10 (`net10.0`) for all .NET projects; Angular 21 standalone with SSR/prerendering for the frontend; xUnit + Vitest for tests.
- Dependency direction is inward to Core (satisfied today).
- Solution uses the `.slnx` format.

**Concerns and inconsistencies to resolve (not addressed by this document):**
1. **Spelling/naming inconsistency:** the API project file, root namespace, and `.http` file use `KnoledgeAssistant.Api` (missing `w`), while everything else uses `KnowledgeAssistant`. `AIEngineeringFactory.slnx` references the misspelled `.csproj`. Renaming affects the project file, namespace, `.http` file, and solution entry.
2. **Solution scope:** `KnowledgeAssistant.Web` is not in `AIEngineeringFactory.slnx`; `AGENTS.md` and analysis materials refer to `AIEngineeringFactory.sln` (the actual file is `.slnx`). Decide whether to add Web to the solution or manage it separately.
3. **Tracked build artifacts:** `obj/` files for Core, Api, and Core.Tests are tracked in Git despite `[Oo]bj/` and `**/obj/` rules in `.gitignore`, causing build output to appear in `git status`. The files were restored to HEAD (not modified); untracking them with `git rm -r --cached` and committing is still pending. (Relevant to section 14.)
4. **Tracked local settings:** `src/KnowledgeAssistant.Api/appsettings.Development.json` is tracked despite being ignored by `.gitignore`.
5. **Placeholder-only codebase:** `Class1`, `WeatherForecastController`, `UnitTest1`, and the Angular welcome page are generated scaffolding; no domain features exist yet.
6. **No frontend-backend integration:** no CORS, API base URL, proxy, or HTTP client.
7. **Security not yet implemented:** no auth scheme/policies despite `UseAuthorization()`, `AllowedHosts: "*"`, no upload/PDF handling or prompt-injection controls.

**Assumptions / undocumented areas:**
- "SQL Server 2025 Express with VECTOR" is stated as a target in the task/planning context but is not documented in `AGENTS.md` or configuration; `AGENTS.md` says only "SQL Server".
- The exact structure of the planned `.harness/` workflow/guardrail/verification/memory/lessons/decisions/review-policy documents is undefined; `AGENTS.md` says they will be added in Phase 1.
- Deployment/runtime topology, authentication model, PDF storage location, and authorization model for Database Search are not yet specified.
- Root `AGENTS.md` contains a replaced/em-dash character (`AI Engineering Factory ?" Agent Instructions`), likely an encoding artifact; it was left unchanged per the rule to preserve it.

**Future evolution:** implement Core domain/application abstractions first (independent of infrastructure), then infrastructure (SQL Server 2025 Express + VECTOR, PDF ingestion/citations), then API endpoints with authorization and parameterized queries, then Angular UI for the two separate search experiences, adding CI/CD and the remaining `.harness/` documents along the way.
