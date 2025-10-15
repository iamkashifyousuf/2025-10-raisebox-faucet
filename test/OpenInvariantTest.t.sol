// SPDX-License-Identifier: SEE LICENSE IN LICENSE
pragma solidity ^0.8.30;

import {Test, console} from "../lib/forge-std/src/Test.sol";
import {RaiseBoxFaucet} from "../src/RaiseBoxFaucet.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";
import {DeployRaiseboxContract} from "../script/DeployRaiseBoxFaucet.s.sol";

import {IERC20} from "@openzeppelin/contracts/token/ERC20/IERC20.sol";
import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {StdInvariant} from "../lib/forge-std/src/StdInvariant.sol";
// import {Test} from "../lib/forge-std/src/Test.sol";
import {Handler} from "./Handler.t.sol";

contract OpenInvariantTest is StdInvariant, Test {
    RaiseBoxFaucet raiseBoxFaucet;
    // DeployRaiseboxContract raiseBoxDeployer;

    // Test: Users
    // address user1 = makeAddr("user1");
    // address user2 = makeAddr("user2");
    // address user3 = makeAddr("user3");
    // address user4 = makeAddr("user4");
    // address user5 = makeAddr("user5");
    // address user6 = makeAddr("user6");
    // address user7 = makeAddr("user 7");
    // address user8 = makeAddr("user 8");
    // address user9 = makeAddr("user 9");
    // address user10 = makeAddr("user 10");
    // address user11 = makeAddr("user 11");
    // address user12 = makeAddr("user 12");

    address owner;
    address raiseBoxFaucetContractAddress;

    // test constants
    uint256 public constant INITIAL_SUPPLY_MINTED = 1_000_000_000 * 10 ** 18;

    // function advanceBlockTime(uint256 duration_) internal {
    //     vm.warp(duration_);
    // }

    function setUp() public {
        owner = address(this);

        raiseBoxFaucet = new RaiseBoxFaucet(
            "raiseboxtoken",
            "RB",
            1000 * 10 ** 18,
            0.005 ether,
            0.5 ether
        );

        raiseBoxFaucetContractAddress = address(raiseBoxFaucet);

        // raiseBoxDeployer = new DeployRaiseboxContract();

        vm.deal(raiseBoxFaucetContractAddress, INITIAL_SUPPLY_MINTED);
        vm.deal(owner, INITIAL_SUPPLY_MINTED);
        

        Handler handler = new Handler(raiseBoxFaucetContractAddress);

        bytes4[] memory selectors = new bytes4[] (1);
        selectors[0] = handler.getEthAndTokenClaim.selector;
        
        targetSelector(FuzzSelector({addr: address(handler), selectors: selectors}));

        targetContract(address(handler));

        // targetContract(address(raiseBoxFaucetContractAddress));

        // advanceBlockTime(3 days); // 3 days
    }

    function invariant_TestBalanceAndSupply() public view {
        uint256 balance = raiseBoxFaucetContractAddress.balance;
        uint256 supply = raiseBoxFaucet.getFaucetTotalSupply();

        assertTrue(balance > 0);
        assertTrue(supply >0);
    }

}