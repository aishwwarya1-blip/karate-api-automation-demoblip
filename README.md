# Karate API Automation Framework

An API test automation project built with [Karate](https://github.com/karatelabs/karate), Java 17, JUnit 5 and Maven.
It tests the free public [JSONPlaceholder](https://jsonplaceholder.typicode.com) REST API, so there are no keys, accounts or setup beyond Java and Maven.

I built it to show how I structure Karate suites for real projects: readable scenarios, reusable pieces, test data kept separate from tests, and a pipeline that runs everything on every push.

## What is covered

| Area | What the tests do |
|---|---|
| CRUD | GET, POST, PUT, PATCH and DELETE on `/posts`, with status code and response body assertions |
| Negative case | Requesting a post that does not exist returns 404 |
| Schema validation | Fuzzy matching (`#number`, `#string`, `#regex`), `match each` on lists, and a full nested schema for `/users` |
| Query params | Filtering posts by `userId` and comments by `postId` |
| Data-driven tests | `Scenario Outline` fed from `data/users.json`; request payload read from `data/new-post.json` |
| Reusable steps | `helpers/create-post.feature` is called from other features with `call read(...)` and returns the new post id |
| Chained calls | A flow that creates data through the helper, then queries related resources |
| Performance check | Response time assertion on a smoke scenario |
| Environments | `karate-config.js` selects the base URL with `-Dkarate.env=<name>` |
| Tags | `@smoke` for a fast subset; `@ignore` hides helper features from the runner |
| Parallel execution | JUnit 5 runner executes features on 5 threads |
| CI | GitHub Actions runs the suite on every push and pull request and uploads the Karate report |

## Project structure

```
pom.xml                                   Maven build (Karate 1.4.1, JUnit 5)
src/test/java/
  karate-config.js                        environment and timeout configuration
  api/
    ApiTest.java                          parallel JUnit 5 runner
    posts.feature                         CRUD, schema, filtering, 404
    users.feature                         nested schema + data-driven outline
    comments.feature                      reusable helper + chained calls
    helpers/create-post.feature           reusable "create a post" step
    data/new-post.json                    request payload
    data/users.json                       data for the scenario outline
.github/workflows/karate.yml              CI pipeline
```

## How to run

Prerequisites: Java 17 or newer and Maven 3.8+.

```bash
# run everything, in parallel
mvn test

# run only the smoke scenarios
mvn test -Dkarate.options="--tags @smoke"

# run one feature
mvn test -Dkarate.options="classpath:api/posts.feature"

# use another environment block from karate-config.js
mvn test -Dkarate.env=qa
```

After a run, open `target/karate-reports/karate-summary.html` for the HTML report.

## How it is designed

- **Readable scenarios.** Each scenario follows Given / When / Then and tests one behavior.
- **Data stays out of the tests.** Payloads and example rows live in JSON files, so adding a case means adding data, not code.
- **One place for environment settings.** Base URLs and timeouts are set once in `karate-config.js`.
- **Reusable helpers.** Repeated setup steps are written once and called, which keeps features short.
- **Fast feedback.** Tags let you run a smoke subset locally, while CI runs the full suite in parallel.

## Extending it

- Add auth: put a token in `karate-config.js` and set a header in each Background with `* header Authorization = 'Bearer ' + token`.
- Add a new environment: add another `if (env == '...')` block in `karate-config.js` and run with `-Dkarate.env=...`.
- Add test cases: add rows to `data/users.json`, or copy a scenario in `posts.feature`.
- Contract-style checks: tighten the schema objects at the top of each feature.

## Note

JSONPlaceholder is a fake API: it accepts POST, PUT, PATCH and DELETE and returns realistic responses, but it does not save changes. That is why the tests check the responses instead of re-reading the data.
