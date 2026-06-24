# Decentralized Tourist Identity Verification System (TouristDID)

This project implements a blockchain-based decentralized identity (DID) prototype for tourist credential issuance, verification, and revocation using wallet-based consent.

## Requirements
- Node.js + npm
- MetaMask browser extension

## Project Structure
- `contracts/` — Solidity smart contracts (`TouristDID.sol`)
- `scripts/` — deployment scripts (`deploy.js`)
- `frontend/` — UI (`index.html`)

## How to Run (Localhost)

### 1) Install dependencies
```bash
npm install
2) Start Hardhat local blockchain (Terminal 1)
npx hardhat node
3) Deploy the contract (Terminal 2)
npx hardhat run scripts/deploy.js --network localhost

Copy the deployed contract address printed in the terminal.

4) Run the frontend server (Terminal 3)
npx --yes http-server -p 5500

Open in browser:

http://127.0.0.1:5500/frontend/index.html
5) Use the UI

Click Connect MetaMask

Paste the deployed contract address into Deployed Contract Address

Use tabs:

Tourist: Generate JSON → Compute credId + hash → Sign approval

Issuer: Issue & anchor on-chain / revoke

Verifier: Verify consent + on-chain status

Notes

If you restart npx hardhat node, the blockchain resets. You must deploy again and paste the new contract address.

Use MetaMask network Localhost 8545 (Chain ID: 31337).
## 3) Save the file
Press **Ctrl + S**
----------------------------------------------------------------------------------------------------
## Demo Steps (1–2 minutes)

### A) Setup
1. Terminal 1: `npx hardhat node`
2. Terminal 2: `npx hardhat run scripts/deploy.js --network localhost`
3. Terminal 3: `npx --yes http-server -p 5500`
4. Open: `http://127.0.0.1:5500/frontend/index.html`
5. Paste the deployed contract address and click **Connect MetaMask**

### B) Tourist (Generate + Consent)
1. Go to **Tourist** tab
2. Fill **Name**, **Nationality**, and **Unique reference (nonce)**
3. Click **Generate JSON**
4. Click **Compute credId + hash**
5. Enter **Verifier address** (a valid 0x… address)
6. Click **Sign Approval** (MetaMask signature)

### C) Issuer (Issue Credential)
1. Go to **Issuer** tab
2. Ensure **Subject**, **credId**, and **hash** are filled (from Tourist step)
3. Click **Issue & Anchor** (MetaMask transaction)

### D) Verifier (Verify)
1. Go to **Verifier** tab
2. Confirm **Subject**, **credId**, and **hash** match Tourist step
3. Paste the **Tourist Approval Signature**
4. Click **Verify (Consent + On-chain)**
5. Expected result: consent signature **VALID** and on-chain check **VALID**

### E) (Optional) Revocation Test
1. Go to **Issuer** tab → Click **Revoke Credential**
2. Return to **Verifier** tab → Verify again
3. Expected result: on-chain check becomes **INVALID (REVOKED)**dhat node