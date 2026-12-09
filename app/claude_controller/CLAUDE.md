# claude_controller — working instructions

## Read the instruction literally

Build what was asked for and stop. Do not round a request up to a complete,
production-shaped implementation. "Set up the foundation" means the foundation, not
the foundation plus a kill switch plus a cost table plus an exception hierarchy.
When something adjacent looks missing, say so in one line and leave it out.

## Do not wrap things in error handling here

This package is read and driven by a person who needs to see what the API actually
did. Error handling hides that. Specifically:

Let SDK exceptions propagate. `anthropic.AuthenticationError` already carries the
status code, the response body and the request id. Catching it and raising a
project exception with hand-written prose throws all three away, and that is how a
dead key once got diagnosed as the wrong kind of key.

Do not translate or re-label an exception. A traceback that names the real class
and the real message is the useful output.

Do not raise on a condition the caller can read off the response. A refusal and a
`max_tokens` stop are fields on the message, so return the message and let the
caller look at `stop_reason`.

Parse lazily. A parse that happens when the value is asked for keeps the raw text
reachable when it fails.

Both rules are about this package. They are not general project style.
