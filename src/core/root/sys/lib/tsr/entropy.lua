-- SPDX-License-Identifier: AGPL-3.0-or-later
-- Unpredictable bytes for salts, secrets, identifiers and nonces. Use this instead of math.random for anything an attacker
-- should not be able to guess, and never reseed math.random from library code (it would make every other user of the generator
-- predictable too).
--
-- HONEST LIMITS: ComputerCraft has no real random source. When the `crypto` package is installed its pool (with a seed file that
-- survives reboots) is used; otherwise a SHA-256 pool that mixes the millisecond clock, CPU clock, object addresses, the computer's
-- id and the world time. That keeps other players from guessing values, but it is not military grade.
local hash = require("tsr.hash")

local M = {}

local pool
local counter = 0
local rand            -- tsr.crypto.rand when available; false when it is not
local function now() return os.epoch and os.epoch("utc") or 0 end

local function observe()
  return table.concat({
    tostring(now()), tostring(os.clock()), tostring(os.getComputerID()), tostring(os.time()), tostring(os.day and os.day() or 0),
    tostring({}), tostring(print), tostring(coroutine.running()),
  }, "|")
end

local function crypto()
  if rand == nil then
    local ok, mod = pcall(require, "tsr.crypto.rand")
    rand = (ok and type(mod) == "table" and mod.bytes) and mod or false
  end
  return rand
end

--- Mix more entropy into the pool (event timings, typed text, a peer's nonce).
function M.add(...)
  pool = pool or hash.sha256("tessera-entropy|" .. observe())
  local parts = { pool, observe() }
  for i = 1, select("#", ...) do parts[#parts + 1] = tostring((select(i, ...))) end
  pool = hash.sha256(table.concat(parts, "|"))
  local r = crypto()
  if r and r.addEntropy then r.addEntropy(...) end
end

--- n random bytes as a binary string.
function M.bytes(n)
  local r = crypto()
  if r then return r.bytes(n) end
  pool = pool or hash.sha256("tessera-entropy|" .. observe())
  local out, have = {}, 0
  while have < n do
    counter = counter + 1
    pool = hash.sha256(pool .. "|" .. counter .. "|" .. observe())
    local block = hash.fromHex(hash.sha256("out|" .. pool))
    out[#out + 1] = block
    have = have + #block
  end
  return table.concat(out):sub(1, n)
end

--- 2*n lower-case hexadecimal characters.
function M.hex(n) return hash.toHex(M.bytes(n)) end

--- An integer from 1 to `max` (max up to 2^24; the bias is negligible).
function M.int(max)
  local b = M.bytes(4)
  local v = b:byte(1) * 16777216 + b:byte(2) * 65536 + b:byte(3) * 256 + b:byte(4)
  return v % max + 1
end

return M
