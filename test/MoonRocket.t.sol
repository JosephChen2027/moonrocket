// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Test} from "forge-std/Test.sol";
import {MoonRocket} from "../src/MoonRocket.sol";

contract MoonRocketTest is Test {
    MoonRocket token;
    address treasury = address(0xBEEF);
    address alice = address(0xA11CE);
    address bob = address(0xB0B);

    function setUp() public {
        token = new MoonRocket(treasury);
        token.transfer(alice, 10_000_000 ether);
    }

    function testTradingGate() public {
        vm.expectRevert("trading disabled");
        vm.prank(alice);
        token.transfer(bob, 1 ether);
    }

    function testTradingAfterEnable() public {
        token.enableTrading();
        vm.prank(alice);
        token.transfer(bob, 100 ether);
        assertEq(token.balanceOf(bob), 98 ether); // 2% tax
        assertEq(token.balanceOf(treasury), 2 ether);
    }

    function testMaxWallet() public {
        token.enableTrading();
        vm.prank(alice);
        vm.expectRevert("max wallet");
        token.transfer(bob, 3_000_000 ether);
    }

    function testExemptBypassesTax() public {
        token.setExempt(alice, true);
        token.enableTrading();
        vm.prank(alice);
        token.transfer(bob, 100 ether);
        assertEq(token.balanceOf(bob), 100 ether);
    }
}
