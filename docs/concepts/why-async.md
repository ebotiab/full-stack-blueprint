# Why the project uses async

You open the starter app to read the latest messages. The server asks the database for them.
While the database looks them up, someone else asks whether the app is online. The same server
can answer that quick question, then send you the messages when they arrive. This is what
**async**, short for *asynchronous*, makes possible. One request can pause and let another
take a turn.

## Why use async all the way to the database?

FastAPI handles requests from your browser. If it has to stop and wait for a database tool to
finish, even the quick question can get stuck behind yours. That's why the template uses
asyncpg to talk to PostgreSQL, its optional database. With asyncpg, FastAPI can take another
request during the lookup.

In Python, `async` tells you that a piece of code can pause. `await` shows you where. The
optional AI assistant also uses `await` while the model prepares an answer.

## What about calculations?

If you enable password sign-in, the app checks a new password's length directly. That takes
an instant. Verifying a password uses a deliberately slow calculation to make guessing harder.
It takes just as much work in async code, so the app runs it separately and keeps answering
requests.

For more examples, see [FastAPI's guide to concurrency and async](https://fastapi.tiangolo.com/async/).
