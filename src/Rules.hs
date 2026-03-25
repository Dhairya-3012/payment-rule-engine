module Rules where

import Types

-- ============================================================
-- Rules.hs
-- Each rule is a PURE FUNCTION: Transaction -> Transaction
--
-- Rules don't call APIs, don't read from DB, don't print
-- anything. They just take a transaction and return a new one.
--
-- This makes them:
--   ✅ Easy to test
--   ✅ Easy to compose
--   ✅ Predictable and reliable
-- ============================================================


-- ------------------------------------------------------------
-- Rule 1: High Amount → Prefer CARD
-- For transactions above ₹2000, cards are more reliable.
-- ------------------------------------------------------------
highAmountRule :: Rule
highAmountRule t
  | amount t > 2000 = t { preferredMethod = CARD
                        , reason = "High amount: CARD preferred" }
  | otherwise       = t { preferredMethod = UPI
                        , reason = "Normal amount: UPI preferred" }


-- ------------------------------------------------------------
-- Rule 2: International Transaction → Prefer CARD
-- UPI doesn't work internationally.
-- ------------------------------------------------------------
locationRule :: Rule
locationRule t
  | location t /= "India" = t { preferredMethod = CARD
                               , reason = reason t ++ " | International: CARD required" }
  | otherwise              = t


-- ------------------------------------------------------------
-- Rule 3: Retry Logic
-- If retries < 3, retry. Otherwise fail.
-- ------------------------------------------------------------
retryRule :: Rule
retryRule t
  | retries t < 3 = t { action = RETRY
                       , reason = reason t ++ " | Retrying (attempt " ++ show (retries t + 1) ++ ")" }
  | otherwise     = t { action = FAIL
                       , reason = reason t ++ " | Max retries reached. Failing." }


-- ------------------------------------------------------------
-- Rule 4: Fraud Detection
-- New user + very high amount = suspicious
-- ------------------------------------------------------------
fraudRule :: Rule
fraudRule t
  | amount t > 10000 && userType t == NewUser =
      t { flagged = True
        , action  = BLOCK
        , reason  = reason t ++ " | FRAUD ALERT: High amount from new user" }
  | otherwise = t


-- ------------------------------------------------------------
-- Rule 5: Premium User → Always UPI (fastest)
-- Business decision: premium users get the best experience
-- ------------------------------------------------------------
premiumUserRule :: Rule
premiumUserRule t
  | userType t == PremiumUser = t { preferredMethod = UPI
                                  , action = PROCESS
                                  , reason = reason t ++ " | Premium user: fast-tracked via UPI" }
  | otherwise                 = t


-- ------------------------------------------------------------
-- Rule 6: Wallet for small amounts (under ₹500)
-- Wallets are instant for micro-transactions
-- ------------------------------------------------------------
smallAmountRule :: Rule
smallAmountRule t
  | amount t < 500 = t { preferredMethod = WALLET
                        , reason = reason t ++ " | Small amount: WALLET used" }
  | otherwise      = t


-- ------------------------------------------------------------
-- Success Rate Based Routing
-- Picks the best method based on historical success rates.
-- This is a DATA-DRIVEN rule — the rates could come from config.
-- ------------------------------------------------------------
successRates :: [(PaymentMethod, Double)]
successRates =
  [ (UPI,    0.92)
  , (CARD,   0.78)
  , (WALLET, 0.85)
  ]

bestMethodBySuccessRate :: PaymentMethod
bestMethodBySuccessRate =
  fst $ foldr1 (\a b -> if snd a >= snd b then a else b) successRates

successRateRule :: Rule
successRateRule t
  | preferredMethod t == NONE =
      t { preferredMethod = bestMethodBySuccessRate
        , reason = reason t ++ " | Selected by success rate" }
  | otherwise = t
