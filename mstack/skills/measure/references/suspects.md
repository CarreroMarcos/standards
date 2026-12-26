# measure — ballpark exception and usual suspects

**Ballpark exception** (step 3): one run may size an effect, still with
errors counted and work proven — but a ballpark never chooses between
options.

**Usual suspects** (step 5): count errors — failures and non-success
responses skew differently from successes (rejections run fast; timeouts
and retries are slow). Prove the timed region did the work: the request
landed on the server, the rows hit storage, the bytes came back, the code
consumed the result.
