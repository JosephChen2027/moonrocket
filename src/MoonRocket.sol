// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC20} from "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import {Ownable} from "@openzeppelin/contracts/access/Ownable.sol";

/// @title MoonRocket — launch-gated ERC-20 with anti-whale limits and transfer tax
/// @author Joseph Chen
contract MoonRocket is ERC20, Ownable {
    uint256 public constant MAX_WALLET = 2_000_000 ether;
    uint256 public constant TAX_BPS = 200; // 2%

    address public treasury;
    bool public tradingEnabled;
    mapping(address => bool) public isExempt;

    event TradingEnabled();
    event TreasuryUpdated(address indexed treasury);

    constructor(address treasury_) ERC20("Moon Rocket", "MOON") Ownable(msg.sender) {
        require(treasury_ != address(0), "zero treasury");
        treasury = treasury_;
        isExempt[msg.sender] = true;
        isExempt[treasury_] = true;
        _mint(msg.sender, 1_000_000_000 ether);
    }

    function enableTrading() external onlyOwner {
        tradingEnabled = true;
        emit TradingEnabled();
    }

    function setTreasury(address newTreasury) external onlyOwner {
        require(newTreasury != address(0), "zero treasury");
        isExempt[treasury] = false;
        treasury = newTreasury;
        isExempt[newTreasury] = true;
        emit TreasuryUpdated(newTreasury);
    }

    function setExempt(address account, bool exempt) external onlyOwner {
        isExempt[account] = exempt;
    }

    function _update(address from, address to, uint256 amount) internal override {
        if (from != address(0) && to != address(0)) {
            require(tradingEnabled || isExempt[from] || isExempt[to], "trading disabled");
            if (!isExempt[from] && !isExempt[to]) {
                require(balanceOf(to) + amount <= MAX_WALLET, "max wallet");
            }
        }

        if (from != address(0) && to != address(0) && !isExempt[from] && !isExempt[to]) {
            uint256 tax = (amount * TAX_BPS) / 10_000;
            if (tax > 0) {
                super._update(from, treasury, tax);
                amount -= tax;
            }
        }

        super._update(from, to, amount);
    }
}
