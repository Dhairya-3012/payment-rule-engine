module Tests where

import Types
import Rules
import Engine

-- ============================================================
-- Tests.hs
-- Pure functions are EASY to test — no mocking needed.
-- Every test is just: function(input) == expected output
-- ============================================================


-- ============================================================
-- Test Helpers
-- ============================================================

-- Runs a single test and prints PASS / FAIL
runTest :: String -> Bool -> IO ()
runTest name result =
  putStrLn $ (if result then "✅ PASS" else "❌ FAIL") ++ " — " ++ name


-- A base transaction to build test cases from
baseTx :: Transaction
baseTx = defaultTransaction { txId = "TEST" }


-- ============================================================
-- Individual Rule Tests
-- ============================================================

-- High amount should select CARD
test_highAmountSelectsCard :: Bool
test_highAmountSelectsCard =
  let tx     = baseTx { amount = 5000.0 }
      result = highAmountRule tx
  in preferredMethod result == CARD

-- Low amount should select UPI
test_lowAmountSelectsUPI :: Bool
test_lowAmountSelectsUPI =
  let tx     = baseTx { amount = 500.0 }
      result = highAmountRule tx
  in preferredMethod result == UPI

-- Small amount should use WALLET
test_smallAmountSelectsWallet :: Bool
test_smallAmountSelectsWallet =
  let tx     = baseTx { amount = 200.0 }
      result = smallAmountRule tx
  in preferredMethod result == WALLET

-- Retry should be set when retries < 3
test_retryWhenUnderLimit :: Bool
test_retryWhenUnderLimit =
  let tx     = baseTx { retries = 1 }
      result = retryRule tx
  in action result == RETRY

-- Should FAIL when retries == 3
test_failWhenMaxRetries :: Bool
test_failWhenMaxRetries =
  let tx     = baseTx { retries = 3 }
      result = retryRule tx
  in action result == FAIL

-- Fraud: new user + high amount should be blocked
test_fraudDetection :: Bool
test_fraudDetection =
  let tx     = baseTx { amount = 15000.0, userType = NewUser }
      result = fraudRule tx
  in flagged result == True && action result == BLOCK

-- No fraud: regular user + high amount is fine
test_noFraudForRegularUser :: Bool
test_noFraudForRegularUser =
  let tx     = baseTx { amount = 15000.0, userType = RegularUser }
      result = fraudRule tx
  in flagged result == False

-- International should switch to CARD
test_internationalUsesCard :: Bool
test_internationalUsesCard =
  let tx     = baseTx { location = "USA" }
      result = locationRule tx
  in preferredMethod result == CARD

-- Premium users get fast-tracked via UPI
test_premiumFastTracked :: Bool
test_premiumFastTracked =
  let tx     = baseTx { userType = PremiumUser }
      result = premiumUserRule tx
  in preferredMethod result == UPI && action result == PROCESS


-- ============================================================
-- Full Pipeline Tests (end-to-end)
-- ============================================================

-- Fraud transaction should always be BLOCKED at the end
test_pipelineBlocksFraud :: Bool
test_pipelineBlocksFraud =
  let tx     = baseTx { amount = 20000.0, userType = NewUser }
      result = runEngine tx
  in action result == BLOCK

-- Normal transaction should be RETRIED (retries = 0, so RETRY)
test_pipelineNormalTransaction :: Bool
test_pipelineNormalTransaction =
  let tx     = baseTx { amount = 1000.0, userType = RegularUser, retries = 0 }
      result = runEngine tx
  in action result == RETRY


-- ============================================================
-- Run all tests
-- ============================================================
runAllTests :: IO ()
runAllTests = do
  putStrLn ""
  putStrLn "╔══════════════════════════════╗"
  putStrLn "║      RUNNING TEST SUITE      ║"
  putStrLn "╚══════════════════════════════╝"
  putStrLn ""
  putStrLn "── Rule Tests ──"
  runTest "High amount selects CARD"         test_highAmountSelectsCard
  runTest "Low amount selects UPI"           test_lowAmountSelectsUPI
  runTest "Small amount selects WALLET"      test_smallAmountSelectsWallet
  runTest "Retry when under limit"           test_retryWhenUnderLimit
  runTest "Fail when max retries"            test_failWhenMaxRetries
  runTest "Fraud detection (new+high)"       test_fraudDetection
  runTest "No fraud for regular user"        test_noFraudForRegularUser
  runTest "International uses CARD"          test_internationalUsesCard
  runTest "Premium user fast-tracked"        test_premiumFastTracked
  putStrLn ""
  putStrLn "── Pipeline Tests ──"
  runTest "Pipeline blocks fraud"            test_pipelineBlocksFraud
  runTest "Pipeline processes normal tx"     test_pipelineNormalTransaction
  putStrLn ""
  putStrLn "Done."
