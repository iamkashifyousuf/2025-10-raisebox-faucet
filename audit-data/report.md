---
title: Protocol Audit Report
author: Muhammad Kashif
date: October 16, 2025
header-includes:
  - \usepackage{titling}
  - \usepackage{graphicx}
---

\begin{titlepage}
    \centering
    \begin{figure}[h]
        \centering
        \includegraphics[width=0.5\textwidth]{logo.pdf} 
    \end{figure}
    \vspace*{2cm}
    {\Huge\bfseries Protocol Audit Report\par}
    \vspace{1cm}
    {\Large Version 1.0\par}
    \vspace{2cm}
    {\Large\itshape Muhammad Kashif\par}
    \vfill
    {\large \today\par}
\end{titlepage}

\maketitle

<!-- Your report starts here! -->

Prepared by: Muhammad Kashif  

Security Researcher: Muhammad Kashif

# Table of Contents
- [Table of Contents](#table-of-contents)
- [Protocol Summary](#protocol-summary)
- [Disclaimer](#disclaimer)
- [Risk Classification](#risk-classification)
- [Audit Details](#audit-details)
  - [Github Codebase Link](#github-codebase-link)
  - [Scope](#scope)
  - [Roles and Actors](#roles-and-actors)
  - [1. Owner:](#1-owner)
      - [RESPONSIBILITIES:](#responsibilities)
      - [LIMITATIONS:](#limitations)
  - [2. Claimer:](#2-claimer)
      - [RESPONSIBILITIES:](#responsibilities-1)
      - [LIMITATIONS:](#limitations-1)
  - [3. Donators:](#3-donators)
      - [RESPONSIBILITIES:](#responsibilities-2)
  - [Issues found](#issues-found)
- [Findings](#findings)
- [High](#high)
- [\[H-1\] Daily Limit Check Before Reset Causes Denial Of Service In Protocol](#h-1-daily-limit-check-before-reset-causes-denial-of-service-in-protocol)
  - [Description](#description)
  - [Risk](#risk)
  - [Proof of Concept](#proof-of-concept)
  - [Recommended Mitigation](#recommended-mitigation)
- [\[H-2\] Lack of Following CEI Pattern Leads to Reentrancy for Double Faucet Token Claims](#h-2-lack-of-following-cei-pattern-leads-to-reentrancy-for-double-faucet-token-claims)
  - [Description](#description-1)
  - [Risk](#risk-1)
  - [Proof of Concept](#proof-of-concept-1)
  - [Recommended Mitigation](#recommended-mitigation-1)
- [Medium](#medium)
- [\[M-1\] Full-Balance Transfer Prior to Burn Causes Faucet Drain](#m-1-full-balance-transfer-prior-to-burn-causes-faucet-drain)
  - [Description](#description-2)
  - [Risk](#risk-2)
  - [Proof of Concept](#proof-of-concept-2)
  - [Recommended Mitigation](#recommended-mitigation-2)
- [Low](#low)
- [\[L-1\] Mint Function Restricts Minting To The Contract Address, Limiting Flexibility and Scalability.](#l-1-mint-function-restricts-minting-to-the-contract-address-limiting-flexibility-and-scalability)
  - [Description](#description-3)
  - [Risk](#risk-3)
  - [Recommended Mitigation](#recommended-mitigation-3)
- [\[L-2\] Unused State Variable - blockTime](#l-2-unused-state-variable---blocktime)
  - [Description](#description-4)
  - [Risk](#risk-4)
  - [Proof of Concept](#proof-of-concept-3)
  - [Recommended Mitigation](#recommended-mitigation-4)
- [\[L-3\] Inconsistent Daily Reset Logic](#l-3-inconsistent-daily-reset-logic)
  - [Description](#description-5)
  - [Risk](#risk-5)
  - [Proof of Concept](#proof-of-concept-4)
  - [Recommended Mitigation](#recommended-mitigation-5)

# Protocol Summary

RaiseBox Faucet is a token drip faucet that drips 1000 test tokens to users every 3 days. It also drips 0.005 sepolia eth to first time users.

The faucet tokens will be useful for testing the testnet of a future protocol that would only allow interactions using this tokens.

# Disclaimer

I makes all effort to find as many vulnerabilities in the code in the given time period, but holds no responsibilities for the findings provided in this document. A security audit is not an endorsement of the underlying business or product. The audit was time-boxed and the review of the code was solely on the security aspects of the Solidity implementation of the contracts.


# Risk Classification

|            |        | Impact |        |     |
| ---------- | ------ | ------ | ------ | --- |
|            |        | High   | Medium | Low |
|            | High   | H      | H/M    | M   |
| Likelihood | Medium | H/M    | M      | M/L |
|            | Low    | M      | M/L    | L   |

We use the [CodeHawks](https://docs.codehawks.com/hawks-auditors/how-to-evaluate-a-finding-severity) severity matrix to determine severity. See the documentation for more details.

# Audit Details 
## Github Codebase Link
```bash
https://github.com/CodeHawks-Contests/2025-10-raisebox-faucet.git
```

## Scope 
```bash
src/
# - RaiseBoxFaucet.sol
# - DeployRaiseBoxFaucet.s.sol
```

## Roles and Actors

There are basically 3 actors in this protocol:

## 1. Owner: 

#### RESPONSIBILITIES:

- deploys contract, 
- mint initial supply and any new token in future, 
- can burn tokens, 
- can adjust daily claim limit, 
- can refill sepolia eth balance

#### LIMITATIONS: 

- cannot claimfaucet tokens


## 2. Claimer: 

#### RESPONSIBILITIES:

- can claim tokens by calling the claimFaucetTokens function of this contract.

#### LIMITATIONS: 

- Doesn't have any owner defined rights above.

## 3. Donators:

#### RESPONSIBILITIES:
- can donate sepolia eth directly to contract


## Issues found

| Severity | No of issues found |
| -------- | ------------------ |
| High     | 2                  |
| Medium   | 1                  |
| Low      | 3                  |
| Info     | 0                  |
| Total    | 0                  |

# Findings




# High

# [H-1] Daily Limit Check Before Reset Causes Denial Of Service In Protocol

## Description

* The function `claimFaucetTokens()` should reset `dailyClaimCount` before checking `dailyClaimLimit`, ensuring that `dailyClaimCount` properly resets after one day.

* The `dailyClaimCount` resets happens after the `dailyClaimLimit` check, causing permanent lockout once limit is reached with in 1 day (24 hours).

```Solidity

  if (block.timestamp > lastFaucetDripDay + 1 days) {
              lastFaucetDripDay = block.timestamp;
@>            dailyClaimCount = 0;
        }
```

## Risk

**Likelihood**:

* Once `dailyClaimCount` reaches `dailyClaimLimit` with in 24 hours.

**Impact**:

* Once `dailyClaimCount`  reaches `dailyClaimLimit`, the function will always revert forever for entirely new faucet claimers, even after 24 hours or 3 days.

## Proof of Concept

To test this, include the following code in the `RaiseBoxFaucetTest.t.sol` file:

<details>
<summary>Proof Of Code</summary>

```Solidity
function test_DenialOfServiceAfterHundredUserClaimedFaucetWithInOneDay() public {
        uint256 numberOfUser = 100;
        
        for (uint160 i = 1; i <= numberOfUser; i++) {
            address user = address(i+100);
            vm.startPrank(user);
            raiseBoxFaucet.claimFaucetTokens();
            uint256 userBalance = raiseBoxFaucet.balanceOf(user);
            assertEq(userBalance,raiseBoxFaucet.faucetDrip());
            vm.stopPrank();
        }

        // After 100th user claimed withIn 24 Hour, The protocol completemely block the drips of token and sepolia Eth indeed the cooldown period had been passed, due to the dailyclaimlimit has not been reset.
        advanceBlockTime(block.timestamp + 3 days);
        vm.roll(200);
        address user101 = makeAddr("USER-101");
        vm.startPrank(user101);
        vm.expectRevert();
        raiseBoxFaucet.claimFaucetTokens();
    }
```
</details>

## Recommended Mitigation

In order to mitigate the DOS, move `dailyClaimCount` reset logic  before `dailyClaimLimit` logic checks.

```diff
function claimFaucetTokens() public {
        // Checks
        faucetClaimer = msg.sender;

        // (lastClaimTime[faucetClaimer] == 0);

        if (block.timestamp < (lastClaimTime[faucetClaimer] + CLAIM_COOLDOWN)) {
            revert RaiseBoxFaucet_ClaimCooldownOn();
        }

        if (faucetClaimer == address(0) || faucetClaimer == address(this) || faucetClaimer == Ownable.owner()) {
            revert RaiseBoxFaucet_OwnerOrZeroOrContractAddressCannotCallClaim();
        }

        if (balanceOf(address(this)) <= faucetDrip) {
            revert RaiseBoxFaucet_InsufficientContractBalance();
        }

+       if (block.timestamp > lastFaucetDripDay + 1 days) {
+           lastFaucetDripDay = block.timestamp;
+           dailyClaimCount = 0;
+       }

        if (dailyClaimCount >= dailyClaimLimit) {
            revert RaiseBoxFaucet_DailyClaimLimitReached();
        }

        // drip sepolia eth to first time claimers if supply hasn't ran out or sepolia drip not paused**
        // still checks
        if (!hasClaimedEth[faucetClaimer] && !sepEthDripsPaused) {
            uint256 currentDay = block.timestamp / 24 hours;

            if (currentDay > lastDripDay) {
                lastDripDay = currentDay;
                dailyDrips = 0;
                // dailyClaimCount = 0;
            }

            if (dailyDrips + sepEthAmountToDrip <= dailySepEthCap && address(this).balance >= sepEthAmountToDrip) {
                hasClaimedEth[faucetClaimer] = true;
                dailyDrips += sepEthAmountToDrip;

                (bool success,) = faucetClaimer.call{value: sepEthAmountToDrip}("");

                if (success) {
                    emit SepEthDripped(faucetClaimer, sepEthAmountToDrip);
                } else {
                    revert RaiseBoxFaucet_EthTransferFailed();
                }
            } else {
                emit SepEthDripSkipped(
                    faucetClaimer,
                    address(this).balance < sepEthAmountToDrip ? "Faucet out of ETH" : "Daily ETH cap reached"
                );
            }
        } else {
            dailyDrips = 0;
        }

        /**
         *
         * @param lastFaucetDripDay tracks the last day a claim was made
         * @notice resets the @param dailyClaimCount every 24 hours
         */
-       if (block.timestamp > lastFaucetDripDay + 1 days) {
-           lastFaucetDripDay = block.timestamp;
-           dailyClaimCount = 0;
-       }

        // Effects

        lastClaimTime[faucetClaimer] = block.timestamp;
        dailyClaimCount++;

        // Interactions
        _transfer(address(this), faucetClaimer, faucetDrip);

        emit Claimed(msg.sender, faucetDrip);
    }
```

# [H-2] Lack of Following CEI Pattern Leads to Reentrancy for Double Faucet Token Claims

## Description

* The function `claimFaucetTokens()` should follow the CEI (Checks-Effects-Interactions) pattern to defend against reentrancy. The `lastClaimTime` variable should be marked to block.timestamp before making any external calls.

* The function `claimFaucetTokens()` makes an external call to transfer the `sepEthAmountToDrip` native ETH to the `faucetClaimer` before updating `lastClaimTime` to `block.timestamp`, allowing the caller to reenter the contract and claim `faucetDrip` twice.

```Solidity
        // Effects

@>      lastClaimTime[faucetClaimer] = block.timestamp;
        dailyClaimCount++;

```

## Risk

**Likelihood**:

* For every new `faucetClaimer` can claim `faucetDrip` twice.

**Impact**:

* The vulnerability causes the faucet to cost nearly double for the protocol to maintain due to double unauthorized `faucetDrip` claims.

## Proof of Concept

To test this, include the following code in the `RaiseBoxFaucet.t.sol` file:

<details>
<summary>Proof Of Code</summary>

```solidity

function test_ReentrancyFor2xToken() public {
        Exploit exploit = new Exploit(raiseBoxFaucetContractAddress);

        exploit.claim2xTokens();
        uint256 sepoliaEthReceivedByAttacker = address(exploit).balance;
        uint256 tokenReceivedByAttacker = raiseBoxFaucet.balanceOf(address(exploit));

        assertEq(sepoliaEthReceivedByAttacker, raiseBoxFaucet.sepEthAmountToDrip(), "Sepolia Eth hasn't transferred");
        assertEq(tokenReceivedByAttacker,(raiseBoxFaucet.faucetDrip() * 2 ), "Token not received");
    }
    
}


contract Exploit {

    RaiseBoxFaucet raiseBoxFaucet;

    constructor (address _raiseBoxFaucet) {
        raiseBoxFaucet = RaiseBoxFaucet(payable(_raiseBoxFaucet));
    }

    function claim2xTokens() public  {
        raiseBoxFaucet.claimFaucetTokens();
    }

    fallback() external payable {
        raiseBoxFaucet.claimFaucetTokens();
    }
}

```
</details>

## Recommended Mitigation

To defend against reentrancy, strictly follow the CEI pattern in the `claimFaucetTokens()` function

```diff
function claimFaucetTokens() public {
        // Checks
        faucetClaimer = msg.sender;

        // (lastClaimTime[faucetClaimer] == 0);

        if (block.timestamp < (lastClaimTime[faucetClaimer] + CLAIM_COOLDOWN)) {
            revert RaiseBoxFaucet_ClaimCooldownOn();
        }

        if (faucetClaimer == address(0) || faucetClaimer == address(this) || faucetClaimer == Ownable.owner()) {
            revert RaiseBoxFaucet_OwnerOrZeroOrContractAddressCannotCallClaim();
        }

        if (balanceOf(address(this)) <= faucetDrip) {
            revert RaiseBoxFaucet_InsufficientContractBalance();
        }

        if (dailyClaimCount >= dailyClaimLimit) {
            revert RaiseBoxFaucet_DailyClaimLimitReached();
        }

+       // Effects

+       lastClaimTime[faucetClaimer] = block.timestamp;
+       dailyClaimCount++;

        // drip sepolia eth to first time claimers if supply hasn't ran out or sepolia drip not paused**
        // still checks
        if (!hasClaimedEth[faucetClaimer] && !sepEthDripsPaused) {
            uint256 currentDay = block.timestamp / 24 hours;

            if (currentDay > lastDripDay) {
                lastDripDay = currentDay;
                dailyDrips = 0;
                // dailyClaimCount = 0;
            }

            if (dailyDrips + sepEthAmountToDrip <= dailySepEthCap && address(this).balance >= sepEthAmountToDrip) {
                hasClaimedEth[faucetClaimer] = true;
                dailyDrips += sepEthAmountToDrip;

                (bool success,) = faucetClaimer.call{value: sepEthAmountToDrip}("");

                if (success) {
                    emit SepEthDripped(faucetClaimer, sepEthAmountToDrip);
                } else {
                    revert RaiseBoxFaucet_EthTransferFailed();
                }
            } else {
                emit SepEthDripSkipped(
                    faucetClaimer,
                    address(this).balance < sepEthAmountToDrip ? "Faucet out of ETH" : "Daily ETH cap reached"
                );
            }
        } else {
            dailyDrips = 0;
        }

        /**
         *
         * @param lastFaucetDripDay tracks the last day a claim was made
         * @notice resets the @param dailyClaimCount every 24 hours
         */
        if (block.timestamp > lastFaucetDripDay + 1 days) {
            lastFaucetDripDay = block.timestamp;
            dailyClaimCount = 0;
        }

-       // Effects

-       lastClaimTime[faucetClaimer] = block.timestamp;
-       dailyClaimCount++;

        // Interactions
        _transfer(address(this), faucetClaimer, faucetDrip);

        emit Claimed(msg.sender, faucetDrip);
    }
```

# Medium

# [M-1] Full-Balance Transfer Prior to Burn Causes Faucet Drain

## Description

* The `burnFaucetTokens()` function should only transfer and burn the specified amount `amountToBurn` of faucet tokens from the contract’s own balance without transferring all tokens to the owner.

* The `burnFaucetTokens()` function transfer the full contract balance to owner instead of transferring `amountToBurn`.

```solidity
function burnFaucetTokens(uint256 amountToBurn) public onlyOwner {
        require(amountToBurn <= balanceOf(address(this)), "Faucet Token Balance: Insufficient");

        // transfer faucet balance to owner first before burning
        // ensures owner has a balance before _burn (owner only function) can be called successfully
@>      _transfer(address(this), msg.sender, balanceOf(address(this)));

        _burn(msg.sender, amountToBurn);
    }

```

## Risk

**Likelihood**:

* The defined flawed logic **always transfers the entire balance** from the contract to the owner before burning, regardless of `amountToBurn`.

**Impact**:

* This drains all tokens from the contract, which can **disrupt core functionalities** that depend on the contract’s token balance (e.g., faucet claims). Users can't claim faucet tokens until the `mintFaucetTokens()` called again.

## Proof of Concept

To test this, include the following code in the `RaiseBoxFaucetTest.t.sol` file:

<details>
<summary>Proof Of Code</summary>

```solidity
function test_BurnFunctionCanBurnTheSpecifiedAmount() public {
        uint256 burnAmount = 2e18;

        assertTrue(
            raiseBoxFaucet.getFaucetTotalSupply() == INITIAL_SUPPLY_MINTED,
            "Total supply should be equal to Intial supply minted"
        );

        vm.prank(owner);
        raiseBoxFaucet.burnFaucetTokens(burnAmount);
        assertEq(raiseBoxFaucet.getFaucetTotalSupply(), INITIAL_SUPPLY_MINTED - burnAmount );

    }
```
</details>

## Recommended Mitigation

To mitigate the flaw, transfer and burn only the specified `amountToBurn`, not the full contract balance.

```diff
function burnFaucetTokens(uint256 amountToBurn) public onlyOwner {
        require(amountToBurn <= balanceOf(address(this)), "Faucet Token Balance: Insufficient");

        // transfer faucet balance to owner first before burning
        // ensures owner has a balance before _burn (owner only function) can be called successfully
-       _transfer(address(this), msg.sender, balanceOf(address(this)));
+       _transfer(address(this), msg.sender, amountToBurn);

        _burn(msg.sender, amountToBurn);
    }
```


# Low

# [L-1] Mint Function Restricts Minting To The Contract Address, Limiting Flexibility and Scalability.

## Description

* The `mintFaucetTokens()` function should mint faucet tokens based on more modular approach, allowing the owner to mint the faucet token as per declared `maxMinCap`.

* The `mintFaucetTokens()` function is restricted to magic number i.e. 1000 tokens, forcing the owner to call it frequently to refill the faucet.

```solidity
function mintFaucetTokens(address to, uint256 amount) public onlyOwner {
        if (to != address(this)) {
            revert RaiseBoxFaucet_MiningToNonContractAddressFailed();
        }

@>   if (balanceOf(address(to)) > 1000 * 10 ** 18) {
            revert RaiseBoxFaucet_FaucetNotOutOfTokens();
        }

        _mint(to, amount);

        emit MintedNewFaucetTokens(to, amount);
    }
```

## Risk

**Likelihood**:

* Scalability issues arises once `dailyClaimLimit` is greater than magic number 1000 tokens.

**Impact**:

* The faucet can run out of tokens too frequently and get stuck once balance logic misaligns with `dailyClaimLimit` or its is exceeds by the magic number i.e. 1000 tokens by calling `adjustDailyClaimLimit`.

## Recommended Mitigation

In order to mitigate the issue, Use modular approach for conditioning the minting logic.

```diff
function mintFaucetTokens(address to, uint256 amount) public onlyOwner {
        if (to != address(this)) {
            revert RaiseBoxFaucet_MiningToNonContractAddressFailed();
        }

-       if (balanceOf(address(to)) > 1000 * 10 ** 18) {
+       if (balanceOf(address(to)) > (dailyClaimCount * faucetDrip) {
            // auditi - Low - Magic Numbers 
            revert RaiseBoxFaucet_FaucetNotOutOfTokens();
        }

        _mint(to, amount);

        emit MintedNewFaucetTokens(to, amount);
    }
```


# [L-2] Unused State Variable - blockTime

## Description

* The variable `blockTime` is set once at deployment and never used.

```solidity
@>     uint256 public blockTime = block.timestamp;
```

## Risk

**Likelihood**:

* None

**Impact**:

* No functional bug, but misleading - suggests it tracks current time when it's actually static.

## Proof of Concept

None

## Recommended Mitigation

Remove this variable as it serves no purpose

```diff
-      uint256 public blockTime = block.timestamp;
+     uint256 public blockTime = block.timestamp;
```



# [L-3] Inconsistent Daily Reset Logic

## Description

* The `claimFaucetTokens()` function should contains same daily reset logics for both sepolia eth drip and faucet token drips.

* Two different daily reset mechanisms using different tracking variables.

```Solidity
function claimFaucetTokens() public {
        // Checks
        faucetClaimer = msg.sender;

        // (lastClaimTime[faucetClaimer] == 0);

        if (block.timestamp < (lastClaimTime[faucetClaimer] + CLAIM_COOLDOWN)) {
            revert RaiseBoxFaucet_ClaimCooldownOn();
        }

        if (faucetClaimer == address(0) || faucetClaimer == address(this) || faucetClaimer == Ownable.owner()) {
            revert RaiseBoxFaucet_OwnerOrZeroOrContractAddressCannotCallClaim();
        }

        if (balanceOf(address(this)) <= faucetDrip) {
            revert RaiseBoxFaucet_InsufficientContractBalance();
        }

        if (dailyClaimCount >= dailyClaimLimit) {
            revert RaiseBoxFaucet_DailyClaimLimitReached();
        }

        // drip sepolia eth to first time claimers if supply hasn't ran out or sepolia drip not paused**
        // still checks
        if (!hasClaimedEth[faucetClaimer] && !sepEthDripsPaused) {
            uint256 currentDay = block.timestamp / 24 hours;

@>          if (currentDay > lastDripDay) {
@>              lastDripDay = currentDay;
@>              dailyDrips = 0;
                // dailyClaimCount = 0;
            }

            if (dailyDrips + sepEthAmountToDrip <= dailySepEthCap && address(this).balance >= sepEthAmountToDrip) {
                hasClaimedEth[faucetClaimer] = true;
                dailyDrips += sepEthAmountToDrip;

                (bool success,) = faucetClaimer.call{value: sepEthAmountToDrip}("");

                if (success) {
                    emit SepEthDripped(faucetClaimer, sepEthAmountToDrip);
                } else {
                    revert RaiseBoxFaucet_EthTransferFailed();
                }
            } else {
                emit SepEthDripSkipped(
                    faucetClaimer,
                    address(this).balance < sepEthAmountToDrip ? "Faucet out of ETH" : "Daily ETH cap reached"
                );
            }
        } else {
            dailyDrips = 0;
        }

        /**
         *
         * @param lastFaucetDripDay tracks the last day a claim was made
         * @notice resets the @param dailyClaimCount every 24 hours
         */
@>      if (block.timestamp > lastFaucetDripDay + 1 days) {
@>          lastFaucetDripDay = block.timestamp;
@>          dailyClaimCount = 0;
@>      }

        // Effects

        lastClaimTime[faucetClaimer] = block.timestamp;
        dailyClaimCount++;

        // Interactions
        _transfer(address(this), faucetClaimer, faucetDrip);

        emit Claimed(msg.sender, faucetDrip);
    }
```

## Risk

**Likelihood**:

* After every 24 hours it resets the block.timestamp that is misaligned with other days resets.

**Impact**:

* `dailyDrips` and `dailyClaimCount` can reset at different times, causing inconsistent daily limits

## Proof of Concept

None

## Recommended Mitigation

Use consistent time tracking for both resets.

```diff
    function claimFaucetTokens() public {
        // Checks
        faucetClaimer = msg.sender;

        // (lastClaimTime[faucetClaimer] == 0);

        if (block.timestamp < (lastClaimTime[faucetClaimer] + CLAIM_COOLDOWN)) {
            revert RaiseBoxFaucet_ClaimCooldownOn();
        }

        if (faucetClaimer == address(0) || faucetClaimer == address(this) || faucetClaimer == Ownable.owner()) {
            revert RaiseBoxFaucet_OwnerOrZeroOrContractAddressCannotCallClaim();
        }

        if (balanceOf(address(this)) <= faucetDrip) {
            revert RaiseBoxFaucet_InsufficientContractBalance();
        }

        if (dailyClaimCount >= dailyClaimLimit) {
            revert RaiseBoxFaucet_DailyClaimLimitReached();
        }

        // drip sepolia eth to first time claimers if supply hasn't ran out or sepolia drip not paused**
        // still checks
        if (!hasClaimedEth[faucetClaimer] && !sepEthDripsPaused) {
            
+           if (block.timestamp > lastFaucetDripDay + 1 days) {
+           lastFaucetDripDay = block.timestamp;
+           dailyDrips = 0;
+           }

-           uint256 currentDay = block.timestamp / 24 hours;
-
-           if (currentDay > lastDripDay) {
-               lastDripDay = currentDay;
-               dailyDrips = 0;
-               // dailyClaimCount = 0;
-           }

            if (dailyDrips + sepEthAmountToDrip <= dailySepEthCap && address(this).balance >= sepEthAmountToDrip) {
                hasClaimedEth[faucetClaimer] = true;
                dailyDrips += sepEthAmountToDrip;

                (bool success,) = faucetClaimer.call{value: sepEthAmountToDrip}("");

                if (success) {
                    emit SepEthDripped(faucetClaimer, sepEthAmountToDrip);
                } else {
                    revert RaiseBoxFaucet_EthTransferFailed();
                }
            } else {
                emit SepEthDripSkipped(
                    faucetClaimer,
                    address(this).balance < sepEthAmountToDrip ? "Faucet out of ETH" : "Daily ETH cap reached"
                );
            }
        } else {
            dailyDrips = 0;
        }

        /**
         *
         * @param lastFaucetDripDay tracks the last day a claim was made
         * @notice resets the @param dailyClaimCount every 24 hours
         */
        if (block.timestamp > lastFaucetDripDay + 1 days) {
            lastFaucetDripDay = block.timestamp;
            dailyClaimCount = 0;
        }

        // Effects

        lastClaimTime[faucetClaimer] = block.timestamp;
        dailyClaimCount++;

        // Interactions
        _transfer(address(this), faucetClaimer, faucetDrip);

        emit Claimed(msg.sender, faucetDrip);
    }
```
