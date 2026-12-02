# Rust Vue Starter Kit

An unofficial Vue 3 and Inertia starter kit for [Laravel for Rust](https://laravel.com/rust/docs), kept in sync with the official application skeleton.

> This is an independent community project and is not officially affiliated with, endorsed by, or maintained by Laravel. Laravel is a trademark of its respective owner.

## Purpose

The official skeleton at [laravel/rust](https://github.com/laravel/rust) ships a React frontend. This project is the same application with the frontend written in Vue 3 instead. The backend, configuration, routes, Inertia page names and props are unchanged, and the project stays as close to upstream as possible so that upstream improvements can be merged in regularly.

## Technology stack

- **Backend:** [Laravel for Rust](https://laravel.com/rust/docs), unchanged from upstream
- **Frontend:** Vue 3 with the Composition API and `<script setup>`
- **Glue:** [Inertia.js](https://inertiajs.com) v3, with optional server-side rendering
- **Language:** TypeScript, checked with `vue-tsc`
- **Styling:** Tailwind CSS v4
- **Tooling:** Vite Plus for development, builds, linting and formatting

## Requirements

- Rust (stable)
- Node.js 22.18+, 24.11+ or 26+
- PostgreSQL

## Installation

```shell
git clone https://github.com/shaungsimpson/rust-vue-starter-kit.git my-app
cd my-app
cp .env.example .env
```

Point `DATABASE_URL` in `.env` at your PostgreSQL database, then:

```shell
cargo run -- key:generate
cargo run -- migrate
npm install
```

If you have the `laravel` CLI installed, `laravel <command>` works in place of `cargo run -- <command>`.

## Development

```shell
npm run dev
```

This starts the Rust server, a queue worker and the Vite dev server together, and restarts the Rust processes when the backend changes. The application runs at the `APP_URL` in `.env`, which is `http://localhost:8000` by default.

Pages live in `resources/js/pages/` as Vue single-file components. A handler that calls `inertia::render("Posts/Index", ...)` renders `resources/js/pages/Posts/Index.vue`.

### Checks

| Check | Command |
| --- | --- |
| Rust formatting | `cargo fmt --check` |
| Rust lint | `cargo clippy --all-targets -- -D warnings` |
| Backend tests | `cargo test` |
| Frontend type check | `npm run types:check` |
| Frontend lint and formatting | `npm run check` |
| Production build | `npm run build` |
| Production build with SSR | `npm run build:ssr` |

CI runs all of these on every pull request.

### Server-side rendering

Set `INERTIA_SSR=true`, build with `npm run build:ssr`, and run `node bootstrap/ssr/app.js` alongside the application.

## Upstream synchronisation

| Branch | Purpose |
| --- | --- |
| `0.x` | An exact mirror of upstream's `0.x`. Never commit to it. |
| `vue/0.x` | The Vue starter kit, and the default branch. |
| `feature/*` | Work in progress, merged into `vue/0.x` by pull request. |
| `sync/upstream-<sha>` | Created by the sync workflow. |

The [Sync upstream](.github/workflows/sync-upstream.yml) workflow runs daily and can be started by hand from the Actions tab. It:

1. Fast-forwards `0.x` to upstream. It never force-pushes, so a mirror that has drifted is reported instead of overwritten.
2. Merges upstream into a new `sync/upstream-<sha>` branch from `vue/0.x` and opens a pull request. CI runs on the pull request, and a maintainer reviews and merges it. Nothing is merged automatically.
3. Reports merge conflicts in a single issue labelled `upstream-sync`. Later runs add to that issue rather than opening new ones, and it closes once `vue/0.x` includes upstream.

Upstream changes to React files will conflict with their Vue versions. Resolve them by porting the change to the matching `.vue` file.

The workflow needs a `SYNC_TOKEN` repository secret: a fine-grained personal access token for this repository only, with read and write access to Contents, Pull requests, Issues and Workflows. `GITHUB_TOKEN` isn't enough, because it can't push upstream changes to workflow files and pull requests it opens don't trigger CI.

Dependabot keeps Cargo, npm and GitHub Actions dependencies up to date against `vue/0.x`.

## Contributing

1. Branch from `vue/0.x` as `feature/<name>`.
2. Keep changes small and close to upstream. Frontend changes should match the upstream React behaviour unless there's a clear Vue reason to differ.
3. Run the checks above, then open a pull request against `vue/0.x`.

Changes to the framework itself belong in [laravel/rust](https://github.com/laravel/rust), not here.

## Known limitations

- This is the application skeleton only: a welcome page and an error page. Authentication and other starter-kit features aren't included.
- Only upstream's default branch (`0.x`) is mirrored.
- The welcome page keeps upstream's Laravel logo and documentation link so that it matches the official skeleton.
- Upstream frontend changes always need porting by hand.
- The `SYNC_TOKEN` expires and needs renewing.

## Security

Report vulnerabilities in this starter kit through [GitHub's private vulnerability reporting](https://github.com/shaungsimpson/rust-vue-starter-kit/security/advisories/new). Report vulnerabilities in Laravel for Rust itself to the Laravel team, as described in the [upstream repository](https://github.com/laravel/rust).

## Attribution and licence

Based on [laravel/rust](https://github.com/laravel/rust), copyright Laravel Holdings Inc., released under the MIT licence. This project keeps the upstream history and [licence](LICENSE.md) and is released under the same MIT licence. The Vue conversion was made with AI assistance and reviewed by the maintainer.
