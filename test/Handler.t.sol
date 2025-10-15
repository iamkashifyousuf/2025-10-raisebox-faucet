// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.30;

import {Test, console} from "../lib/forge-std/src/Test.sol";
import {RaiseBoxFaucet} from "../src/RaiseBoxFaucet.sol";
// import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
// import {DeployRaiseboxContract} from "../script/DeployRaiseBoxFaucet.s.sol";

// import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
// import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
// import {StdInvariant} from "../lib/forge-std/src/StdInvariant.sol";
// import {Test} from "../lib/forge-std/src/Test.sol";


contract Handler is Test{
    RaiseBoxFaucet raiseBoxFaucet;
    uint256 currentTime;

    constructor(address _raiseBoxFaucet) {
        raiseBoxFaucet = RaiseBoxFaucet(payable(_raiseBoxFaucet));
        currentTime = 1640995200;
    }

    function getEthAndTokenClaim() public {
        vm.warp(currentTime);
        vm.startPrank(msg.sender);
        raiseBoxFaucet.claimFaucetTokens();
        currentTime += 1 hours ;
        vm.stopPrank();
    }

    receive() external payable {}
}