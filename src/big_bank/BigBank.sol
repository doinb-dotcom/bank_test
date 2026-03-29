// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Bank} from "../Bank.sol";

contract BigBank is Bank {
    
    // 仅 >0.001 ether 可以存款的 modifier
    modifier minDeposit() {
        require(msg.value > 0.001 ether, "Deposit must be > 0.001 ether");
        _;
    }

    // 重写 deposit 并应用 minDeposit 权限控制
    function deposit() public payable override minDeposit {
        super.deposit();
    }

    // 转移管理员权限
    function transferAdmin(address newAdmin) public onlyAdmin {
        require(newAdmin != address(0), "Invalid admin address");
        admin = newAdmin;
    }

    // 包装一个 withdraw() 函数，内部调用 Bank 的 withdrawAll()
    // 满足题目中 "Admin 调用 BigBank 的 withdraw()" 的要求
    function withdraw() public onlyAdmin {
        super.withdrawAll();
    }
}
