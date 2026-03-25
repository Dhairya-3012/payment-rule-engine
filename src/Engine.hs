module Engine where

import Types
import Rules

-- ============================================================
-- Engine.hs
-- This is the HEART of the system.
--
-- The engine takes a list of rules and a transaction, and
-- runs them as a PIPELINE using function composition.
--
-- Key FP concept used here: foldl
--   foldl takes: a function, an initial value, and a list
--   It applies the function repeatedly, threading the result
--   through the list.
--
--   foldl (\acc rule -> rule acc) transaction rules
--   = rule1(transaction) |> rule2 |> rule3 |> ...
-- ============================================================


-- The default rule pipeline (order matters!)
-- Rules are applied LEFT to RIGHT
defaultRules :: [Rule]
defaultRules =
  [ fraudRule         -- check fraud FIRST (most critical)
  , premiumUserRule   -- fast-track premium users
  , locationRule      -- international routing
  , highAmountRule    -- amount-based routing
  , smallAmountRule   -- micro-transaction routing
  , successRateRule   -- fallback: use best success rate
  , retryRule         -- finally, decide action
  ]


-- ============================================================
-- processTransaction: runs a transaction through a rule pipeline
--
-- This is the core engine function.
-- It's a HIGHER ORDER FUNCTION — it takes functions (rules)
-- as arguments and applies them.
-- ============================================================
processTransaction :: [Rule] -> Transaction -> Transaction
processTransaction rules transaction =
  foldl (\acc rule -> rule acc) transaction rules


-- ============================================================
-- runEngine: convenience function using default rules
-- ============================================================
runEngine :: Transaction -> Transaction
runEngine = processTransaction defaultRules


-- ============================================================
-- simulate: human-readable result of running the engine
-- ============================================================
simulate :: Transaction -> String
simulate t =
  let result = runEngine t
      status = case action result of
                 BLOCK   -> "🚫 BLOCKED"
                 FAIL    -> "❌ FAILED"
                 RETRY   -> "🔄 RETRYING"
                 PROCESS -> "✅ PROCESSED"
  in unlines
       [ "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
       , "Transaction ID : " ++ txId result
       , "Amount         : ₹" ++ show (amount result)
       , "User Type      : " ++ show (userType result)
       , "Location       : " ++ location result
       , "Retries        : " ++ show (retries result)
       , "──────────────────────────────────"
       , "Decision       : " ++ status
       , "Method         : " ++ show (preferredMethod result)
       , "Flagged        : " ++ show (flagged result)
       , "Reason         : " ++ reason result
       , "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
       ]


-- ============================================================
-- You can also compose rules manually using (.) — Haskell's
-- function composition operator.
--
-- Example:
--   customPipeline = fraudRule . highAmountRule . retryRule
--   result = customPipeline someTransaction
--
-- This reads: apply retryRule, then highAmountRule, then fraudRule
-- (composition applies RIGHT to LEFT in Haskell)
-- ============================================================
customPipeline :: Rule
customPipeline = fraudRule . highAmountRule . retryRule
