# CryptoExchange Matching Engine (MVP)

A high-performance, asynchronous cryptocurrency matching engine built with Ruby on Rails. Designed with a focus on high-concurrency safety, protection against Race Conditions, and real-time trading terminal updates.

## 🚀 Architectural Features & Tech Stack

* **Ruby 3.x / Rails 7.x / PostgreSQL** — Core backend stack.
* **Asynchronous Matching Engine (Sidekiq + Redis):** Heavy matching logic is decoupled from the HTTP request-response cycle and offloaded to background workers.
* **Race Condition Protection (Pessimistic Locking):** Utilizes PostgreSQL transactions combined with `FOR UPDATE` queries to lock orders and user wallets during execution. This guarantees 100% protection against Double-Spend attacks and negative balances under heavy concurrent loads.
* **Real-Time Data Streaming (ActionCable + WebSockets + Redis Pub/Sub):** The Orderbook (Bids/Asks) and Market History (Recent Trades) update instantly without requiring a page refresh (F5). It leverages backend partial rendering for lightning-fast HTML element replacements on the frontend.
* **Sleek Cyberpunk UI:** The trading terminal dashboard and authentication flows feature a clean, dark-themed interface inspired by modern exchanges like Binance.

---

## 🛠 Prerequisites

To run this project locally, ensure you have the following installed:
* Ruby (3.x version)
* PostgreSQL
* Redis (required for Sidekiq background jobs and ActionCable WebSockets)

---

## 💻 Quick Start & Installation

1. **Clone the repository and navigate to the project directory:**
   ```bash
   git clone <https://github.com/mikha589/crypto_exchange>
   cd crypto_exchange
