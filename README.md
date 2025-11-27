# 🕵️‍♂️ Blind Pricing Contest

**Encrypted Bidding Platform powered by Zama FHEVM**

Blind Pricing Contest is a fully homomorphic encrypted (FHE) marketplace experiment built on **Zama's FHEVM**, where sellers submit **encrypted price bids**. The smart contract evaluates all offers **without decrypting them**, automatically selecting the **lowest encrypted bid**. The identity of the winner and all bid values remain hidden — only encrypted handles are stored on-chain.

---

## 🚀 Overview

This project demonstrates **privacy-preserving competitive pricing**. Each participant submits a sealed (FHE-encrypted) bid, and the contest logic compares those values homomorphically. Once enough participants have joined, the contract can be closed by the owner, automatically computing and storing the **best encrypted bid**.

The decrypted result can be revealed locally via the **Zama Relayer SDK** — ensuring that **only authorized users** can view decrypted data.

---

## 🧠 Model of Operation

### 1️⃣ Contest Setup

The contract owner creates a contest with a chosen `contestId` and `minParticipants`. Each contest requires at least a specified number of participants before it can be closed.

### 2️⃣ Encrypted Bids Submission

Participants encrypt their bid amounts in the browser using the **Relayer SDK**. The ciphertext and proof are submitted on-chain. The contract stores only the encrypted bid handle, never the clear price.

```text
User Bid (clear) → Relayer SDK → Encrypted (ciphertext + proof) → Smart Contract
```

### 3️⃣ Homomorphic Evaluation

When enough participants have submitted bids, the owner finalizes the contest via `closeContest()`. The contract uses FHE comparison operations to determine the **lowest encrypted value** — the best bid — entirely within the encrypted domain.

```text
Encrypted bids → FHE.lt() → FHE.select() → Encrypted minimum (best bid)
```

### 4️⃣ Local Decryption (Off-chain)

Authorized users (e.g. contest owner or bidder) can use **userDecrypt()** through the Relayer SDK to decrypt their bid or the best bid result **off-chain**. Decryption proofs are handled locally and **never published** to the blockchain.

---

## 🧩 Interface Guide

The frontend is divided into clear, modular sections to separate roles and actions:

### 🧑‍💼 1. Connection Panel

Displays connection state, network (Sepolia), and wallet address. Once connected, the app initializes the Zama Relayer SDK to handle encryption and decryption requests.

### ⚙️ 2. Contest Setup (Owner Only)

* **Contest ID** and **Min Participants** fields allow the contract owner to create or overwrite contests.
* **Buttons:**

  * `Create / overwrite contest` — Deploys or updates a contest.
  * `Close & pick best bid` — Finalizes the contest using FHE logic.
* **Status tags** dynamically show whether a contest exists, is open, or has been closed.

### 💰 3. Submit Encrypted Bid (Seller View)

* Users enter their **bid amount** and **contest ID**.
* The bid is encrypted locally in the browser.
* The transaction submits ciphertext and proof to the blockchain.
* The interface shows:

  * **Encrypted handle** (on-chain reference)
  * **Local decryption option** for user verification

### 🏆 4. Best Bid (Encrypted Selection)

* Displays the **best encrypted bid handle** after contest closure.
* Provides an optional **Decrypt best bid (owner)** button for local inspection.
* Includes HTTPS checks for Relayer SDK compatibility (userDecrypt only works securely over HTTPS).

### 🧾 5. Contest Snapshot

A minimal view that shows contest metadata without exposing any bid values:

* Contest existence
* Participant count
* Contest status (open/closed)
* Best bid chosen or pending

---

## ⚙️ Project Structure

```bash
📁 blind-pricing-contest/
├── index.html              # Complete frontend interface (single page)
├── contracts/
│   └── BlindPricingContest.sol  # Smart contract using Zama FHE library
├── README.md               # Documentation (this file)
└── assets/                 # (optional) icons, screenshots, or brand visuals
```

### Technologies Used

* **Solidity 0.8.24** + Zama’s FHEVM libraries (`@fhevm/solidity`)
* **Ethers.js v6** for blockchain interaction
* **Relayer SDK v0.3.0-5** for encryption/decryption
* **Vanilla HTML/CSS/JS** frontend
* **Ethereum Sepolia Testnet** deployment

---

## 🧮 Example Workflow

| Step | Action                          | Who    | On-chain?     |
| ---- | ------------------------------- | ------ | ------------- |
| 1    | Create contest                  | Owner  | ✅             |
| 2    | Submit encrypted bid            | Seller | ✅             |
| 3    | Close contest (select best bid) | Owner  | ✅             |
| 4    | Decrypt best bid (optional)     | Owner  | ❌ (off-chain) |
| 5    | Decrypt own bid (optional)      | Seller | ❌ (off-chain) |

---

## 🔐 Zama FHEVM Advantages

* **End-to-end privacy:** Data is encrypted client-side and processed homomorphically.
* **Provable fairness:** The lowest bid is computed on encrypted data — no one can manipulate the outcome.
* **Selective transparency:** Only authorized users can decrypt via `userDecrypt()`.

---

## 🧑‍💻 How to Run Locally

1. Clone this repository:

   ```bash
   git clone https://github.com/<yourname>/blind-pricing-contest.git
   cd blind-pricing-contest
   ```
2. Serve the `index.html` file over HTTPS (e.g. via `vite`, `live-server`, or `python3 -m http.server 3443`).
3. Connect your MetaMask wallet to **Sepolia Testnet**.
4. The contract is already deployed at:

   ```
   0x0431437A06fE7FE7eB4Df5CE5d00906765F24CfF
   ```
5. Enjoy encrypted, privacy-preserving bidding!

---

## 🏁 Inspiration

This project draws inspiration from past **Zama FHEVM Hackathon winners**, such as:

* [FHEGuessr](https://github.com/kocaemre/zama-fheguessr) – encrypted location guessing
* [Zolymarket](https://github.com/Farukest/Zolymarket) – FHE marketplace
* [PayProof](https://github.com/mintychan/PayProof) – privacy-preserving payments

Blind Pricing Contest continues their spirit of innovation, showing that **competition and transparency can coexist with full data privacy**.

---

## 🧑‍🔬 Authors

Built by **[Your Name / Team Name]** using **Zama FHEVM**, with a focus on secure, verifiable, and private economic mechanisms.

---

> ⚡ *Zama FHEVM enables a new era of smart contracts — where computation and privacy go hand in hand.*
