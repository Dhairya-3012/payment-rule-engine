# 💳 Payment Rule Engine

A functional payment routing and fraud detection engine built in **Haskell**, using pure functions, immutable data structures, and composable rule pipelines.

> "Complex payment logic expressed as composable functions — inspired by functional-first systems like Juspay."

---

## 🧠 What Problem Does This Solve?

Every payment transaction needs instant, reliable decisions:

- **Which payment method to use?** (UPI / Card / Wallet)
- **What to do if it fails?** (Retry or give up?)
- **Is this transaction suspicious?** (Flag or block?)

This engine models those decisions as a **pure functional pipeline** — no side effects, no mutations, fully testable.

---

## ⚡ Why Functional Programming?

| FP Property     | Benefit for Payment Logic                     |
|-----------------|-----------------------------------------------|
| Pure functions  | Same input → same output. Fully predictable.  |
| Immutability    | No accidental state mutations in rules        |
| Composition     | Build complex logic from small, simple rules  |
| Higher-order fn | Rules are first-class — plug in / plug out    |
| Easy testing    | No mocking needed — just call the function    |

---

## 🏗️ Architecture

```
Transaction Input
       │
       ▼
┌──────────────────────────────────────┐
│           Rule Pipeline              │
│                                      │
│  fraudRule → premiumUserRule         │
│      → locationRule → highAmountRule │
│      → smallAmountRule               │
│      → successRateRule → retryRule   │
└──────────────────────────────────────┘
       │
       ▼
Decision Output (method + action + reason)
```

Each rule is a function: `Transaction -> Transaction`

The pipeline is just: `foldl (\acc rule -> rule acc) transaction rules`

---

## 📂 Project Structure

```
payment-rule-engine/
├── src/
│   ├── Types.hs    — Data models (Transaction, Action, PaymentMethod)
│   ├── Rules.hs    — All business rules (pure functions)
│   ├── Engine.hs   — Rule pipeline and simulation
│   └── Main.hs     — Entry point, runs all scenarios
├── test/
│   ├── Tests.hs    — Unit tests for every rule
│   └── TestMain.hs — Test runner
├── payment-rule-engine.cabal
└── README.md
```

---

## 🔧 Core Concepts in Code

### 1. Pure Functions (Rules)
```haskell
highAmountRule :: Transaction -> Transaction
highAmountRule t
  | amount t > 2000 = t { preferredMethod = CARD }
  | otherwise       = t { preferredMethod = UPI  }
```

### 2. Immutability
```haskell
-- We never modify `t`. We return a NEW record with updated fields.
t { preferredMethod = CARD, reason = "High amount" }
```

### 3. Rule Pipeline (Higher Order Function)
```haskell
processTransaction :: [Rule] -> Transaction -> Transaction
processTransaction rules transaction =
  foldl (\acc rule -> rule acc) transaction rules
```

### 4. Function Composition
```haskell
customPipeline :: Rule
customPipeline = fraudRule . highAmountRule . retryRule
```

---

## 📊 Sample Input / Output

**Input:**
```
Amount: ₹15,000 | User: New | Location: India | Retries: 0
```

**Output:**
```
Decision : 🚫 BLOCKED
Method   : NONE
Flagged  : True
Reason   : FRAUD ALERT: High amount from new user
```

---

**Input:**
```
Amount: ₹5,000 | User: Regular | Location: India | Retries: 1
```

**Output:**
```
Decision : 🔄 RETRYING
Method   : CARD
Reason   : High amount: CARD preferred | Retrying (attempt 2)
```

---

## 🚀 How to Run

### Prerequisites
Install [GHCup](https://www.haskell.org/ghcup/) — the Haskell toolchain manager.

```bash
# Install GHCup (paste this in terminal)
curl --proto '=https' --tlsv1.2 -sSf https://get-ghcup.haskell.org | sh

# This installs: GHC (compiler) + Cabal (build tool)
```

### Run the simulation
```bash
git clone https://github.com/yourusername/payment-rule-engine
cd payment-rule-engine
cabal run
```

### Run the tests
```bash
cabal test
```

---

## 🧪 Test Coverage

| Rule                     | Test                                  |
|--------------------------|---------------------------------------|
| `highAmountRule`         | ₹5000 → CARD, ₹500 → UPI             |
| `smallAmountRule`        | ₹200 → WALLET                        |
| `retryRule`              | retries < 3 → RETRY, = 3 → FAIL      |
| `fraudRule`              | NewUser + ₹15000 → BLOCKED            |
| `locationRule`           | USA → CARD                            |
| `premiumUserRule`        | PremiumUser → UPI + PROCESS           |
| Full pipeline (fraud)    | End-to-end BLOCK scenario             |
| Full pipeline (normal)   | End-to-end RETRY scenario             |

---

## 🔮 Potential Extensions

- Load rules from a JSON config (dynamic rule engine)
- Add probability-based routing using historical data
- Expose as a REST API using [Servant](https://haskell-servant.github.io/)
- Add monad-based error handling (`Either` / `Maybe`)

---

## 👤 Author

Built as a demonstration of functional programming applied to real-world payment infrastructure — the domain Juspay operates in.
