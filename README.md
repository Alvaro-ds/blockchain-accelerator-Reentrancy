# Reentrancy Attack Prevention Example

A simple Solidity project demonstrating **how to prevent a Reentrancy attack** by following the **Checks-Effects-Interactions (CEI)** pattern.

This repository is designed for educational purposes and can be tested directly in **Remix IDE** without installing any additional tools.

---

# Overview

Reentrancy is one of the most well-known vulnerabilities in Ethereum smart contracts.

It occurs when a contract sends Ether to another contract before updating its internal state. A malicious contract can exploit this by repeatedly calling the vulnerable function before the first execution finishes.

This example shows a **secure implementation** of a simple bank contract and includes an attacker contract to verify that the attack is no longer possible.

---

# Project Structure

```
contracts/
│
├── SimpleBank.sol
```

The file contains two contracts:

- **SimpleBank**
  - Stores user balances
  - Allows deposits
  - Allows withdrawals
  - Prevents reentrancy

- **Attacker**
  - Simulates a malicious smart contract
  - Attempts to perform a reentrancy attack
  - Demonstrates why the attack fails

---

# Smart Contracts

## SimpleBank

The bank contract allows users to:

- Deposit Ether
- Withdraw their balance
- Check the total contract balance

### Deposit

```solidity
function deposit() public payable
```

Requirements:

- Minimum deposit: **1 ETH**

The deposited Ether is stored inside:

```solidity
mapping(address => uint256) public userBalance;
```

---

### Withdraw

```solidity
function withdraw() public
```

Withdrawal process:

1. Verify the user has funds.
2. Store the balance locally.
3. Set the user's balance to **0**.
4. Transfer Ether.

Updating the balance **before** sending Ether is the key security measure.

---

### Total Balance

```solidity
function totalBalance() public view returns(uint)
```

Returns the total Ether stored in the contract.

---

## Attacker

The attacker contract tries to exploit the bank using reentrancy.

### Attack Flow

```solidity
attack()
```

1. Deposit ETH into the bank.
2. Immediately call `withdraw()`.

During the Ether transfer, the attacker receives ETH through:

```solidity
receive()
```

The fallback tries to call `withdraw()` again.

Because the victim contract already set the balance to zero before transferring Ether, the second withdrawal fails.

---

# Why the Attack Fails

The bank follows the **Checks-Effects-Interactions** pattern.

Order of operations:

```
Checks
↓

Effects
↓

Interactions
```

Specifically:

```solidity
uint256 balance = userBalance[msg.sender];

userBalance[msg.sender] = 0;

(bool success,) = msg.sender.call{value: balance}("");
```

The balance is erased before any external call.

When the attacker tries:

```
withdraw()

↓

receive()

↓

withdraw()

↓

balance == 0
```

The second call immediately reverts because the attacker no longer owns any funds.

---

# Security Pattern Used

## Checks

Validate all conditions first.

```solidity
require(userBalance[msg.sender] >= 1 ether);
```

---

## Effects

Update the contract state.

```solidity
userBalance[msg.sender] = 0;
```

---

## Interactions

Only after updating storage, interact with external addresses.

```solidity
msg.sender.call{value: balance}("");
```

This prevents recursive withdrawals.

---

# Testing in Remix

## Step 1

Open Remix:

https://remix.ethereum.org

---

## Step 2

Create a new Solidity file.

Example:

```
SimpleBank.sol
```

Copy and paste the code.

---

## Step 3

Compile using:

```
Solidity 0.8.20
```

Compile successfully.

---

## Step 4

Deploy SimpleBank.

---

## Step 5

Copy the deployed contract address.

---

## Step 6

Deploy the Attacker contract.

Constructor parameter:

```
SimpleBank address
```

---

## Step 7

Fund the bank.

From a normal account:

```
deposit()

Value:
5 Ether
```

Now the bank contains Ether.

---

## Step 8

Execute the attack.

Using the attacker contract:

```
attack()

Value:
1 Ether
```

---

## Expected Result

The attacker receives **only its own deposit back**.

The bank keeps the remaining funds.

The recursive attack cannot drain the contract.

---

# Example Execution

Initial balances

```
Bank:
5 ETH

Attacker:
0 ETH
```

Attacker deposits

```
+1 ETH

Bank:
6 ETH
```

Attacker withdraws

```
Attacker:
1 ETH returned
```

Fallback executes

```
receive()

↓

withdraw()

↓

balance == 0

↓

Transaction stops
```

Final balances

```
Bank:
5 ETH

Attacker:
1 ETH
```

No extra Ether is stolen.

---

# Why `call()` Is Used

Instead of:

```solidity
transfer()
```

or

```solidity
send()
```

the contract uses

```solidity
call{value: amount}("");
```

This is currently the recommended way to transfer Ether because:

- Compatible with gas cost changes.
- Works with smart contract wallets.
- Recommended by Solidity documentation.

Since `call()` can enable reentrancy if misused, it should always be combined with secure patterns such as CEI or `ReentrancyGuard`.

---

# Possible Improvements

For production environments, additional protections are recommended:

- OpenZeppelin `ReentrancyGuard`
- Pull Payment pattern
- Access Control
- Emergency pause mechanism
- Event logging
- Custom errors
- Unit tests with Foundry or Hardhat
- Fuzz testing
- Static analysis with Slither

---

# Learning Objectives

After completing this example, you should understand:

- What a reentrancy attack is.
- Why reentrancy happens.
- How Solidity executes external calls.
- Why storage updates must happen first.
- How the Checks-Effects-Interactions pattern works.
- How to safely transfer Ether.
- How to test reentrancy scenarios in Remix.

---

# References

- Solidity Documentation  
  https://docs.soliditylang.org/

- Ethereum Smart Contract Security Best Practices  
  https://consensys.github.io/smart-contract-best-practices/

- OpenZeppelin Contracts  
  https://docs.openzeppelin.com/contracts/

- SWC-107 Reentrancy  
  https://swcregistry.io/docs/SWC-107/

---

# License

This project is released under the **MIT License**.

---

> **Disclaimer:** This project is intended for educational purposes only. It demonstrates a secure implementation that prevents a classic reentrancy attack using the Checks-Effects-Interactions pattern. It should not be considered production-ready without additional security measures and thorough auditing.