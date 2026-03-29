// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {BigBank} from "./BigBank.sol";

contract Admin {
    address public owner;

    constructor() {
        owner = msg.sender;
    }

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner can call this function");
        _;
    }

    // Admin 调用 BigBank 的 withdraw()
    function adminWithdraw(BigBank bank) external onlyOwner {
        bank.withdraw();
    }

    // 允许该合约接收来自 Bank 的 ETH
    receive() external payable {}
    
    // 允许 owner 将资金从 Admin 合约中提取出来
    function withdrawFromAdmin(uint256 amount) external onlyOwner {
        (bool success, ) = payable(owner).call{value: amount}("");
        require(success, "Transfer failed");
    }
}
