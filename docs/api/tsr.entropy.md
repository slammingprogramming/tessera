# tsr.entropy

Package: `core`

Unpredictable bytes for salts, secrets, identifiers and nonces. Use this instead of math.random for anything an attacker
should not be able to guess, and never reseed math.random from library code (it would make every other user of the generator
predictable too).

HONEST LIMITS: ComputerCraft has no real random source. When the `crypto` package is installed its pool (with a seed file that
survives reboots) is used; otherwise a SHA-256 pool that mixes the millisecond clock, CPU clock, object addresses, the computer's
id and the world time. That keeps other players from guessing values, but it is not military grade.

## `M.add(...)`

Mix more entropy into the pool (event timings, typed text, a peer's nonce).

## `M.bytes(n)`

n random bytes as a binary string.

## `M.hex(n)`

2*n lower-case hexadecimal characters.

## `M.int(max)`

An integer from 1 to `max` (max up to 2^24; the bias is negligible).
