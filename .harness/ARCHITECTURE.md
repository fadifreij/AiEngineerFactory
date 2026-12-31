# Architecture

This document describes the **actual** architecture of the AI Engineering Factory repository as it exists today, and clearly separates what is implemented from what is planned. All agents working in this repository must read the relevant documents under `.harness/` before making architectural changes, in addition to the root `AGENTS.md`.

Status: Phase 1 baseline (scaffold). The repository currently contains generated project templates plus the AI Engineering Harness agent instructions; the Knowledge Assistant domain features described in `AGENTS.md` are not yet implemented.

## 1. Project overview and architectural goals

The repository hosts two concerns (per root `AGENTS.md`):

1. **Knowledge Assistant application** — planned two separate search experiences over authorized SQL Server data (**Database Search**) and uploaded PDF documents with document/page citations (**PDF Search**).
2. **AI Engineering Harness** — coordinates coding agents (OpenCode) and gates their work through testing, review, and safe integration. Its documents under `.harness/` exist today: `ARCHITECTURE.md`, `WORKFLOW.md`, `GUARDRAILS.md`, `VERIFICATION.md`, `REVIEW_POLICY.md`, `MEMORY.md`, `LESSONS.md`, `DECISIONS.md`, and `TASK_TEMPLATE.md` (task brief template). Root `AGENTS.md` section 8 maps when to read each.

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
    Web -. "no integration yet<br/>(planned)" .-> Api["KnowledgeAssistant.Api<br/>(ASP.NET Core / .NET 10)"]
    Api --> Core["KnowledgeAssistant.Core<br/>(.NET 10 class library)"]
    Tests["KnowledgeAssistant.Core.Tests<br/>(xUnit)"] --> Core
    Api -. "database choice accepted (DEC-007)<br/>implementation planned" .-> Db[("SQL Server 2025 Express + VECTOR<br/>(accepted choice, not configured or implemented)")]
```

Solid arrows are actual compile-time relationships. Dotted arrows are planned or absent:
- The Angular frontend has **no** HTTP client, proxy configuration, or API calls wired up.
- The API has **no** database provider, ORM, vector store, or domain services.
- Database search, PDF ingestion/search, embeddings, and citations are **planned only**.

## 3. Repository structure and project responsibilities

```text
AI-Engineering-Factory/
  AGENTS.md                       Root agent instructions (kept at root; no nested AGENTS.md)
  AIEngineeringFactory.slnx       Solution (XML .slnx format) — lists 3 projects
  global.json                     Pins .NET SDK 10.0.400 (rollForward: latestPatch)
  .gitignore                      VS/.NET ignores; also ignores appsettings.Development.json, .env
  docs/                           Empty local directory (untracked; Git does not track empty dirs)
  .harness/                       Harness documents (all tracked)
    ARCHITECTURE.md
    DECISIONS.md
    GUARDRAILS.md
    LESSONS.md
    MEMORY.md
    REVIEW_POLICY.md
    TASK_TEMPLATE.md              Task brief template
    VERIFICATION.md
    WORKFLOW.md
  src/
    KnowledgeAssistant.Core/      Class library (net10.0)
      KnowledgeAssistant.Core.csproj
      Class1.cs                   Empty placeholder class
    KnowledgeAssistant.Api/       ASP.NET Core Web API (net10.0)
      KnowledgeAssistant.Api.csproj
      Program.cs
      WeatherForecast.cs
      Controllers/WeatherForecastController.cs
      KnowledgeAssistant.Api.http
      appsettings.json, appsettings.Development.json (latter ignored, untracked)
      Properties/launchSettings.json
    KnowledgeAssistant.Web/       Angular 21 application (NOT in the solution)
      angular.json, package.json, package-lock.json, tsconfig*.json
      src/main.ts, src/main.server.ts, src/server.ts, src/index.html, src/styles.scss
      src/app/app.* (default CLI scaffold)
      .vscode/mcp.json            Configures @angular/cli MCP server (VS Code)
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
    Api["KnowledgeAssistant.Api"] -->|ProjectReference| Core["KnowledgeAssistant.Core"]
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
- `Controllers/WeatherForecastController.cs` (`[ApiController]`, `[Route("[controller]")]`, namespace `KnowledgeAssistant.Api.Controllers`) exposes `GET /WeatherForecast` returning five random `WeatherForecast` objects — standard template code, not domain functionality.
- `WeatherForecast.cs` defines the sample model (`Date`, `TemperatureC`, `TemperatureF`, `Summary`) in namespace `KnowledgeAssistant.Api`.
- `KnowledgeAssistant.Api.http` sets `@KnowledgeAssistant.Api_HostAddress = http://localhost:5112` and sends `GET {{KnowledgeAssistant.Api_HostAddress}}/weatherforecast/`.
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
- `src/server.ts`: Express 5 server using `AngularNodeAppEngine` — serves static files from `../browser` and falls back to Angular SSR; example `/api/{*splat}` block appears only inside a block comment (not an active route); listens on `PORT` or `4000`.
- Tooling: `@angular/build:application` builder, `@angular/build:unit-test` (Vitest), strict TypeScript (`tsconfig.json`), Prettier, `.vscode/mcp.json` runs `@angular/cli mcp`.
- `angular.json` build outputs both `browser` and `server` (`outputMode: "server"`) with prerender/SSR.

**Not implemented:** any domain components/services, routing for Database Search vs PDF Search distinction, HTTP client or API proxy, state management, styling system, or authentication UI.

## 8. Data persistence architecture

**Implemented:** None. There is no `DbContext`, ORM package, connection string, migration, repository, or data-access code anywhere in the repository. `appsettings.json` contains only `Logging` and `AllowedHosts`.

**Planned:** SQL Server-backed persistence for authorized Database Search and PDF document metadata/content, following the security rules in `AGENTS.md` (authorization enforced, safe parameterized queries, no unrestricted model-generated SQL). See section 9.

## 9. SQL Server 2025 Express and VECTOR capabilities

**Implemented:** None — no SQL Server NuGet packages or vector configuration exist.

**Accepted database choice vs. planned implementation:** The database choice is **accepted** (`DECISIONS.md` DEC-007, status `Accepted`, confirmed by the human on 2026-12-30; `OD-008` closed in `DECISIONS.md` section 5.2). SQL Server 2025 Express with `VECTOR` capabilities is the approved target for persistence and vector/semantic search, and SQL Server is the approved database for Database Search generally (`AGENTS.md` specifies SQL Server generically). The approved local instance is `localhost\SQLEXPRESS` (version `17.0.1000.7`, Express Edition, where the human verified `VECTOR_DISTANCE` runs); the default instance `localhost` (SQL Server 2019, `15.0`) must **not** be used (no `VECTOR` type, holds unrelated databases).

Accepting the database choice does **not** approve implementation or packages: new packages still require separate human approval (`GUARDRAILS.md` section 3), and **implementation is still only planned**. No SQL Server packages, `DbContext`, connection strings, or vector configuration exist yet, and embeddings generation, vector indexing, and citation retrieval (document/page) are all unimplemented. Open decisions `OD-006` (authentication/authorization/data-access model) and `OD-007` (PDF upload/storage/embeddings pipeline) remain open (`DECISIONS.md` section 4).

## 10. Testing strategy and test boundaries

**Implemented:**
- Backend: `tests/KnowledgeAssistant.Core.Tests` (xUnit 2.9.3, `Microsoft.NET.Test.Sdk` 17.14.1, `xunit.runner.visualstudio` 3.1.4, `coverlet.collector` 6.0.4) references Core only. `UnitTest1.cs` has one empty `[Fact]` (`Test1`).
- Frontend: `src/app/app.spec.ts` uses Vitest via `TestBed` with 2 tests (`should create the app` and `should render title` asserting `<h1>` contains `Hello, knowledge-assistant-web`); run with `ng test` / `npm test`.

**Boundaries and rules:**
- Verification standards and command selection are defined in `AGENTS.md` section 6, `GUARDRAILS.md` section 8, and `VERIFICATION.md` sections 4–5 (linked here rather than restated).
- Core.Tests currently targets Core only; there is no Api integration test project and no Web-to-Api e2e framework (`angular.json` has no `e2e` target; `src/KnowledgeAssistant.Web/README.md` notes Angular CLI does not come with an e2e testing framework by default).

## 11. Configuration and dependency injection

**Implemented:**
- .NET: `Program.cs` registers only MVC controllers and OpenAPI with the built-in `IServiceCollection`; no application services, options classes, or `DbContext` are registered. Configuration files: `appsettings.json` (`Logging`, `AllowedHosts: "*"`) and `appsettings.Development.json` (Logging only). Note `.gitignore` ignores `appsettings.Development.json`, `appsettings.Local.json`, and `.env`, and `git ls-files` confirms `appsettings.Development.json` is **not** tracked (untracked from the index in commit `13a404e`; local file remains on disk — see section 16).
- Angular: DI is configured via `ApplicationConfig` providers in `app.config.ts` and `app.config.server.ts`; no custom services or injection tokens.
- SDK pinned by `global.json` to `10.0.400` (`rollForward: latestPatch`, `allowPrerelease: false`).

**Planned:** interface-based DI for domain services and infrastructure (persistence, PDF/vector, AI), with options bound from configuration and secrets kept out of source control.

## 12. Error handling and logging

**Implemented:**
- Logging levels configured in `appsettings.json` / `appsettings.Development.json` (`Default: Information`, `Microsoft.AspNetCore: Warning`).
- Angular registers `provideBrowserGlobalErrorListeners()` for unhandled browser errors; in `src/main.ts`, browser bootstrap rejection is logged via `.catch((err) => console.error(err))`.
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
- Root `.gitignore` excludes `[Bb]in/`, `[Oo]bj/`, `**/bin/`, `**/obj/`, `.vs/`, `appsettings.Development.json`, `appsettings.Local.json`, and `.env` (it has no `.angular` rule); `src/KnowledgeAssistant.Web/.gitignore` covers Angular artifacts (`/dist`, `/node_modules`, `/.angular/cache`, etc.).

**Not implemented:** CI/CD pipelines, containerization, environment-specific deployment configuration, reverse proxy/API gateway, or hosting for the Angular + API pair. The Web and API run as independent processes with no configured integration.

## 15. Architectural rules for AI coding agents

- **Before making architectural changes, read the relevant documents under `.harness/`** selected via the "When to read it" table in root `AGENTS.md` section 8 (this `ARCHITECTURE.md` plus whichever of `GUARDRAILS.md`, `WORKFLOW.md`, `VERIFICATION.md`, `DECISIONS.md`, `REVIEW_POLICY.md`, `MEMORY.md`, `LESSONS.md` the task touches), and the root `AGENTS.md`. If an instruction is missing or contradictory, stop and report the conflict rather than inventing a policy.
- Root `AGENTS.md` stays at the repository root and nested `AGENTS.md` files are not created (`GUARDRAILS.md` section 7).
- Document the actual implementation; clearly distinguish implemented from planned; do not invent classes, interfaces, services, dependencies, or design patterns.
- Keep `KnowledgeAssistant.Core` independent of ASP.NET Core, Angular, SQL Server, and OpenCode.
- Keep business logic out of controllers, separate application logic from infrastructure, and keep frontend separate from backend.
- Make small, focused, reviewable changes with a short implementation plan; verification rules are in `GUARDRAILS.md` section 8 and `VERIFICATION.md`, reporting rules in `AGENTS.md` section 9.
- Git rules follow `GUARDRAILS.md` section 9; secret rules follow `GUARDRAILS.md` section 1 (linked, not restated here).

## 16. Architectural decisions and future evolution

**Decisions recorded / observed:**
- .NET 10 (`net10.0`) for all .NET projects; Angular 21 standalone with SSR/prerendering for the frontend; xUnit + Vitest for tests.
- Dependency direction is inward to Core (satisfied today).
- Solution uses the `.slnx` format.
- SQL Server 2025 Express with `VECTOR` is the accepted database and vector-store choice (`DECISIONS.md` DEC-007 `Accepted`, confirmed 2026-12-30; OD-008 closed). Local target instance is `localhost\SQLEXPRESS` (`17.0.1000.7`, Express Edition); default instance `localhost` (SQL Server 2019, `15.0`) must not be used. Decision acceptance covers the **database choice only** — implementation is still planned and unimplemented, and package approvals follow `GUARDRAILS.md` section 3.

**Resolved historical items (closed 2026-12-30, kept for traceability):**
- **API spelling (`DECISIONS.md` DEC-012, closed OD-001):** `KnoledgeAssistant.Api` (missing `w`) was corrected to `KnowledgeAssistant.Api` — `.csproj` in `9433f16`, and `.slnx` entry, namespaces, `.http` filename, and `.http` variable in `13a404e`.
- **`.sln` filename claims (`DECISIONS.md` DEC-004 correction note):** earlier versions of this section claimed `AGENTS.md` referenced `AIEngineeringFactory.sln`; `git log` proved `AGENTS.md` never did. The actual solution is `AIEngineeringFactory.slnx` and `.slnx` claims are now consistent across docs.
- **Tracked build outputs and local settings (`DECISIONS.md` DEC-013, closed OD-003):** 15 `obj/` files and `src/KnowledgeAssistant.Api/appsettings.Development.json` were tracked despite `.gitignore`; commit `13a404e` removed them from the index via `git rm -r --cached` with human approval. They are untracked and ignored today.

**Concerns and open items still to resolve:**
1. **Solution scope (`OD-002`):** `KnowledgeAssistant.Web` is not in `AIEngineeringFactory.slnx`. Decide whether to add Web to the solution or keep managing it separately.
2. **Placeholder-only codebase:** `Class1`, `WeatherForecastController`, `UnitTest1` (one empty `[Fact]`), and the Angular welcome page are generated scaffolding; no domain features exist yet.
3. **No frontend-backend integration:** no CORS, API base URL, proxy, or HTTP client.
4. **Security not yet implemented:** no auth scheme/policies despite `UseAuthorization()`, `AllowedHosts: "*"`, no upload/PDF handling or prompt-injection controls.

**Assumptions / undocumented areas:**
- Implementation details of the accepted database choice (`DECISIONS.md` DEC-007 `Accepted`) are not in configuration or code yet: connection string values (secret rules in `GUARDRAILS.md` section 1), EF Core/provider packages (package approvals in `GUARDRAILS.md` section 3), schema design, vector index parameters, and embedding model are all still unimplemented/undecided. `AGENTS.md` also still names only "SQL Server" generically.
- Deployment/runtime topology (`OD-009`), authentication model (`OD-006`), PDF storage/upload/embedding pipeline (`OD-007`), and authorization model for Database Search (`OD-006`) are not yet specified (`DECISIONS.md` section 4).
- Root `AGENTS.md` heading line 2 is `# AI Engineering Factory — Agent Instructions` with a real UTF-8 em dash (verified in working tree and `git show 7f68731:AGENTS.md`). An earlier note about a `?"` character reflected console display encoding, not file content, and is corrected here.

**Future evolution:** implement Core domain/application abstractions first (independent of infrastructure), then persistence and search infrastructure using the accepted SQL Server 2025 Express + VECTOR database choice (`DECISIONS.md` DEC-007 `Accepted`, OD-008 closed — database choice accepted, implementation still planned) once still-open decisions `OD-006` and `OD-007` are resolved and required packages are approved (`GUARDRAILS.md` section 3), then API endpoints with authorization and parameterized queries, then Angular UI for the two separate search experiences, with CI/CD and hosting topology decided under `OD-009`. The `.harness/` documents already exist; use `AGENTS.md` section 8 to find the relevant ones.
