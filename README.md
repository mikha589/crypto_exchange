# CryptoExchange Matching Engine

A professional, high-performance cryptocurrency matching engine built with Ruby on Rails. Designed with a focus on high-concurrency safety, robust financial data integrity, strict prevention of database deadlocks, and real-time trading terminal data streaming.

## 🛠 Tech Stack

* **Backend:** Ruby 3.4+ / Rails 8
* **Database:** PostgreSQL (Primary execution ledger), Redis (Sidekiq queues & ActionCable Pub/Sub)
* **Frontend:** Tailwind CSS / Importmaps / Hotwire (Turbo & Stimulus)
* **Background Processing:** Sidekiq / ActiveJob (asynchronous order execution lifecycle)
* **QA & Security:** StandardRB (Linter), Brakeman (Static Security Analysis), Bundler-Audit

---

## 🚀 Architecture Highlights (Middle-Level)

* **Asynchronous Order Matching (Sidekiq + Redis):** Heavy core business logic for order book evaluation and matching is decoupled from the synchronous HTTP request-response cycle and offloaded to highly scalable background workers.
* **Race Condition Protection (Pessimistic Locking):** Utilizes PostgreSQL-level transactions combined with explicit `FOR UPDATE` clauses to lock active orders and user wallets during the matching loop. This guarantees 100% protection against double-spend vulnerabilities under high concurrent trading volume.
* **Deterministic Resource Sorting (Deadlock Prevention):** To eliminate database deadlocks (`Deadlocks`) during simultaneous cross-matching trades, user wallets are loaded and locked in a strict, deterministic sequence sorted by their primary key (`id`).
* **Real-Time Data Streaming (ActionCable WebSockets):** The order book (Bids/Asks tables) and market history (Recent Trades) update instantly on the client UI without page reloads (F5). It leverages server-side partial rendering injected via a Redis Pub/Sub broadcast channel.
* **Data Integrity at the Database Level:** Financial balance precision is secured through PostgreSQL numeric data types. The system prevents negative balances using native `CHECK` constraints directly on the database layer.

---

## 📊 Core Trading Features

* **Orderbook Management:** Real-time visual allocation of market depth (Bids and Asks) sorted dynamically by price priority.
* **Instant Market Execution:** Immediate order state transitions from `pending` to `completed` with instantaneous dual-wallet balance mutation (e.g., deducting USD while crediting BTC).
* **Market History Tape:** A continuous real-time stream of global trade transactions showing price, quantity, and precise execution time.

---

## 🏁 Getting Started

### Prerequisites
Ensure you have the following components installed locally:
* Ruby 3.4.x
* PostgreSQL (v14+)
* Redis

### Installation & Setup

1. **Clone the repository:**
   ```bash
   git clone <https://github.com/mikha589/crypto_exchange>
   cd crypto_exchange
