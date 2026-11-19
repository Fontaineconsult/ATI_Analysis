# Performance tweaks: plan and rollback

Branch: `performance-tweaks`, cut from `master` at `efe26d8`.
Rollback target for every change below: `efe26d8`.

These are three small fixes made ahead of a larger rebuild. They target the
`ERR_HTTP2_PROTOCOL_ERROR` resets and the partial dashboard loads seen on
DPRC-SERVER in November 2026. None of them changes the graph, the API contract or
the IIS configuration.

Each change goes in its own commit so it can be reverted alone.

## Change 1: one Neo4j driver per worker

**Problem.** `create_app()` registered a `before_request` hook that called
`db.set_connection()` whenever `hasattr(db, 'connection')` was false. neomodel 6.1
has no `connection` attribute, so the test was false on every request. Each request
built a new Neo4j driver with its own connection pool, ran a version query, and
dropped the old driver without closing it. The neo4j 6 driver does not close
itself when it is dropped. Its sockets stayed open on both machines until Python's
garbage collector freed them.

**Change.** `app/__init__.py` no longer has the hook or the `db` import.
`create_app()` still sets `get_config().database_url` and `database_name`. neomodel
opens one driver from those values on the first query (its `ensure_connection`
decorator covers `cypher_query` and `begin`) and reuses the driver for the life of
the worker. The standalone scripts already connect this way through
`graph_schema.set_connection()`, whose docstring now says so.

**Side effect in tests.** With `NEO4J_TEST_DATABASE_URL` set, the old hook
reconnected each request to the live `DATABASE_URL` from `app.config`. Without the
hook, `flask_client` requests stay on the test database.

**What could go wrong.** If `DATABASE_URL` is empty when the first query runs,
neomodel raises on that query and every data-api request returns 500. The app
already refuses to start in production without `DATABASE_URL`, so this needs a
broken web.config.

## Change 2: the dashboard survives one failed request

**Problem.** `DataContext.loadData()` sent its dashboard requests through
`Promise.all`: one per dashboard working group, plus indicators, trends and
implementations. One reset stream failed the whole load, and the dashboard showed
nothing.

**Change.**
- `loadData()` and `refreshImplementations()` use `Promise.allSettled` through a
  shared `settleRequests` helper.
- A full load (campus or year change) sets a failed key to its starting value
  (`null`, `{}` or `undefined`). The page never shows one campus's data next to
  another's.
- A refresh of the same campus and year keeps the last good value of a failed key.
- One toast names every failed request. `error` holds the same text, and a clean
  load clears it.
- `setupAxios.js` sends a GET once more, after 400 ms, when the GET failed with no
  HTTP response (a reset stream or a dropped connection). Writes, cancelled
  requests and requests that got any HTTP status are not retried. A request is
  retried at most once.

**Tests.** `context/DataContext.test.js` covers a partial load, a clean load and a
failed refresh. `setupAxios.test.js` covers which failures qualify for the retry.

**What could go wrong.** If the server is down, every GET fails twice, the second
time 400 ms after the first. The extra load is one request per failed GET. A
component that assumed its working-group value is never `null` after loading
would now see `null` when that request fails. Every consumer found in the search
already checks for a missing value (`AtiExplorer`, `AtiOverview`,
`ReportOverviewMasterContainer`, `SuccessIndicatorReportTables`,
`PlansAccomplishmentsManager`, `reportFilters`).

## Change 3: no source maps in production builds

**Problem.** The production build wrote a 9 MB `main.*.js.map` beside the 1.9 MB
bundle. The deploy copied both to the server, where Python served them like any
other file.

**Change.** `app/frontend/src/.env.production` sets `GENERATE_SOURCEMAP=false`.
create-react-app reads that file for `npm run build`, so the deploy script needs no
change.

**What could go wrong.** Production stack traces in the browser console show
minified names. Local `npm start` still has source maps.

## Verify before deploying

1. `pytest` from the project root with `.venv314`. Compare against the failures
   already on `master`.
2. `CI=true npm test` from `app/frontend/src`. The `WorkingGroupPlan` and
   `CampusPlanContainer` suites were failing before this branch.
3. `npm run build`, then check that `build/` contains no `.map` file.
4. Run Flask locally, open the dashboard, and confirm it loads for two campuses.

## Deploy

1. On DPRC-SERVER, record the Neo4j connection count as a baseline:
   `netstat -an | find ":7687" | find /c "ESTABLISHED"`.
2. Run `deployment\deploy_to_dprc_server.cmd`. The robocopy replaces `.py` files,
   so wfastcgi restarts its workers during the copy. Deploy outside working hours.
3. Delete the source maps left from earlier deploys. robocopy copies files but
   never deletes them:
   `del \\DPRC-SERVER\ati\app\frontend\src\build\static\js\*.map`
   and the same for `static\css\*.map`.

## Check after deploying

- After an hour of normal use, run the `netstat` count again. It should stay near
  the number of FastCGI worker processes times a few connections, and it should
  not climb with traffic.
- Load the dashboard for each campus with the browser's network tab open. Look for
  `ERR_HTTP2_PROTOCOL_ERROR` rows and for the "Some dashboard data did not load"
  toast.
- Read the newest file in `C:\Windows\System32\LogFiles\HTTPERR\` for resets logged
  after the deploy.
- Read `C:\www\ati\wfastcgi.log` for tracebacks that mention `neomodel` or
  `ServiceUnavailable`.

## Rollback

Each change is one commit on `performance-tweaks`. Revert only the change that
failed, rebuild if the frontend changed, and redeploy.

| Symptom | Revert | Then |
|---|---|---|
| Every data-api call returns 500, or `wfastcgi.log` shows neomodel connection errors | Change 1 | Redeploy. Frontend rebuild not needed |
| Dashboard shows wrong or mixed data, a page crashes on a `null` working group, or GETs repeat in the network tab | Change 2 | Rebuild and redeploy |
| Need readable production stack traces | Change 3 | Rebuild and redeploy |

**Revert one change:**
```
git revert <commit of the change>
deployment\deploy_to_dprc_server.cmd
```

**Revert everything:** check out the last good state and deploy it.
```
git checkout efe26d8
deployment\deploy_to_dprc_server.cmd
git checkout performance-tweaks
```

**Fastest fix for change 1, with no build.** Copy the old file straight to the
server. wfastcgi restarts its workers when it sees the `.py` change.
```
git show efe26d8:app/__init__.py > %TEMP%\__init__.py
copy %TEMP%\__init__.py \\DPRC-SERVER\ati\app\__init__.py
```

The web.config, the IIS settings and the graph are not touched by any change
here, so no rollback step involves them.
