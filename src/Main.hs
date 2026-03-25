module Main where

import Types
import Engine

-- ============================================================
-- Main.hs
-- Runs all simulation scenarios and prints results.
-- This is your "demo" — what you'd show in an interview.
-- ============================================================

main :: IO ()
main = do
  putStrLn ""
  putStrLn "╔══════════════════════════════════════╗"
  putStrLn "║   PAYMENT RULE ENGINE — SIMULATION   ║"
  putStrLn "╚══════════════════════════════════════╝"
  putStrLn ""

  -- Scenario 1: Normal UPI transaction
  putStrLn "📌 Scenario 1: Regular user, small amount"
  putStr $ simulate scenario1

  -- Scenario 2: High amount — should pick CARD
  putStrLn "📌 Scenario 2: High amount transaction"
  putStr $ simulate scenario2

  -- Scenario 3: Fraud detection
  putStrLn "📌 Scenario 3: New user with very high amount (fraud)"
  putStr $ simulate scenario3

  -- Scenario 4: International transaction
  putStrLn "📌 Scenario 4: International transaction"
  putStr $ simulate scenario4

  -- Scenario 5: Max retries reached
  putStrLn "📌 Scenario 5: Transaction that has already retried 3 times"
  putStr $ simulate scenario5

  -- Scenario 6: Premium user
  putStrLn "📌 Scenario 6: Premium user transaction"
  putStr $ simulate scenario6

  putStrLn "✅ Simulation complete."


-- ============================================================
-- Test Transactions (sample inputs)
-- ============================================================

-- Regular user, ₹300, India
scenario1 :: Transaction
scenario1 = defaultTransaction
  { txId      = "TXN001"
  , amount    = 300.0
  , userType  = RegularUser
  , location  = "India"
  , retries   = 0
  }

-- Regular user, ₹5000, India
scenario2 :: Transaction
scenario2 = defaultTransaction
  { txId      = "TXN002"
  , amount    = 5000.0
  , userType  = RegularUser
  , location  = "India"
  , retries   = 1
  }

-- New user, ₹15000 — should be blocked as fraud
scenario3 :: Transaction
scenario3 = defaultTransaction
  { txId      = "TXN003"
  , amount    = 15000.0
  , userType  = NewUser
  , location  = "India"
  , retries   = 0
  }

-- Regular user, international
scenario4 :: Transaction
scenario4 = defaultTransaction
  { txId      = "TXN004"
  , amount    = 2500.0
  , userType  = RegularUser
  , location  = "USA"
  , retries   = 0
  }

-- Already failed 3 times — should FAIL
scenario5 :: Transaction
scenario5 = defaultTransaction
  { txId      = "TXN005"
  , amount    = 1000.0
  , userType  = RegularUser
  , location  = "India"
  , retries   = 3
  }

-- Premium user — fast-tracked
scenario6 :: Transaction
scenario6 = defaultTransaction
  { txId      = "TXN006"
  , amount    = 8000.0
  , userType  = PremiumUser
  , location  = "India"
  , retries   = 0
  }
