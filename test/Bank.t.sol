// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {Bank} from "../src/Bank.sol";

contract BankTest is Test {
    Bank public bank;
    // 注意：合约里 constructor 设置 admin = msg.sender
    // 我们在这里模拟 admin 部署合约
    address public admin = makeAddr("admin");
    address public user1 = makeAddr("user1");
    address public user2 = makeAddr("user2");
    address public user3 = makeAddr("user3");
    address public user4 = makeAddr("user4");

    function setUp() public {
        vm.prank(admin);
        bank = new Bank();
    }

    function testDeposit() public {
        vm.deal(user1, 10 ether);
        
        vm.prank(user1);
        bank.deposit{value: 1 ether}();
        
        assertEq(bank.balances(user1), 1 ether);
        assertEq(address(bank).balance, 1 ether);
    }

    function testTopDepositors() public {
        // 给用户发钱
        vm.deal(user1, 10 ether);
        vm.deal(user2, 10 ether);
        vm.deal(user3, 10 ether);

        vm.prank(user1);
        bank.deposit{value: 1 ether}();
        vm.prank(user2);
        bank.deposit{value: 2 ether}();
        vm.prank(user3);
        bank.deposit{value: 3 ether}();

        // 获取数组
        Bank.Depositor[3] memory top3 = bank.getTopDepositors();

        // 对应 Bank.sol 里的结构体字段名: .depositor
        address top1 = top3[0].depositor; 
        uint256 amount1 = top3[0].amount;
        uint256 amount2 = top3[1].amount;
        uint256 amount3 = top3[2].amount;

        assertEq(amount1, 3 ether);
        assertEq(amount2, 2 ether);
        assertEq(amount3, 1 ether);
        assertEq(top1, user3);
    }

    function testWithdrawAllByAdmin() public {
        vm.deal(user1, 5 ether);
        
        vm.prank(user1);
        bank.deposit{value: 2 ether}();

        uint256 initialAdminBalance = admin.balance;
        uint256 contractBalance = address(bank).balance;

        vm.prank(admin);
        bank.withdrawAll();

        assertEq(address(bank).balance, 0);
        assertEq(admin.balance, initialAdminBalance + contractBalance);
    }

    function testWithdrawAllByNonAdmin() public {
        vm.deal(user1, 5 ether);
        
        vm.prank(user1);
        bank.deposit{value: 2 ether}();

        vm.prank(user1);
        // 注意：Bank.sol 里的报错信息是 "Only admin can withdraw"
        vm.expectRevert("Only admin can withdraw");
        bank.withdrawAll();
    }

    function testMultipleDepositsSameUser() public {
        vm.deal(user1, 10 ether);
        
        vm.prank(user1);
        bank.deposit{value: 1 ether}();

        vm.prank(user1);
        bank.deposit{value: 2 ether}();

        assertEq(bank.balances(user1), 3 ether);
        
        // 修正这里的解构赋值错误
        Bank.Depositor[3] memory top3 = bank.getTopDepositors();
        assertEq(top3[0].depositor, user1);
        assertEq(top3[0].amount, 3 ether);
    }
}