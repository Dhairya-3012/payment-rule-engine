module Types where

-- ============================================================
-- Types.hs
-- Defines all the core data types for the payment rule engine.
-- In FP, we model the WORLD first, then write logic on top.
-- ============================================================


-- The payment methods we support
data PaymentMethod
  = UPI
  | CARD
  | WALLET
  | NONE
  deriving (Show, Eq)


-- The action the engine decides to take
data Action
  = PROCESS   -- go ahead and pay
  | RETRY     -- try again
  | FAIL      -- give up
  | BLOCK     -- fraud detected, block it
  deriving (Show, Eq)


-- User type affects fraud rules
data UserType
  = NewUser
  | RegularUser
  | PremiumUser
  deriving (Show, Eq)


-- ============================================================
-- Transaction: the INPUT to our rule engine
-- This is IMMUTABLE — rules return a NEW transaction, never
-- modify this one directly.
-- ============================================================
data Transaction = Transaction
  { txId            :: String         -- unique transaction ID
  , amount          :: Double         -- transaction amount in INR
  , userType        :: UserType       -- type of user
  , location        :: String         -- country of transaction
  , retries         :: Int            -- how many times retried
  , preferredMethod :: PaymentMethod  -- method selected so far
  , action          :: Action         -- current decision
  , flagged         :: Bool           -- fraud flag
  , reason          :: String         -- human-readable reason
  } deriving (Show, Eq)


-- ============================================================
-- A Rule is just a function: Transaction -> Transaction
-- This is the KEY abstraction. Every business rule is a pure
-- function. No DB calls. No side effects. Just logic.
-- ============================================================
type Rule = Transaction -> Transaction


-- ============================================================
-- A default/empty transaction (useful for testing)
-- ============================================================
defaultTransaction :: Transaction
defaultTransaction = Transaction
  { txId            = "TXN000"
  , amount          = 0.0
  , userType        = RegularUser
  , location        = "India"
  , retries         = 0
  , preferredMethod = NONE
  , action          = PROCESS
  , flagged         = False
  , reason          = "No rules applied yet"
  }
