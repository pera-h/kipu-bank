# KipuBank Smart Contract

This repository contains the source code for KipuBank, a decentralized banking smart contract built on the Ethereum blockchain.

## Description

KipuBank is a simple smart contract that allows users to deposit and withdraw Ether (ETH) into personal, secure vaults. The contract operates with a predefined set of rules that are immutable, ensuring predictable and safe behavior for all participants. Key functionalities include a global deposit cap for the entire bank and a fixed per-transaction withdrawal limit to mitigate risks.

### Core Features:

* **Personal Vaults:** Each user has an individual balance, allowing them to deposit and withdraw funds independently.
* **Immutable Rules:** The total bank capacity (`bankCap`) and the per-transaction withdrawal limit (`withdrawalLimit`) are set at the time of deployment and can never be changed.
* **Secure Transactions:** The contract strictly follows the **Checks-Effects-Interactions** security pattern.
* **Custom Errors:** All operational checks revert with custom errors instead of `require` strings.
* **Event-Driven Architecture:** The contract emits `Deposit` and `Withdrawal` events for successful transactions.
* **Full NatSpec Documentation:** Every function, variable, event, and error is documented using the Ethereum Natural Language Specification (NatSpec).
* **Utility Functions:** Includes several `view` functions like `getBankStats()`.

---

## Deployment Instructions

To deploy this contract, you can use the Remix IDE.

### Prerequisites

* [MetaMask](https://metamask.io/) browser extension installed.
* A wallet funded with testnet ETH.

### Deployment Steps

1.  **Open in Remix:** Copy the code from `contracts/KipuBank.sol` and paste it into a new file in the [Remix IDE](https://remix.ethereum.org/).
2.  **Compile the Contract:**
    * Navigate to the "Solidity Compiler" tab.
    * Select a compiler version that matches the pragma (e.g., `0.8.21` or similar).
    * Ensure the "EVM Version" under "Advanced Configurations" is set to `default`.
    * Click the "Compile KipuBank.sol" button.
3.  **Deploy to a Testnet:**
    * Navigate to the "Deploy & Run Transactions" tab.
    * Change the "ENVIRONMENT" to `Injected Provider - MetaMask`. Your MetaMask wallet will prompt you to connect.
    * Ensure MetaMask is connected to your desired testnet (e.g., Sepolia).
    * In the "Deploy" section, provide the constructor arguments. **These values must be in Wei**.
        * Example `_initialBankCap` (for 10 ETH): `10000000000000000000`
        * Example `_initialWithdrawalLimit` (for 1 ETH): `1000000000000000000`
    * Click "transact" and confirm the deployment transaction in MetaMask.
4.  **Verify on Etherscan:**
    * Once deployed, copy the contract address from the Remix console or MetaMask.
    * Go to the block explorer for your testnet (e.g., [https://sepolia.etherscan.io/](https://sepolia.etherscan.io/)).
    * Search for your contract address, navigate to the "Contract" tab, and click "Verify & Publish".
    * Select "Single File", the correct compiler version, and "MIT" for the license.
    * Paste your contract code and click "Verify and Publish".

---

## How to Interact with the Contract

Once the contract is deployed and verified, you can interact with its functions directly through the block explorer's interface or by connecting it to a frontend application.

### Write Functions (Require a transaction)

* `deposit()`: To deposit funds, enter an amount in the "Value" field in your wallet or the block explorer UI and call this function. The amount will be added to your personal balance.
* `withdraw(uint256 _amount)`: Call this function with the amount (in Wei) you wish to withdraw from your balance.

### Read-Only Functions (Free to call)

* `getBalance()`: Returns the current balance (in Wei) of the wallet calling the function.
* `balanceOf(address user)`: Returns the current balance (in Wei) of any specified address.
* `getTotalSupply()`: Returns the total amount of ETH currently held by the contract.
* `bankCap()`: Returns the maximum total amount of ETH the contract can hold.
* `withdrawalLimit()`: Returns the maximum amount of ETH that can be withdrawn in a single transaction.
* `getBankStats()`: A convenient function that returns all major contract stats in a single call: `bankCap`, `withdrawalLimit`, `totalSupply`, `depositCount`, and `withdrawalCount`.

---

## Deployed Contract Information

* **Testnet:** Sepolia
* **Contract Address:** `0x2872cd4885d31dA790d6390dDC9b00c101174830`
* **Etherscan Link:** `https://sepolia.etherscan.io/address/0x2872cd4885d31da790d6390ddc9b00c101174830#code`